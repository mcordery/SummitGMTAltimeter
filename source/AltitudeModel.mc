import Toybox.Lang;

//! Tracks altitude in meters and applies a unit-appropriate deadband to range changes.
class AltitudeModel {
    private const _FEET_MID_RANGE_ENTER_METERS = 3124.2;
    private const _FEET_MID_RANGE_EXIT_METERS = 2971.8;
    private const _FEET_TOP_RANGE_ENTER_METERS = 6172.2;
    private const _FEET_TOP_RANGE_EXIT_METERS = 6019.8;
    private const _METRIC_MID_RANGE_ENTER_METERS = 3075.0;
    private const _METRIC_MID_RANGE_EXIT_METERS = 2925.0;
    private const _METRIC_TOP_RANGE_ENTER_METERS = 6075.0;
    private const _METRIC_TOP_RANGE_EXIT_METERS = 5925.0;
    private var _altitudeMeters as Float?;
    private var _rangeIndex as Number;
    private var _isMetric as Boolean;
    private var _altitudeLabelMeters as String;
    private var _altitudeLabelFeet as String;

    function initialize() {
        _altitudeMeters = null;
        _rangeIndex = 0;
        _isMetric = false;
        _altitudeLabelMeters = "--";
        _altitudeLabelFeet = "--";
    }

    function setMetric(isMetric as Boolean) as Void {
        if (_isMetric == isMetric) {
            return;
        }

        _isMetric = isMetric;
        if (_altitudeMeters != null) {
            updateRangeIndex(_altitudeMeters as Float);
        }
    }

    function update(altitudeMeters as Float?) as Void {
        if (_altitudeMeters == altitudeMeters) {
            return;
        }

        _altitudeMeters = altitudeMeters;
        if (_altitudeMeters == null) {
            _altitudeLabelMeters = "--";
            _altitudeLabelFeet = "--";
            return;
        }

        var measuredAltitude = _altitudeMeters as Float;
        _altitudeLabelMeters = roundValue(measuredAltitude).toString() + " M";
        _altitudeLabelFeet = roundValue(measuredAltitude * 3.28084).toString() + " FT";
        updateRangeIndex(measuredAltitude);
    }

    private function updateRangeIndex(measuredAltitude as Float) as Void {
        var midRangeEnter = _FEET_MID_RANGE_ENTER_METERS;
        var midRangeExit = _FEET_MID_RANGE_EXIT_METERS;
        var topRangeEnter = _FEET_TOP_RANGE_ENTER_METERS;
        var topRangeExit = _FEET_TOP_RANGE_EXIT_METERS;
        if (_isMetric) {
            midRangeEnter = _METRIC_MID_RANGE_ENTER_METERS;
            midRangeExit = _METRIC_MID_RANGE_EXIT_METERS;
            topRangeEnter = _METRIC_TOP_RANGE_ENTER_METERS;
            topRangeExit = _METRIC_TOP_RANGE_EXIT_METERS;
        }

        if (_rangeIndex == 0) {
            if (measuredAltitude > topRangeEnter) {
                _rangeIndex = 2;
            } else if (measuredAltitude > midRangeEnter) {
                _rangeIndex = 1;
            }
        } else if (_rangeIndex == 1) {
            if (measuredAltitude > topRangeEnter) {
                _rangeIndex = 2;
            } else if (measuredAltitude < midRangeExit) {
                _rangeIndex = 0;
            }
        } else if (_rangeIndex == 2) {
            if (measuredAltitude < midRangeExit) {
                _rangeIndex = 0;
            } else if (measuredAltitude < topRangeExit) {
                _rangeIndex = 1;
            }
        }
    }

    function hasAltitude() as Boolean {
        return _altitudeMeters != null;
    }

    function isHighRange() as Boolean {
        return _rangeIndex > 0;
    }

    function getRangeIndex() as Number {
        return _rangeIndex;
    }

    function getPointerFraction() as Float {
        if (_altitudeMeters == null) {
            return 0.0;
        }

        var low = 0.0;
        var high = 10000.0;
        var value = (_altitudeMeters as Float) * 3.28084;
        if (_isMetric) {
            value = _altitudeMeters as Float;
            high = 3000.0;
            if (_rangeIndex == 1) {
                low = 3000.0;
                high = 6000.0;
            } else if (_rangeIndex == 2) {
                low = 6000.0;
                high = 9000.0;
            }
        } else if (_rangeIndex == 1) {
            low = 10000.0;
            high = 20000.0;
        } else if (_rangeIndex == 2) {
            low = 20000.0;
            high = 30000.0;
        }

        var fraction = (value - low) / (high - low);
        if (fraction < 0.0) {
            return 0.0;
        } else if (fraction > 1.0) {
            return 1.0;
        }
        return fraction;
    }

    function getRangeLabel() as String {
        if (_isMetric) {
            if (_rangeIndex == 1) {
                return "ALT 3-6K M";
            } else if (_rangeIndex == 2) {
                return "ALT 6-9K M";
            }
            return "ALT 0-3K M";
        }

        if (_rangeIndex == 1) {
            return "ALT 10-20K";
        } else if (_rangeIndex == 2) {
            return "ALT 20-30K";
        }
        return "ALT 0-10K";
    }

    function getAltitudeLabel(isMetric as Boolean) as String {
        if (isMetric) {
            return _altitudeLabelMeters;
        }
        return _altitudeLabelFeet;
    }

    private function roundValue(value as Float) as Number {
        if (value < 0.0) {
            return (value - 0.5).toNumber();
        }
        return (value + 0.5).toNumber();
    }
}
