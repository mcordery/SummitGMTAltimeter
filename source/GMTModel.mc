// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;

//! Resolves city locations through Garmin timezone data, including current DST rules.
class GMTModel {
    // City table: [name, three-letter code, latitude, longitude], ordered east to west. The
    // coordinates are representative locations used to look up the timezone and DST rules.
    private const GMT_CITIES = [
        ["Auckland", "AKL", -36.8485, 174.7633],
        ["Noumea", "NOU", -22.2758, 166.4580],
        ["Sydney", "SYD", -33.8688, 151.2093],
        ["Tokyo", "TYO", 35.6762, 139.6503],
        ["Beijing", "BJS", 39.9042, 116.4074],
        ["Bangkok", "BKK", 13.7563, 100.5018],
        ["Dhaka", "DAC", 23.8103, 90.4125],
        ["Karachi", "KHI", 24.8607, 67.0011],
        ["Dubai", "DXB", 25.2048, 55.2708],
        ["Moscow", "MOW", 55.7558, 37.6173],
        ["Athens", "ATH", 37.9838, 23.7275],
        ["Paris", "PAR", 48.8566, 2.3522],
        ["London", "LON", 51.5074, -0.1278],
        ["Reykjavik", "REK", 64.1466, -21.9426],
        ["Azores", "PDL", 37.7412, -25.6756],
        ["S. Georgia", "GRY", -54.2811, -36.5092],
        ["Rio de Janeiro", "RIO", -22.9068, -43.1729],
        ["Puerto Rico", "SJU", 18.4655, -66.1057],
        ["New York", "NYC", 40.7128, -74.0060],
        ["Chicago", "CHI", 41.8781, -87.6298],
        ["Denver", "DEN", 39.7392, -104.9903],
        ["Los Angeles", "LAX", 34.0522, -118.2437],
        ["Alaska", "ANC", 61.2181, -149.9003],
        ["Honolulu", "HNL", 21.3069, -157.8583],
        ["Samoa", "PPG", -14.2756, -170.7020]
    ];
    // The most recently resolved city and its cached Location, so a Location is only rebuilt
    // when the selected city changes.
    private var _secondaryCityIndex as Number?;
    private var _secondaryCityLocation as Position.Location?;
    private var _timeUtilities as TimeUtilities;

    function initialize() {
        _secondaryCityIndex = null;
        _secondaryCityLocation = null;
        _timeUtilities = new TimeUtilities();
    }

    // Number of cities in the table (the settings menu must list the same number).
    function getCityCount() as Number {
        return GMT_CITIES.size();
    }

    // Display name of the city at the index. Throws for an invalid index.
    function getCityName(index as Number) as String {
        validateCityIndex(index);
        return GMT_CITIES[index][0] as String;
    }

    // Three-letter code of the city at the index. Throws for an invalid index.
    function getCityCode(index as Number) as String {
        validateCityIndex(index);
        return GMT_CITIES[index][1] as String;
    }

    // Current local time in the city as decimal hours (0.0-23.99), including DST. Returns null
    // for an invalid index or if the timezone lookup fails.
    function getCityTime(index as Number, moment as Time.Moment) as Float? {
        if ((index < 0) || (index >= GMT_CITIES.size())) {
            return null;
        }

        if ((_secondaryCityIndex == null) || ((_secondaryCityIndex as Number) != index)) {
            var city = GMT_CITIES[index];
            _secondaryCityLocation = new Position.Location({
                :latitude => city[2],
                :longitude => city[3],
                :format => :degrees
            });
            _secondaryCityIndex = index;
        }

        if (_secondaryCityLocation == null) {
            return null;
        }
        return _timeUtilities.getDecimalHour(_secondaryCityLocation as Position.Location, moment);
    }

    // True from 12:00 local time onward; drives the red (PM) pointer color.
    static function isPM(homeHour as Float) as Boolean {
        return homeHour >= 12.0;
    }

    // Maps a local hour to a clockwise angle (degrees) on the 12-hour dial; 12:00 wraps to 0.
    static function getPointerAngle(homeHour as Float) as Float {
        var hourOn12HourDial = homeHour;
        if (hourOn12HourDial >= 12.0) {
            hourOn12HourDial -= 12.0;
        }
        return (hourOn12HourDial / 12.0) * 360.0;
    }

    private function validateCityIndex(index as Number) as Void {
        if ((index < 0) || (index >= GMT_CITIES.size())) {
            throw new Lang.InvalidValueException("City index is outside the GMT city list");
        }
    }
}
