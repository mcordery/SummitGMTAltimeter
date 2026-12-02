import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Position;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Weather;
import Toybox.SensorHistory;

//! The face coordinates sensor, timezone, and complication models, then delegates
//! all dial geometry to RingRenderer. Dynamic sensors are sampled only on updates.
class SummitGMTAltimeterView extends WatchUi.WatchFace {
    private const _BATTERY_REFRESH_INTERVAL_MINUTES = 5;
    private var _renderer as RingRenderer;
    private var _altitude as AltitudeModel;
    private var _secondaryCity as SecondaryCityModel;
    private var _settings as SummitSettings;
    private var _awake as Boolean;
    private var _lastDataMinute as Number?;
    private var _altitudeMeters as Float?;
    private var _temperature as Float?;
    private var _pressureChangeHpa as Float?;
    private var _dayOfMonth as Number;
    private var _battery as Float;
    private var _lastBatteryRefreshMinute as Number?;
    private var _requiresBurnInProtection as Boolean;

    function initialize() {
        WatchFace.initialize();
        _renderer = new RingRenderer();
        _altitude = new AltitudeModel();
        _secondaryCity = new SecondaryCityModel();
        _settings = new SummitSettings();
        _awake = true;
        _lastDataMinute = null;
        _altitudeMeters = null;
        _temperature = null;
        _pressureChangeHpa = null;
        _dayOfMonth = 1;
        _battery = 0.0;
        _lastBatteryRefreshMinute = null;
        var deviceSettings = System.getDeviceSettings();
        _requiresBurnInProtection = (deviceSettings has :requiresBurnInProtection)
            && deviceSettings.requiresBurnInProtection;
    }

    function onLayout(dc as Dc) as Void {
    }

    function onShow() as Void {
        _awake = true;
    }

    function refreshSettings() as Void {
        _settings.refresh();
        _altitude.setMetric(_settings.isAltitudeMetric());
    }

    function onUpdate(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var currentMinute = (clockTime.hour * 60) + clockTime.min;
        var compassHeading = getCompassHeadingDegrees();
        var now = Time.now();

        if (_lastDataMinute != currentMinute) {
            var overrideAltitude = SimulatorScenario.getOverrideAltitudeMeters();
            if (overrideAltitude != null) {
                _altitudeMeters = overrideAltitude;
            } else {
                var activityInfo = Activity.getActivityInfo();
                if (activityInfo != null) {
                    if (activityInfo.altitude != null) {
                        _altitudeMeters = activityInfo.altitude as Float;
                    } else {
                        _altitudeMeters = null;
                    }
                } else {
                    _altitudeMeters = null;
                }
            }
            _temperature = getWeatherTemperature();
            _pressureChangeHpa = getPressureChangeHpa();
            var dateInfo = Gregorian.info(now, Time.FORMAT_SHORT);
            if (dateInfo != null) {
                _dayOfMonth = dateInfo.day;
            }
            _lastDataMinute = currentMinute;
        }

        _secondaryCity.update(_settings, now, currentMinute);

        _altitude.setMetric(_settings.isAltitudeMetric());
        _altitude.update(_altitudeMeters);
        if (shouldRefreshBattery(currentMinute)) {
            _battery = System.getSystemStats().battery;
            _lastBatteryRefreshMinute = currentMinute;
        }

        _renderer.draw(
            dc,
            clockTime.hour,
            clockTime.min,
            clockTime.sec,
            _awake,
            _secondaryCity.getTime(),
            _secondaryCity.getCode(),
            compassHeading,
            _altitude,
            _temperature,
            _pressureChangeHpa,
            _dayOfMonth,
            _battery,
            _requiresBurnInProtection,
            _settings
        );
    }

    private function shouldRefreshBattery(currentMinute as Number) as Boolean {
        if (_lastBatteryRefreshMinute == null) {
            return true;
        }

        var elapsedMinutes = currentMinute - (_lastBatteryRefreshMinute as Number);
        if (elapsedMinutes < 0) {
            elapsedMinutes += 1440;
        }
        return elapsedMinutes >= _BATTERY_REFRESH_INTERVAL_MINUTES;
    }

    (:live_compass)
    private function getCompassHeadingDegrees() as Float? {
        var headingRadians = Position.getInfo().heading;
        if (headingRadians == null) {
            return null;
        }

        var headingDegrees = (headingRadians as Float) * 180.0 / Math.PI;
        while (headingDegrees < 0.0) {
            headingDegrees += 360.0;
        }
        while (headingDegrees >= 360.0) {
            headingDegrees -= 360.0;
        }
        return headingDegrees;
    }

    (:no_compass)
    private function getCompassHeadingDegrees() as Float? {
        return null;
    }

    private function getPressureChangeHpa() as Float? {
        var iterator = null as SensorHistory.SensorHistoryIterator?;
        if ((Toybox has :SensorHistory) && (SensorHistory has :getPressureHistory)) {
            var historyMethod = new Lang.Method(SensorHistory, :getPressureHistory);
            iterator = historyMethod.invoke({
                :period => new Time.Duration(10800),
                :order => SensorHistory.ORDER_NEWEST_FIRST
            }) as SensorHistory.SensorHistoryIterator;
        }
        if (iterator == null) {
            return null;
        }

        var newest = iterator.next();
        if (newest == null) {
            return null;
        }
        var oldest = newest;
        var sample = iterator.next();
        while (sample != null) {
            oldest = sample;
            sample = iterator.next();
        }

        if ((newest.data == null) || (oldest.data == null)) {
            return null;
        }
        var elapsedSeconds = newest.when.value() - oldest.when.value();
        if (elapsedSeconds < 7200) {
            return null;
        }
        return BarometricTrendModel.getChangeHpaOverThreeHours(
            oldest.data.toFloat(),
            newest.data.toFloat(),
            elapsedSeconds
        );
    }

    private function getWeatherTemperature() as Float? {
        if ((Toybox has :Weather) && (Weather has :getCurrentConditions)) {
            var conditions = Weather.getCurrentConditions();
            if ((conditions != null) && (conditions.temperature != null)) {
                return conditions.temperature.toFloat();
            }
        }
        return null;
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
        _awake = true;
        _lastDataMinute = null;
        _secondaryCity.invalidate();
    }

    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }
}
