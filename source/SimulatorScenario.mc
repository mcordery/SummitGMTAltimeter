// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Application;
import Toybox.Lang;

//! Test hook that lets the simulator show a fixed altitude (18,100 ft) without a real sensor.
//! The override is compiled out of release builds.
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

    // The scenario altitude in meters (about 18,100 ft, which selects the 10-20K ft range).
    static function getAltitudeMeters() as Float {
        return 5516.88;
    }

    // Debug builds only: the fixed altitude in meters when the scenario property is on, else
    // null so the real sensor reading is used.
    (:debug)
    static function getOverrideAltitudeMeters() as Float? {
        if (isEnabled()) {
            return getAltitudeMeters();
        }
        return null;
    }

    // Release builds never apply the override, even if the property is set.
    (:release)
    static function getOverrideAltitudeMeters() as Float? {
        return null;
    }
}
