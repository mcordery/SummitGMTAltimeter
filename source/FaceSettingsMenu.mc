// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.WatchUi;

// Top-level on-watch settings menu: Secondary GMT, Temperature units, Altitude units, Pointer color.
class FaceSettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Settings"});
        addItem(new WatchUi.MenuItem("Secondary GMT", null, 0, null));
        addItem(new WatchUi.MenuItem("Temperature units", null, 1, null));
        addItem(new WatchUi.MenuItem("Altitude units", null, 2, null));
        addItem(new WatchUi.MenuItem("Pointer color", null, 3, null));
    }
}

// Opens the submenu for the selected item. Item ids: 0 city, 1 temperature, 2 altitude, 3 color.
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
        } else if (selection == 3) {
            WatchUi.pushView(
                new PointerThemeMenu(),
                new PointerThemeMenuDelegate(_view),
                WatchUi.SLIDE_IMMEDIATE
            );
        } else {
            throw new Lang.InvalidValueException("Unknown face settings menu item");
        }
    }
}

// Flightline (id 0, amber), Arctic (id 1, cyan) or Monochrome (id 2, off-white), with focus on
// the current choice.
class PointerThemeMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Pointer color"});
        addItem(new WatchUi.MenuItem("Flightline", null, 0, null));
        addItem(new WatchUi.MenuItem("Arctic", null, 1, null));
        addItem(new WatchUi.MenuItem("Monochrome", null, 2, null));

        var settings = new SummitSettings();
        setFocus(settings.getPointerThemeIndex());
    }
}

// Saves the chosen pointer theme, refreshes the face and closes the menu.
class PointerThemeMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _view as SummitGMTAltimeterView?;

    function initialize(view as SummitGMTAltimeterView?) {
        Menu2InputDelegate.initialize();
        _view = view;
    }

    // Applies the choice, redraws the face and returns to the settings menu.
    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        applySelection(menuItem);
        WatchUi.requestUpdate();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }

    // Stores the theme (the item id is the theme index) and tells the face to reload settings.
    function applySelection(menuItem as WatchUi.MenuItem) as Void {
        var settings = new SummitSettings();
        settings.setPointerTheme(menuItem.getId() as Number);
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
    }
}

// Fahrenheit (id 0) or Centigrade (id 1), with focus on the current choice.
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

// Saves the chosen temperature unit, refreshes the face and closes the menu.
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

// Feet (id 0) or Meters (id 1), with focus on the current choice.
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

// Saves the chosen altitude unit, refreshes the face and closes the menu.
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
