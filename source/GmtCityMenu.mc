import Toybox.Lang;
import Toybox.WatchUi;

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
