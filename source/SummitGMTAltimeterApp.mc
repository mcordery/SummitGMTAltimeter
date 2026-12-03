// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Application;
import Toybox.WatchUi;

//! Application entry point: creates the watch face view and the on-watch settings menu.
class SummitGMTAltimeterApp extends Application.AppBase {
    private var _view as SummitGMTAltimeterView?;

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new SummitGMTAltimeterView();
        _view = view;
        return [ view ];
    }

    // Settings menu shown on the watch; the view is passed so selections refresh the face.
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [new FaceSettingsMenu(), new FaceSettingsMenuDelegate(_view)];
    }

    // Called when settings change (on the watch or in Garmin Connect): reload and redraw.
    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
        WatchUi.requestUpdate();
    }

}