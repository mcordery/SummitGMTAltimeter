import Toybox.Application;
import Toybox.Lang;

//! Loads the numeric choices used by the Connect IQ settings resources.
class SummitSettings {
    private var _secondaryCityIndex as Number = -1;
    private var _temperatureUnitsIndex as Number = 0;
    private var _altitudeUnitsIndex as Number = 0;
    private var _pointerThemeIndex as Number = 0;

    function initialize() {
        refresh();
    }

    function refresh() as Void {
        _secondaryCityIndex = readSecondaryCityIndex();
        _temperatureUnitsIndex = readNumber("TemperatureUnits");
        _altitudeUnitsIndex = readNumber("AltitudeUnits");
        _pointerThemeIndex = readNumber("PointerTheme");
    }

    function getSecondaryCityIndex() as Number {
        return _secondaryCityIndex;
    }

    function setSecondaryCityIndex(index as Number) as Void {
        var cityCount = new GMTModel().getCityCount();
        if ((index < -1) || (index >= cityCount)) {
            throw new Lang.InvalidValueException("City index is outside the GMT city list");
        }

        Application.Properties.setValue("SecondaryCityIndex", index);
        _secondaryCityIndex = index;
    }

    function setTemperatureUnits(index as Number) as Void {
        if ((index != 0) && (index != 1)) {
            throw new Lang.InvalidValueException("Temperature unit index must be 0 or 1");
        }

        Application.Properties.setValue("TemperatureUnits", index);
        _temperatureUnitsIndex = index;
    }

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

    function getGMTColor() as Number {
        if (_pointerThemeIndex == 1) {
            return 0x28C8D8;
        } else if (_pointerThemeIndex == 2) {
            return 0xF4F4F0;
        }
        return 0xFF7A00;
    }

    function getAltitudeColor() as Number {
        if (_pointerThemeIndex == 2) {
            return 0xB8B8B2;
        }
        return 0xFFFFFF;
    }

    private function readNumber(key as String) as Number {
        var value = Application.Properties.getValue(key);
        if ((value == null) || !(value instanceof Lang.Number)) {
            return 0;
        }
        return value as Number;
    }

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
