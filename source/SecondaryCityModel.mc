import Toybox.Lang;
import Toybox.Time;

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

    function invalidate() as Void {
        _lastMinute = null;
    }

    function getTime() as Float? {
        return _time;
    }

    function getCode() as String? {
        return _code;
    }
}
