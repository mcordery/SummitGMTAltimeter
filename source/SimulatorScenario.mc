import Toybox.Application;
import Toybox.Lang;

class SimulatorScenario {
    static function isEnabled() as Boolean {
        var value = Application.Properties.getValue("SimulatorScenarioEnabled");
        return (value instanceof Lang.Number) && ((value as Number) == 1);
    }

    static function setEnabled(enabled as Boolean) as Void {
        var value = 0;
        if (enabled) {
            value = 1;
        }
        Application.Properties.setValue("SimulatorScenarioEnabled", value);
    }

    static function getAltitudeMeters() as Float {
        return 5516.88;
    }

    // Release builds never apply the override, even if the property is set.
    (:debug)
    static function getOverrideAltitudeMeters() as Float? {
        if (isEnabled()) {
            return getAltitudeMeters();
        }
        return null;
    }

    (:release)
    static function getOverrideAltitudeMeters() as Float? {
        return null;
    }
}
