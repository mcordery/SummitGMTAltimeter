import Toybox.Lang;

class BarometricTrendModel {
    static function getChangeHpaOverThreeHours(
        oldestPressurePa as Float,
        newestPressurePa as Float,
        elapsedSeconds as Number
    ) as Float? {
        if (elapsedSeconds <= 0) {
            return null;
        }

        return ((newestPressurePa - oldestPressurePa) / 100.0)
            * (10800.0 / elapsedSeconds);
    }

    static function getArrowSlope(changeHpaOverThreeHours as Float) as Float {
        var magnitude = changeHpaOverThreeHours;
        if (magnitude < 0.0) {
            magnitude = -magnitude;
        }
        if (magnitude <= 1.0) {
            return 0.0;
        }

        var slope = (magnitude - 1.0) * 0.15;
        if (slope > 0.65) {
            slope = 0.65;
        }
        if (changeHpaOverThreeHours < 0.0) {
            slope = -slope;
        }
        return slope;
    }
}
