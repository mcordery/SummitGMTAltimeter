import Toybox.Lang;
import Toybox.Position;
import Toybox.Time;
import Toybox.Time.Gregorian;

//! Converts an absolute moment into decimal local hours using Garmin's timezone rules.
class TimeUtilities {
    function getDecimalHour(location as Position.Location, moment as Time.Moment) as Float? {
        var localMoment = Gregorian.localMoment(location, moment);
        if (localMoment == null) {
            return null;
        }

        var info = Gregorian.info(localMoment, Time.FORMAT_SHORT);
        return info.hour + (info.min / 60.0);
    }
}
