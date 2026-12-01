import Toybox.Application;
import Toybox.WatchUi;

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

    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [new FaceSettingsMenu(), new FaceSettingsMenuDelegate(_view)];
    }

    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
        WatchUi.requestUpdate();
    }

}