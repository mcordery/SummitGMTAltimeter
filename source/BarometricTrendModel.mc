// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;

//! Barometric pressure trend helpers. Pressures are in Pa; trends are in hPa per three hours.
class BarometricTrendModel {
    // Scales the pressure change between two samples to hPa per three hours. Returns null if
    // the elapsed time is not positive.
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

    // Converts a trend into the arrow slope (rise over run, positive = pointing up). Changes of
    // 1 hPa/3 h or less are steady (flat arrow); beyond that the slope grows by 0.15 per hPa
    // and is capped at 0.65.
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
