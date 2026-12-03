// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Lang;
import Toybox.WatchUi;

// City picker: "Off" (id -1) followed by every city, with the current choice focused.
class GmtCityMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Secondary GMT"});

        var cityModel = new GMTModel();
        var settings = new SummitSettings();
        var selectedIndex = settings.getSecondaryCityIndex();

        addItem(new WatchUi.MenuItem("Off", null, -1, null));
        var cityIndex;
        for (cityIndex = 0; cityIndex < cityModel.getCityCount(); cityIndex += 1) {
            addItem(new WatchUi.MenuItem(cityModel.getCityName(cityIndex), null, cityIndex, null));
        }

        if (selectedIndex < 0) {
            setFocus(0);
        } else {
            setFocus(selectedIndex + 1);
        }
    }
}

// Saves the chosen secondary city, refreshes the face and closes the menu.
class GmtCityMenuDelegate extends WatchUi.Menu2InputDelegate {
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
        settings.setSecondaryCityIndex(menuItem.getId() as Number);
        if (_view != null) {
            (_view as SummitGMTAltimeterView).refreshSettings();
        }
    }
}
