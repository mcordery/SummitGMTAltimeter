// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Application;
import Toybox.Lang;

//! Reads and writes the user's settings (stored as Application.Properties) and keeps a typed
//! in-memory copy. Out-of-range or non-numeric stored values fall back to defaults.
class SummitSettings {
    private var _secondaryCityIndex as Number = -1;
    private var _temperatureUnitsIndex as Number = 0;
    private var _altitudeUnitsIndex as Number = 0;
    private var _pointerThemeIndex as Number = 0;

    function initialize() {
        refresh();
    }

    // Re-reads every property; called at startup and when settings change.
    function refresh() as Void {
        _secondaryCityIndex = readSecondaryCityIndex();
        _temperatureUnitsIndex = readNumber("TemperatureUnits");
        _altitudeUnitsIndex = readNumber("AltitudeUnits");
        _pointerThemeIndex = readNumber("PointerTheme");
    }

    // Selected secondary city as an index into the city table, or -1 for Off (the default).
    function getSecondaryCityIndex() as Number {
        return _secondaryCityIndex;
    }

    // Persists the secondary city (-1 = Off, otherwise a valid city index; throws otherwise).
    function setSecondaryCityIndex(index as Number) as Void {
        var cityCount = new GMTModel().getCityCount();
        if ((index < -1) || (index >= cityCount)) {
            throw new Lang.InvalidValueException("City index is outside the GMT city list");
        }

        Application.Properties.setValue("SecondaryCityIndex", index);
        _secondaryCityIndex = index;
    }

    // Persists the temperature unit: 0 = Fahrenheit, 1 = Celsius (throws otherwise).
    function setTemperatureUnits(index as Number) as Void {
        if ((index != 0) && (index != 1)) {
            throw new Lang.InvalidValueException("Temperature unit index must be 0 or 1");
        }

        Application.Properties.setValue("TemperatureUnits", index);
        _temperatureUnitsIndex = index;
    }

    // Persists the altitude unit: 0 = feet, 1 = meters (throws otherwise).
    function setAltitudeUnits(index as Number) as Void {
        if ((index != 0) && (index != 1)) {
            throw new Lang.InvalidValueException("Altitude unit index must be 0 or 1");
        }

        Application.Properties.setValue("AltitudeUnits", index);
        _altitudeUnitsIndex = index;
    }

    function getTemperatureUnits() as String {
        if (_temperatureUnitsIndex == 1) {
            return "C";
        }
        return "F";
    }

    function isTemperatureCelsius() as Boolean {
        return _temperatureUnitsIndex == 1;
    }

    function getAltitudeUnits() as String {
        if (_altitudeUnitsIndex == 1) {
            return "m";
        }
        return "ft";
    }

    function isAltitudeMetric() as Boolean {
        return _altitudeUnitsIndex == 1;
    }

    // Persists the pointer theme: 0 = Flightline (amber), 1 = Arctic (cyan), 2 = Monochrome.
    function setPointerTheme(index as Number) as Void {
        if ((index < 0) || (index > 2)) {
            throw new Lang.InvalidValueException("Pointer theme index must be 0, 1 or 2");
        }

        Application.Properties.setValue("PointerTheme", index);
        _pointerThemeIndex = index;
    }

    // Selected pointer theme index (0 = Flightline, 1 = Arctic, 2 = Monochrome).
    function getPointerThemeIndex() as Number {
        return _pointerThemeIndex;
    }

    // Pointer theme color used for the hand outlines: 0 amber (default), 1 cyan, 2 off-white.
    function getGMTColor() as Number {
        if (_pointerThemeIndex == 1) {
            return 0x28C8D8;
        } else if (_pointerThemeIndex == 2) {
            return 0xF4F4F0;
        }
        return 0xFF7A00;
    }

    // Reads a numeric property, defaulting to 0 when it is missing or not a number.
    private function readNumber(key as String) as Number {
        var value = Application.Properties.getValue(key);
        if ((value == null) || !(value instanceof Lang.Number)) {
            return 0;
        }
        return value as Number;
    }

    // Reads the stored city index, returning -1 (Off) if it is missing or out of range.
    private function readSecondaryCityIndex() as Number {
        var value = Application.Properties.getValue("SecondaryCityIndex");
        if (!(value instanceof Lang.Number)) {
            return -1;
        }

        var index = value as Number;
        var cityCount = new GMTModel().getCityCount();
        if ((index < -1) || (index >= cityCount)) {
            return -1;
        }
        return index;
    }
}
