// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Converts an absolute moment into decimal local hours using Garmin's timezone rules.
class TimeUtilities {
    // Local time at a location: Gregorian.localMoment applies the timezone and DST rules for
    // that position, and returns null if they are unavailable (callers must handle null).
    function getDecimalHour(location as Position.Location, moment as Time.Moment) as Float? {
        var localMoment = Gregorian.localMoment(location, moment);
        if (localMoment == null) {
            return null;
        }

        var info = Gregorian.info(localMoment, Time.FORMAT_SHORT);
        return info.hour + (info.min / 60.0);
    }
}
