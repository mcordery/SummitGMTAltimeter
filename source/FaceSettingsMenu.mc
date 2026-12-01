import Toybox.Lang;
import Toybox.WatchUi;

class FaceSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Settings"});
        addItem(new WatchUi.MenuItem("Secondary GMT", null, 0, null));
        addItem(new WatchUi.MenuItem("Temperature units", null, 1, null));
        addItem(new WatchUi.MenuItem("Altitude units", null, 2, null));
    }
}

class FaceSettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _view as SummitGMTAltimeterView?;

    function initialize(view as SummitGMTAltimeterView?) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        var selection = menuItem.getId() as Number;
        if (selection == 0) {
            WatchUi.pushView(
                new GmtCityMenu(),
                new GmtCityMenuDelegate(_view),
                WatchUi.SLIDE_IMMEDIATE
            );
        } else if (selection == 1) {
            WatchUi.pushView(
                new TemperatureUnitsMenu(),
                new TemperatureUnitsMenuDelegate(_view),
                WatchUi.SLIDE_IMMEDIATE
            );
        } else if (selection == 2) {
            WatchUi.pushView(
                new AltitudeUnitsMenu(),
                new AltitudeUnitsMenuDelegate(_view),
                WatchUi.SLIDE_IMMEDIATE
            );
        } else {
            throw new Lang.InvalidValueException("Unknown face settings menu item");
        }
    }
}

class TemperatureUnitsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Temperature"});
        addItem(new WatchUi.MenuItem("Fahrenheit", null, 0, null));
        addItem(new WatchUi.MenuItem("Centigrade", null, 1, null));

        var settings = new SummitSettings();
        if (settings.isTemperatureCelsius()) {
            setFocus(1);
        } else {
            setFocus(0);
        }
    }
}

class TemperatureUnitsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _view as SummitGMTAltimeterView?;

    function initialize(view as SummitGMTAltimeterView?) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        applySelection(menuItem);
        WatchUi.requestUpdate();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function applySelection(menuItem as WatchUi.MenuItem) as Void {
        var settings = new SummitSettings();
        settings.setTemperatureUnits(menuItem.getId() as Number);
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
    }
}

class AltitudeUnitsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Altitude"});
        addItem(new WatchUi.MenuItem("Feet", null, 0, null));
        addItem(new WatchUi.MenuItem("Meters", null, 1, null));

        var settings = new SummitSettings();
        if (settings.isAltitudeMetric()) {
            setFocus(1);
        } else {
            setFocus(0);
        }
    }
}

class AltitudeUnitsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _view as SummitGMTAltimeterView?;

    function initialize(view as SummitGMTAltimeterView?) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        applySelection(menuItem);
        WatchUi.requestUpdate();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    function applySelection(menuItem as WatchUi.MenuItem) as Void {
        var settings = new SummitSettings();
        settings.setAltitudeUnits(menuItem.getId() as Number);
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
    }
}
