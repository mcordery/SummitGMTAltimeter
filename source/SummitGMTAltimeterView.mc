// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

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
    // Altitude is read in two steps (see readAltitudeMeters): activity altitude, then a recent
    // SensorHistory sample, so a missing value from one source does not blank the ring. The battery level is re-read at most every five minutes.
    private const _BATTERY_REFRESH_INTERVAL_MINUTES = 5;
    // A history sample older than this is treated as stale rather than shown as current altitude.
    private const _MAX_ELEVATION_SAMPLE_AGE_SECONDS = 1800;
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

    // Starts awake, and reads whether the device needs AMOLED burn-in protection (the property
    // does not exist on every device, hence the capability check).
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

    // No layout resources are used; all drawing is done in code by RingRenderer.
    function onLayout(dc as Dc) as Void {
    }

    // Called when the face becomes visible; treat it as awake.
    function onShow() as Void {
        _awake = true;
    }

    // Reloads settings after the menu or Garmin Connect changes them and applies the altitude unit.
    function refreshSettings() as Void {
        _settings.refresh();
        _altitude.setMetric(_settings.isAltitudeMetric());
    }

    // Draws one frame. Altitude, temperature, pressure trend and date are re-read only when the
    // minute changes; the secondary city and battery have their own caching; the compass is
    // read every update because heading changes continuously. Everything is then passed to
    // RingRenderer, which does all the drawing.
    function onUpdate(dc as Dc) as Void {
        var clockTime = System.getClockTime();
        var currentMinute = (clockTime.hour * 60) + clockTime.min;
        var compassHeading = getCompassHeadingDegrees();
        var now = Time.now();

        if (_lastDataMinute != currentMinute) {
            // Release builds always return null here; the override exists for simulator tests.
            var overrideAltitude = SimulatorScenario.getOverrideAltitudeMeters();
            if (overrideAltitude != null) {
                _altitudeMeters = overrideAltitude;
            } else {
                _altitudeMeters = readAltitudeMeters();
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

    // True on the first call and then once every five minutes (handles the midnight wrap).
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

    // Altitude in meters from the activity data (barometer or GPS), falling back to the newest
    // SensorHistory elevation sample if it is recent. Sensor.getInfo() is not an option because
    // the Sensor permission is not allowed for watch faces. Null when neither has a usable
    // value; nothing is invented.
    private function readAltitudeMeters() as Float? {
        var activityInfo = Activity.getActivityInfo();
        if ((activityInfo != null) && (activityInfo.altitude != null)) {
            return activityInfo.altitude as Float;
        }

        return getRecentElevationFromHistory();
    }

    // Newest SensorHistory elevation sample in meters, or null if the history is unavailable,
    // empty, or older than _MAX_ELEVATION_SAMPLE_AGE_SECONDS.
    private function getRecentElevationFromHistory() as Float? {
        if (!((Toybox has :SensorHistory) && (SensorHistory has :getElevationHistory))) {
            return null;
        }

        var historyMethod = new Lang.Method(SensorHistory, :getElevationHistory);
        var iterator = historyMethod.invoke({
            :period => 1,
            :order => SensorHistory.ORDER_NEWEST_FIRST
        }) as SensorHistory.SensorHistoryIterator?;
        if (iterator == null) {
            return null;
        }

        var sample = iterator.next();
        if ((sample == null) || (sample.data == null)) {
            return null;
        }
        var ageSeconds = Time.now().value() - sample.when.value();
        if (ageSeconds > _MAX_ELEVATION_SAMPLE_AGE_SECONDS) {
            return null;
        }
        return sample.data.toFloat();
    }

    // Fenix 8/9: the heading in degrees in [0, 360), or null when unknown (nothing is drawn, no
    // heading is invented). Activity currentHeading is preferred; Position heading (GPS travel
    // direction, null or stale at rest) is the fallback. Both are radians from true north.
    (:live_compass)
    private function getCompassHeadingDegrees() as Float? {
        var headingRadians = null as Float?;
        var activityInfo = Activity.getActivityInfo();
        if (activityInfo != null) {
            headingRadians = activityInfo.currentHeading;
        }
        if (headingRadians == null) {
            headingRadians = Position.getInfo().heading;
        }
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

    // Fenix 7 variant: there is no live compass, so there is never a heading.
    (:no_compass)
    private function getCompassHeadingDegrees() as Float? {
        return null;
    }

    // Pressure change in hPa per three hours from SensorHistory (needs the SensorHistory
    // permission). Returns null when history is unavailable, has no data, or covers less than
    // two hours, so the arrow is omitted rather than guessed.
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

    // Current temperature in Celsius from cached weather conditions, or null if unavailable.
    // Weather data is cached by the system and may be stale.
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

    // Wake from low power: restore the second hand and force the minute-cached data and
    // secondary city to be re-read on the next update.
    function onExitSleep() as Void {
        _awake = true;
        _lastDataMinute = null;
        _secondaryCity.invalidate();
    }

    // Entering low power: hide the second hand (and on AMOLED switch to the burn-in-protected
    // face) by requesting one redraw. onPartialUpdate is intentionally not implemented.
    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }
}
