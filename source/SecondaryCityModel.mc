// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.Time;

//! Caches the selected secondary city's local time and code, recomputing at most once per
//! minute or when the selection changes.
class SecondaryCityModel {
    private var _gmt as GMTModel;
    private var _lastMinute as Number?;
    private var _lastCityIndex as Number?;
    private var _time as Float?;
    private var _code as String?;

    function initialize() {
        _gmt = new GMTModel();
        _lastMinute = null;
        _lastCityIndex = null;
        _time = null;
        _code = null;
    }

    // Refreshes the cached time/code if the minute or the selected city changed. A negative
    // index (Off) clears both so no pointer is drawn.
    function update(settings as SummitSettings, now as Time.Moment, currentMinute as Number) as Void {
        var cityIndex = settings.getSecondaryCityIndex();
        if ((_lastMinute == currentMinute) && (_lastCityIndex == cityIndex)) {
            return;
        }

        _time = null;
        _code = null;
        if (cityIndex >= 0) {
            _time = _gmt.getCityTime(cityIndex, now);
            _code = _gmt.getCityCode(cityIndex);
        }
        _lastMinute = currentMinute;
        _lastCityIndex = cityIndex;
    }

    // Forces the next update() to recompute (used on wake from sleep).
    function invalidate() as Void {
        _lastMinute = null;
    }

    // Cached city local time in decimal hours, or null when Off or unavailable.
    function getTime() as Float? {
        return _time;
    }

    // Cached three-letter code of the selected city, or null when Off.
    function getCode() as String? {
        return _code;
    }
}
