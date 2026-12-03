// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.Test;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class ModeTransitionTests {
    // Must match the listEntry count (excluding Off) in settings.xml.
    (:test)
    static function cityCatalogueMatchesSettingsList(logger as Test.Logger) as Boolean {
        return new GMTModel().getCityCount() == 25;
    }

    (:test)
    static function gmtPointerChangesAtNoon(logger as Test.Logger) as Boolean {
        return !GMTModel.isPM(0.0)
            && !GMTModel.isPM(11.999)
            && GMTModel.isPM(12.0)
            && GMTModel.isPM(23.999);
    }

    (:test)
    static function gmtPointerUsesTwelveHourDial(logger as Test.Logger) as Boolean {
        var midnightAngle = GMTModel.getPointerAngle(0.0);
        var noonAngle = GMTModel.getPointerAngle(12.0);
        var tenAmAngle = GMTModel.getPointerAngle(10.0);
        var fivePmAngle = GMTModel.getPointerAngle(17.0);
        if ((midnightAngle < -0.001) || (midnightAngle > 0.001) ||
            (noonAngle < -0.001) || (noonAngle > 0.001) ||
            (tenAmAngle < 299.999) || (tenAmAngle > 300.001) ||
            (fivePmAngle < 149.999) || (fivePmAngle > 150.001)) {
            logger.error("Expected GMT pointer angle to use a 12-hour dial");
            return false;
        }
        return true;
    }

    (:test)
    static function altitudeRangeSwitchesOnlyAboveUpperThreshold(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(3124.2);
        if (altitude.isHighRange()) {
            logger.error("Altitude range switched at 10,250 ft instead of above it");
            return false;
        }

        altitude.update(3124.2 + 0.3048);
        return altitude.isHighRange();
    }

    (:test)
    static function altitudeRangeSwitchesOnlyBelowLowerThreshold(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(3124.2 + 0.3048);
        altitude.update(2971.8);
        if (!altitude.isHighRange()) {
            logger.error("Altitude range switched at 9,750 ft instead of below it");
            return false;
        }

        altitude.update(2971.8 - 0.3048);
        return !altitude.isHighRange();
    }

    (:test)
    static function altitudeRangeSwitchesOnlyAboveThirdRangeThreshold(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(6172.2);
        if (altitude.getRangeIndex() != 1) {
            logger.error("Altitude range switched at 20,250 ft instead of above it");
            return false;
        }

        altitude.update(6172.2 + 0.3048);
        return altitude.getRangeIndex() == 2;
    }

    (:test)
    static function altitudeRangeSwitchesOnlyBelowThirdRangeThreshold(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(6172.2 + 0.3048);
        altitude.update(6019.8);
        if (altitude.getRangeIndex() != 2) {
            logger.error("Altitude range switched at 19,750 ft instead of below it");
            return false;
        }

        altitude.update(6019.8 - 0.3048);
        return altitude.getRangeIndex() == 1;
    }

    (:test)
    static function altitudeUsesThirdRangeFor20000To30000Feet(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(7620.0);
        var pointerFraction = altitude.getPointerFraction();
        return altitude.getRangeIndex() == 2
            && altitude.getRangeLabel().equals("ALT 20-30K")
            && altitude.getAltitudeLabel(false).equals("25000 FT")
            && (pointerFraction > 0.499)
            && (pointerFraction < 0.501);
    }

    (:test)
    static function altitudePointerClampsToZeroAndThirtyThousandFeet(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(-100.0);
        var belowZero = altitude.getPointerFraction();
        altitude.update(9144.0);
        var atThirtyThousand = altitude.getPointerFraction();
        altitude.update(10000.0);
        var aboveThirtyThousand = altitude.getPointerFraction();
        return (belowZero == 0.0)
            && (atThirtyThousand == 1.0)
            && (aboveThirtyThousand == 1.0);
    }

    (:test)
    static function altitudeRangeDoesNotFlickerWithinTheDeadband(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(3124.2 - 0.3048);
        if (altitude.isHighRange()) {
            return false;
        }

        altitude.update(3124.2);
        if (altitude.isHighRange()) {
            return false;
        }

        altitude.update(3124.2 + 0.3048);
        if (!altitude.isHighRange()) {
            return false;
        }

        altitude.update(3124.2 - 0.3048);
        if (!altitude.isHighRange()) {
            return false;
        }

        altitude.update(2971.8);
        if (!altitude.isHighRange()) {
            return false;
        }

        altitude.update(2971.8 + 0.3048);
        if (!altitude.isHighRange()) {
            return false;
        }

        altitude.update(2971.8 - 0.3048);
        if (altitude.isHighRange()) {
            return false;
        }

        altitude.update(2971.8);
        return !altitude.isHighRange();
    }

    (:test)
    static function missingAltitudePreservesTheCurrentRange(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(3124.2 + 0.3048);
        altitude.update(null);
        return altitude.isHighRange() && !altitude.hasAltitude();
    }

    (:test)
    static function altitudeAt3300FeetUsesTheLowRange(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(1005.84);
        var pointerFraction = altitude.getPointerFraction();
        return altitude.hasAltitude()
            && !altitude.isHighRange()
            && altitude.getAltitudeLabel(false).equals("3300 FT")
            && (pointerFraction > 0.329)
            && (pointerFraction < 0.331);
    }

    (:test)
    static function metricAltitudeUsesThreeThousandMeterRanges(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.setMetric(true);
        altitude.update(1500.0);
        if ((altitude.getRangeIndex() != 0)
            || !altitude.getRangeLabel().equals("ALT 0-3K M")) {
            return false;
        }

        altitude.update(4500.0);
        if ((altitude.getRangeIndex() != 1)
            || !altitude.getRangeLabel().equals("ALT 3-6K M")) {
            return false;
        }

        altitude.update(7500.0);
        var pointerFraction = altitude.getPointerFraction();
        return (altitude.getRangeIndex() == 2)
            && altitude.getRangeLabel().equals("ALT 6-9K M")
            && altitude.getAltitudeLabel(true).equals("7500 M")
            && (pointerFraction > 0.499)
            && (pointerFraction < 0.501);
    }

    (:test)
    static function metricAltitudeScaleLabelsUseThreeThousandMeterRanges(logger as Test.Logger) as Boolean {
        var lowLabels = RingRenderer.buildAltitudeLabels(0, 300, "m");
        var middleLabels = RingRenderer.buildAltitudeLabels(3000, 300, "m");
        var topLabels = RingRenderer.buildAltitudeLabels(6000, 300, "m");
        return lowLabels[0].equals("0m")
            && lowLabels[9].equals("2700m")
            && middleLabels[0].equals("3000m")
            && middleLabels[9].equals("5700m")
            && topLabels[0].equals("6000m")
            && topLabels[9].equals("8700m");
    }

    (:test)
    static function changingToMetricRecalculatesTheCurrentAltitudeRange(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.update(3100.0);
        if (altitude.getRangeIndex() != 0) {
            logger.error("Expected 3,100 m to remain in the low feet range");
            return false;
        }

        altitude.setMetric(true);
        if ((altitude.getRangeIndex() != 1)
            || !altitude.getRangeLabel().equals("ALT 3-6K M")) {
            logger.error("Changing units did not recalculate the current altitude range");
            return false;
        }

        altitude.update(2900.0);
        altitude.setMetric(false);
        return (altitude.getRangeIndex() == 0)
            && altitude.getRangeLabel().equals("ALT 0-10K");
    }

    (:test)
    static function metricAltitudeRangeUsesHysteresisAtBothBoundaries(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.setMetric(true);
        altitude.update(3075.0);
        if (altitude.getRangeIndex() != 0) {
            logger.error("Metric altitude range switched at 3,075 m instead of above it");
            return false;
        }

        altitude.update(3075.1);
        if (altitude.getRangeIndex() != 1) {
            return false;
        }

        altitude.update(2925.0);
        if (altitude.getRangeIndex() != 1) {
            logger.error("Metric altitude range switched at 2,925 m instead of below it");
            return false;
        }

        altitude.update(2924.9);
        if (altitude.getRangeIndex() != 0) {
            return false;
        }

        altitude.update(6075.0);
        if (altitude.getRangeIndex() != 1) {
            return false;
        }

        altitude.update(6075.1);
        if (altitude.getRangeIndex() != 2) {
            return false;
        }

        altitude.update(5925.0);
        if (altitude.getRangeIndex() != 2) {
            logger.error("Metric top range switched at 5,925 m instead of below it");
            return false;
        }

        altitude.update(5924.9);
        return altitude.getRangeIndex() == 1;
    }

    (:test)
    static function metricAltitudePointerClampsAtZeroAndNineThousandMeters(logger as Test.Logger) as Boolean {
        var altitude = new AltitudeModel();
        altitude.setMetric(true);
        altitude.update(-100.0);
        var belowZero = altitude.getPointerFraction();
        altitude.update(9000.0);
        var atNineThousand = altitude.getPointerFraction();
        altitude.update(10000.0);
        var aboveNineThousand = altitude.getPointerFraction();
        return (belowZero == 0.0)
            && (atNineThousand == 1.0)
            && (aboveNineThousand == 1.0);
    }

    (:test)
    static function selectingDisplayUnitsPersistsAndRestores(logger as Test.Logger) as Boolean {
        var settings = new SummitSettings();
        var originalTemperatureUnits = 0;
        var originalAltitudeUnits = 0;
        if (settings.isTemperatureCelsius()) {
            originalTemperatureUnits = 1;
        }
        if (settings.isAltitudeMetric()) {
            originalAltitudeUnits = 1;
        }

        var temperatureDelegate = new TemperatureUnitsMenuDelegate(null);
        var altitudeDelegate = new AltitudeUnitsMenuDelegate(null);
        temperatureDelegate.applySelection(
            new WatchUi.MenuItem("Centigrade", null, 1, null)
        );
        altitudeDelegate.applySelection(
            new WatchUi.MenuItem("Meters", null, 1, null)
        );
        settings.refresh();
        var metricUnitsSelected = settings.isTemperatureCelsius()
            && settings.isAltitudeMetric();

        temperatureDelegate.applySelection(
            new WatchUi.MenuItem("Restore temperature", null, originalTemperatureUnits, null)
        );
        altitudeDelegate.applySelection(
            new WatchUi.MenuItem("Restore altitude", null, originalAltitudeUnits, null)
        );
        settings.refresh();
        var originalUnitsRestored = (settings.isTemperatureCelsius() == (originalTemperatureUnits == 1))
            && (settings.isAltitudeMetric() == (originalAltitudeUnits == 1));
        return metricUnitsSelected && originalUnitsRestored;
    }

    (:test)
    static function configureDenver18100SimulatorScenario(logger as Test.Logger) as Boolean {
        SimulatorScenario.setEnabled(true);
        var view = new SummitGMTAltimeterView();
        var delegate = new GmtCityMenuDelegate(view);
        delegate.applySelection(new WatchUi.MenuItem("Denver", null, 20, null));
        var settings = new SummitSettings();
        settings.refresh();
        var cityIndex = settings.getSecondaryCityIndex();
        var secondaryCity = new SecondaryCityModel();
        var now = Time.now();
        var clockTime = System.getClockTime();
        secondaryCity.update(settings, now, (clockTime.hour * 60) + clockTime.min);
        var altitude = new AltitudeModel();
        altitude.update(SimulatorScenario.getAltitudeMeters());
        var cityTime = secondaryCity.getTime();
        var cityCode = secondaryCity.getCode();
        var pointerFraction = altitude.getPointerFraction();
        if ((cityIndex != 20) || (cityTime == null) || (cityCode == null)
            || !(cityCode as String).equals("DEN")
            || !altitude.isHighRange()
            || !altitude.getAltitudeLabel(false).equals("18100 FT")
            || (pointerFraction < 0.809) || (pointerFraction > 0.811)) {
            logger.error("Expected simulator scenario to select Denver and 18,100 ft");
            return false;
        }
        return SimulatorScenario.isEnabled();
    }

    (:test)
    static function configureTokyo18100SimulatorScenario(logger as Test.Logger) as Boolean {
        SimulatorScenario.setEnabled(true);
        var view = new SummitGMTAltimeterView();
        var delegate = new GmtCityMenuDelegate(view);
        delegate.applySelection(new WatchUi.MenuItem("Tokyo", null, 3, null));
        var settings = new SummitSettings();
        settings.refresh();
        var cityIndex = settings.getSecondaryCityIndex();
        var secondaryCity = new SecondaryCityModel();
        var now = Time.now();
        var clockTime = System.getClockTime();
        secondaryCity.update(settings, now, (clockTime.hour * 60) + clockTime.min);
        var altitude = new AltitudeModel();
        altitude.update(SimulatorScenario.getAltitudeMeters());
        var pointerFraction = altitude.getPointerFraction();
        var cityTime = secondaryCity.getTime();
        var cityCode = secondaryCity.getCode();
        if ((cityIndex != 3) || (cityTime == null) || (cityCode == null)
            || !(cityCode as String).equals("TYO")
            || !altitude.isHighRange()
            || !altitude.getAltitudeLabel(false).equals("18100 FT")
            || (pointerFraction < 0.809) || (pointerFraction > 0.811)) {
            logger.error("Expected simulator scenario to select Tokyo and 18,100 ft");
            return false;
        }
        return SimulatorScenario.isEnabled();
    }

    (:test)
    static function clearSimulatorScenario(logger as Test.Logger) as Boolean {
        SimulatorScenario.setEnabled(false);
        var view = new SummitGMTAltimeterView();
        var delegate = new GmtCityMenuDelegate(view);
        delegate.applySelection(new WatchUi.MenuItem("Off", null, -1, null));
        var settings = new SummitSettings();
        return !SimulatorScenario.isEnabled()
            && (settings.getSecondaryCityIndex() == -1);
    }

    (:test)
    static function homeTimeZonesConvertAndDiffer(logger as Test.Logger) as Boolean {
        var gmt = new GMTModel();
        var moment = Time.now();
        var denver = gmt.getCityTime(20, moment);
        var losAngeles = gmt.getCityTime(21, moment);
        if ((denver == null) || (losAngeles == null)) {
            logger.error("Expected Denver and Los Angeles home times to convert");
            return false;
        }

        var difference = (denver as Float) - (losAngeles as Float);
        if (difference < 0.0) {
            difference += 24.0;
        }
        return (difference > 0.9) && (difference < 1.1);
    }

    (:test)
    static function cityCatalogueContainsTheExpectedEntries(logger as Test.Logger) as Boolean {
        var gmt = new GMTModel();
        return (gmt.getCityCount() == 25)
            && gmt.getCityName(20).equals("Denver")
            && gmt.getCityCode(20).equals("DEN")
            && (gmt.getCityTime(-1, Time.now()) == null)
            && (gmt.getCityTime(25, Time.now()) == null);
    }

    (:test)
    static function changingSecondaryCityUpdatesGmtPointer(logger as Test.Logger) as Boolean {
        var view = new SummitGMTAltimeterView();
        var delegate = new GmtCityMenuDelegate(view);
        var settings = new SummitSettings();
        var originalCityIndex = settings.getSecondaryCityIndex();
        var moment = Time.now();
        var clockTime = System.getClockTime();
        var currentMinute = (clockTime.hour * 60) + clockTime.min;
        var secondaryCity = new SecondaryCityModel();
        delegate.applySelection(new WatchUi.MenuItem("London", null, 12, null));
        settings.refresh();
        secondaryCity.update(settings, moment, currentMinute);
        var londonTime = secondaryCity.getTime();
        var londonCode = secondaryCity.getCode();
        delegate.applySelection(new WatchUi.MenuItem("Denver", null, 20, null));
        settings.refresh();
        secondaryCity.update(settings, moment, currentMinute);
        var denverTime = secondaryCity.getTime();
        var denverCode = secondaryCity.getCode();
        delegate.applySelection(new WatchUi.MenuItem("London", null, 12, null));
        settings.refresh();
        secondaryCity.update(settings, moment, currentMinute);
        var londonTimeAfterChange = secondaryCity.getTime();
        delegate.applySelection(new WatchUi.MenuItem("Restore", null, originalCityIndex, null));
        settings.refresh();

        if ((londonTime == null) || (denverTime == null)
            || (londonTimeAfterChange == null) || (londonCode == null)
            || (denverCode == null)
            || !(londonCode as String).equals("LON")
            || !(denverCode as String).equals("DEN")) {
            logger.error("Expected both secondary city times to convert");
            return false;
        }

        var londonAngle = GMTModel.getPointerAngle(londonTime as Float);
        var denverAngle = GMTModel.getPointerAngle(denverTime as Float);
        var restoredLondonAngle = GMTModel.getPointerAngle(
            londonTimeAfterChange as Float
        );
        if ((londonAngle == denverAngle)
            || (londonAngle != restoredLondonAngle)) {
            logger.error("Changing the secondary city did not update and restore the GMT pointer");
            return false;
        }
        return settings.getSecondaryCityIndex() == originalCityIndex;
    }

    (:test)
    static function pressureChangeNormalizesToThreeHours(logger as Test.Logger) as Boolean {
        var threeHours = BarometricTrendModel.getChangeHpaOverThreeHours(
            100000.0, 100100.0, 10800
        );
        var twoHours = BarometricTrendModel.getChangeHpaOverThreeHours(
            100000.0, 100100.0, 7200
        );
        if ((threeHours == null) || (twoHours == null)) {
            logger.error("Expected pressure change calculation to return a rate");
            return false;
        }
        return ((threeHours as Float) > 0.999)
            && ((threeHours as Float) < 1.001)
            && ((twoHours as Float) > 1.499)
            && ((twoHours as Float) < 1.501);
    }

    (:test)
    static function invalidPressureIntervalReturnsNoRate(logger as Test.Logger) as Boolean {
        return BarometricTrendModel.getChangeHpaOverThreeHours(
            100000.0, 100100.0, 0
        ) == null;
    }

    (:test)
    static function pressureArrowSlopeTracksDirectionAndMagnitude(logger as Test.Logger) as Boolean {
        var steady = BarometricTrendModel.getArrowSlope(1.0);
        var rising = BarometricTrendModel.getArrowSlope(3.0);
        var falling = BarometricTrendModel.getArrowSlope(-3.0);
        var capped = BarometricTrendModel.getArrowSlope(-20.0);
        return (steady == 0.0)
            && (rising > 0.0)
            && (falling < 0.0)
            && (rising == -falling)
            && (capped == -0.65);
    }
}
