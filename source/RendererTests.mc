// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

// Draws into an off-screen buffer sized for the 260 px Fenix 7 Pro. Drawing also
// creates every vector font, so a missing font face makes these tests fail.
// Pixel assertions are not possible: Dc/BufferedBitmap.getPixel is unavailable at API 5.2.
class RendererTests {
    private static const _SIZE = 260;

    private static function drawFace(
        minute as Number,
        awake as Boolean,
        burnIn as Boolean,
        withData as Boolean
    ) as Void {
        var bitmap = Graphics.createBufferedBitmap({
            :width => _SIZE,
            :height => _SIZE
        }).get() as Graphics.BufferedBitmap;
        var altitude = new AltitudeModel();
        var city = null as Float?;
        var code = null as String?;
        var heading = null as Float?;
        var temperature = null as Float?;
        var trend = null as Float?;
        if (withData) {
            altitude.update(5516.88);
            city = 3.0;
            code = "TYO";
            heading = 275.0;
            temperature = 17.2;
            trend = -1.5;
        }
        new RingRenderer().draw(bitmap.getDc(), 12, minute, 30, awake, city, code, heading,
            altitude, temperature, trend, 2, 80.0, burnIn, new SummitSettings());
    }

    (:test)
    static function awakeFaceDrawsWithAllData(logger as Test.Logger) as Boolean {
        drawFace(10, true, false, true);
        return true;
    }

    (:test)
    static function faceDrawsWhenSensorDataIsMissing(logger as Test.Logger) as Boolean {
        drawFace(10, true, false, false);
        return true;
    }

    (:test)
    static function burnInSleepFaceDrawsForEveryShiftCorner(logger as Test.Logger) as Boolean {
        for (var minute = 0; minute < 4; minute += 1) {
            drawFace(minute, false, true, true);
            drawFace(minute, false, true, false);
        }
        return true;
    }
}
