// Required Notice: Copyright (c) 2026 mcordery (https://github.com/mcordery/SummitGMTAltimeter)
// Licensed under the PolyForm Noncommercial License 1.0.0.
// See the LICENSE file. Commercial use requires the copyright holder's written permission.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Draws all static rings and the analog display in one pass. The second hand is
//! omitted in low-power mode; the system refreshes the rest of the face once/minute.
class RingRenderer {
    // Colors (RGB). _MUTED is used for rings and secondary text; _COMPASS_DIM for the rose letters.
    private const _BACKGROUND = 0x000000;
    private const _INK = 0xFFFFFF;
    private const _MUTED = 0x858585;
    private const _SECONDS = 0xE33A32;
    // Length of the second hand's white tip, as a fraction of the hand length.
    private const _SECOND_HAND_TIP_LENGTH = 0.18;
    private const _ALTITUDE = 0xD6B65F;
    private const _COMPASS = 0x00FF00;
    // Compass letters exist only in Fenix 8/9 builds; Fenix 7 has no live heading.
    (:live_compass) private const _COMPASS_DIM = 0x7A7A7A;
    (:live_compass) private const _COMPASS_LABELS = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"];
    // Secondary-city pointer: yellow before noon, red from noon.
    private const _GMT_AM = 0xFFFF00;
    private const _GMT_PM = 0xFF0000;
    // Inner edge of the altitude ring as a fraction of the display radius.
    private const _ALTITUDE_INNER_RADIUS = 0.82;
    // Shrinks the clock face inside the altitude ring to leave room for the pointer band.
    private const _FACE_SCALE = 0.96;
    // Battery bar turns yellow at or below 20% and red at or below 10% (conventional levels).
    private const _BATTERY_YELLOW_PERCENT = 20.0;
    private const _BATTERY_RED_PERCENT = 10.0;
    // Altitude and compass label size in points at the 260 px reference; scaled per display.
    private const _ALTITUDE_LABEL_FONT_SIZE = 16;
    // The altitude units text is centered on the 5,500 ft mark (55th of 100 ticks, 198 degrees
    // clockwise from 12), which sits midway between the 5000 and 6000 labels.
    private const _ALTITUDE_UNITS_DEGREES = 198.0;
    // Hand dimensions are fractions of the display radius (or of the hand's own width/length).
    private const _HOUR_HAND_HALF_WIDTH = 0.055;
    private const _MINUTE_HAND_HALF_WIDTH = 0.050;
    private const _HAND_SHOULDER_WIDTH_RATIO = 0.68;
    private const _HAND_BORDER_WIDTH = 0.010;
    private const _HAND_TIP_LENGTH = 0.032;

    // Layout cache: computed once per display size by ensureLayout() and reused every redraw.
    private var _layoutInitialized as Boolean;
    private var _staticLabelsInitialized as Boolean;
    private var _layoutWidth as Number;
    private var _layoutHeight as Number;
    private var _cx as Float;
    private var _cy as Float;
    private var _radius as Float;
    private var _scale as Float;
    private var _outerRadius as Float;
    private var _altitudeInnerRadius as Float;
    private var _clockFaceRadius as Float;
    private var _altitudeLabelRadius as Float;
    private var _altitudeUnitsRadius as Float;
    private var _altitudePointerHalfWidth as Float;
    private var _gmtPointerHalfWidth as Float;
    private var _centerHubRadius as Float;
    private var _hourHandLength as Float;
    private var _minuteHandLength as Float;
    private var _secondHandLength as Float;
    private var _dateX as Float;
    private var _dateY as Float;
    private var _dateWidth as Float;
    private var _dateHeight as Float;
    private var _dateCenterX as Float;
    private var _temperatureCenterY as Float;
    private var _altitudeCenterY as Float;
    private var _batteryWindowX as Float;
    private var _batteryWindowWidth as Float;
    private var _pressureArrowCenterX as Float;
    private var _pressureArrowCenterY as Float;
    private var _pressureArrowHalfLength as Float;
    private var _pressureArrowHeadLength as Float;
    private var _headingY as Float;
    private var _twelveBlockX as Float;
    private var _twelveBlockY as Float;
    private var _twelveBlockWidth as Float;
    private var _twelveBlockHeight as Float;
    // Vector fonts and their heights, created in ensureLayout() with per-device fallback faces.
    private var _ringLabelFont as VectorFont?;
    private var _altitudeLabelFont as VectorFont?;
    private var _altitudeUnitsFont as VectorFont?;
    private var _dialNumeralFont as VectorFont?;
    private var _readoutFont as VectorFont?;
    private var _dialNumeralFontHeight as Number;
    private var _ringLabelFontHeight as Number;
    private var _readoutFontHeight as Number;
    // Precomputed tick endpoints (x1, y1, x2, y2 per tick), numeral positions, and label strings.
    private var _altitudeTickCoordinates as Array<Float>;
    private var _dialTickCoordinates as Array<Float>;
    private var _dialNumeralCoordinates as Array<Float>;
    private var _altitudeLabelDegrees as Array<Float>;
    private var _altitudeFeetLowLabels as Array<String>;
    private var _altitudeFeetHighLabels as Array<String>;
    private var _altitudeFeetTopLabels as Array<String>;
    private var _altitudeMetricLowLabels as Array<String>;
    private var _altitudeMetricHighLabels as Array<String>;
    private var _altitudeMetricTopLabels as Array<String>;
    private var _dialNumeralLabels as Array<String>;
    // Memoized date and temperature strings, rebuilt only when the value or units change.
    private var _cachedDate as Number?;
    private var _cachedDateLabel as String;
    private var _hasCachedTemperatureLabel as Boolean;
    private var _cachedTemperature as Float?;
    private var _cachedTemperatureIsCelsius as Boolean;
    private var _cachedTemperatureLabel as String;

    function initialize() {
        _layoutInitialized = false;
        _staticLabelsInitialized = false;
        _layoutWidth = 0;
        _layoutHeight = 0;
        _cx = 0.0;
        _cy = 0.0;
        _radius = 0.0;
        _scale = 1.0;
        _outerRadius = 0.0;
        _altitudeInnerRadius = 0.0;
        _clockFaceRadius = 0.0;
        _altitudeLabelRadius = 0.0;
        _altitudeUnitsRadius = 0.0;
        _altitudePointerHalfWidth = 0.0;
        _gmtPointerHalfWidth = 0.0;
        _centerHubRadius = 0.0;
        _hourHandLength = 0.0;
        _minuteHandLength = 0.0;
        _secondHandLength = 0.0;
        _dateX = 0.0;
        _dateY = 0.0;
        _dateWidth = 0.0;
        _dateHeight = 0.0;
        _dateCenterX = 0.0;
        _temperatureCenterY = 0.0;
        _altitudeCenterY = 0.0;
        _batteryWindowX = 0.0;
        _batteryWindowWidth = 0.0;
        _pressureArrowCenterX = 0.0;
        _pressureArrowCenterY = 0.0;
        _pressureArrowHalfLength = 0.0;
        _pressureArrowHeadLength = 0.0;
        _headingY = 0.0;
        _twelveBlockX = 0.0;
        _twelveBlockY = 0.0;
        _twelveBlockWidth = 0.0;
        _twelveBlockHeight = 0.0;
        _dialNumeralFontHeight = 0;
        _ringLabelFontHeight = 0;
        _readoutFontHeight = 0;
        _readoutFont = null;
        _altitudeLabelFont = null;
        _altitudeUnitsFont = null;
        _altitudeTickCoordinates = [];
        _dialTickCoordinates = [];
        _dialNumeralCoordinates = [];
        _altitudeLabelDegrees = [];
        _altitudeFeetLowLabels = [];
        _altitudeFeetHighLabels = [];
        _altitudeFeetTopLabels = [];
        _altitudeMetricLowLabels = [];
        _altitudeMetricHighLabels = [];
        _altitudeMetricTopLabels = [];
        _dialNumeralLabels = ["12", "2", "4", "6", "8", "10"];
        _cachedDate = null;
        _cachedDateLabel = "";
        _hasCachedTemperatureLabel = false;
        _cachedTemperature = null;
        _cachedTemperatureIsCelsius = false;
        _cachedTemperatureLabel = "--";
    }

    // Computes all size-dependent geometry, fonts and static label sets the first time, or when
    // the display size changes. Positions are fractions of the radius so one layout fits every
    // supported resolution (240-466 px).
    private function ensureLayout(dc as Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();
        if (_layoutInitialized && (_layoutWidth == width) && (_layoutHeight == height)) {
            return;
        }

        _layoutWidth = width;
        _layoutHeight = height;
        _cx = width / 2.0;
        _cy = height / 2.0;
        var radius = width;
        if (height < width) {
            radius = height;
        }
        _radius = radius / 2.0;
        _scale = _radius / 130.0;
        _outerRadius = _radius;
        _altitudeInnerRadius = _radius * _ALTITUDE_INNER_RADIUS;
        _clockFaceRadius = _radius * 0.72 * _FACE_SCALE;
        _altitudeLabelRadius = _radius * 0.915;
        _altitudeUnitsRadius = _radius * 0.985;
        _altitudePointerHalfWidth = _radius * 0.053;
        _gmtPointerHalfWidth = (_altitudeInnerRadius - _clockFaceRadius) / Math.sqrt(3.0);
        _centerHubRadius = _radius * 0.07;
        _hourHandLength = _radius * 0.42 * _FACE_SCALE;
        _minuteHandLength = _radius * 0.64 * _FACE_SCALE;
        _secondHandLength = _radius * 0.62 * _FACE_SCALE;
        _dateWidth = _radius * 0.22;
        _dateHeight = _radius * 0.16;
        _dateX = _cx + (_radius * 0.50 * _FACE_SCALE) - (_dateWidth / 2.0);
        _dateY = _cy - (_dateHeight / 2.0);
        _dateCenterX = _dateX + (_dateWidth / 2.0);
        _temperatureCenterY = _cy + (_radius * 0.20);
        _altitudeCenterY = _cy + (_radius * 0.34);
        _headingY = _cy - (_radius * 0.32);
        _pressureArrowCenterX = _cx + (_radius * 0.25);
        _pressureArrowCenterY = _temperatureCenterY;
        _pressureArrowHalfLength = _radius * 0.075;
        _pressureArrowHeadLength = _radius * 0.035;
        _batteryWindowWidth = _dateWidth;
        _batteryWindowX = _cx - (_radius * 0.50 * _FACE_SCALE)
            - (_dateWidth / 2.0);
        // Font face lists are tried in order; availability differs per device family (Solar
        // models lack Swiss721 and RobotoRegular), so a missing face must never crash the face.
        var readoutFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(20)
        });
        if (readoutFont == null) {
            throw new Lang.InvalidValueException("No vector font available for dial readouts");
        }
        _readoutFont = readoutFont as VectorFont;
        _readoutFontHeight = Graphics.getFontHeight(_readoutFont as VectorFont);
        _twelveBlockWidth = _radius * 0.10;
        _twelveBlockX = _cx - (_twelveBlockWidth / 2.0);
        _twelveBlockY = _cy - (_radius * 0.70 * _FACE_SCALE);
        _twelveBlockHeight = _radius * 0.08;

        var ringLabelFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(14)
        });
        if (ringLabelFont == null) {
            throw new Lang.InvalidValueException("No vector font available for radial scale labels");
        }
        _ringLabelFont = ringLabelFont as VectorFont;
        _ringLabelFontHeight = Graphics.getFontHeight(_ringLabelFont as VectorFont);

        var altitudeLabelFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(_ALTITUDE_LABEL_FONT_SIZE)
        });
        if (altitudeLabelFont == null) {
            throw new Lang.InvalidValueException("No vector font available for altitude scale labels");
        }
        _altitudeLabelFont = altitudeLabelFont as VectorFont;
        // Smaller than the numerals so METERS fits between the neighboring scale labels.
        var altitudeUnitsFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(9)
        });
        if (altitudeUnitsFont == null) {
            throw new Lang.InvalidValueException("No vector font available for altitude units");
        }
        _altitudeUnitsFont = altitudeUnitsFont as VectorFont;
        var dialNumeralFont = Graphics.getVectorFont({
            :face => ["Swiss721Bold", "RobotoBold", "RobotoCondensedBold", "RobotoRegular"],
            :size => scaledFontSize(22)
        });
        if (dialNumeralFont == null) {
            throw new Lang.InvalidValueException("No vector font available for dial numerals");
        }
        _dialNumeralFont = dialNumeralFont as VectorFont;
        _dialNumeralFontHeight = Graphics.getFontHeight(_dialNumeralFont as VectorFont);

        // Label sets for the three ranges in each unit system are built once.
        cacheAltitudeTicks();
        cacheDialTicksAndNumerals();
        if (!_staticLabelsInitialized) {
            _altitudeFeetLowLabels = RingRenderer.buildAltitudeLabels(0, 1000);
            _altitudeFeetHighLabels = RingRenderer.buildAltitudeLabels(10000, 1000);
            _altitudeFeetTopLabels = RingRenderer.buildAltitudeLabels(20000, 1000);
            _altitudeMetricLowLabels = RingRenderer.buildAltitudeLabels(0, 300);
            _altitudeMetricHighLabels = RingRenderer.buildAltitudeLabels(3000, 300);
            _altitudeMetricTopLabels = RingRenderer.buildAltitudeLabels(6000, 300);
            _staticLabelsInitialized = true;
        }
        _layoutInitialized = true;
    }

    // Precomputes the 100 altitude-ring tick quadrilaterals (3.6 degrees apart, 12 o'clock
    // first, 8 coordinates each): 1,000-unit marks (every 10th) are widest, 500-unit marks
    // (every 5th) are longer, the rest are minor. Ticks start at the ring's inner rim and extend
    // outward. They are filled polygons rather than thick lines because angled thick lines
    // render with uneven width and ragged ends; a polygon has the same width at every angle.
    private function cacheAltitudeTicks() as Void {
        var coordinates = [];
        var mark;
        for (mark = 0; mark < 100; mark += 1) {
            var length = _radius * 0.03;
            var penWidth = 1;
            if ((mark % 10) == 0) {
                penWidth = 3;
            } else if ((mark % 5) == 0) {
                length = _radius * 0.05;
                penWidth = 2;
            }

            var radians = ((mark * 3.6 - 90.0) * Math.PI) / 180.0;
            var cos = Math.cos(radians);
            var sin = Math.sin(radians);
            var halfWidth = (penWidth * _scale) / 2.0;
            var sideX = -sin * halfWidth;
            var sideY = cos * halfWidth;
            var innerX = _cx + (cos * _altitudeInnerRadius);
            var innerY = _cy + (sin * _altitudeInnerRadius);
            var outerX = _cx + (cos * (_altitudeInnerRadius + length));
            var outerY = _cy + (sin * (_altitudeInnerRadius + length));
            coordinates.add(innerX + sideX);
            coordinates.add(innerY + sideY);
            coordinates.add(outerX + sideX);
            coordinates.add(outerY + sideY);
            coordinates.add(outerX - sideX);
            coordinates.add(outerY - sideY);
            coordinates.add(innerX - sideX);
            coordinates.add(innerY - sideY);
        }
        _altitudeTickCoordinates = coordinates;
    }

    // Precomputes the clock face geometry: 59 minute/hour tick quadrilaterals (the 12 o'clock
    // position is drawn separately as a block marker), the six even-hour numeral centers, and
    // the angle of each of the ten altitude labels (36 degrees apart).
    private function cacheDialTicksAndNumerals() as Void {
        var tickCoordinates = [];
        var mark;
        for (mark = 1; mark < 60; mark += 1) {
            var radians = ((mark * 6.0 - 90.0) * Math.PI) / 180.0;
            var cos = Math.cos(radians);
            var sin = Math.sin(radians);
            var innerRadius = _radius * 0.70 * _FACE_SCALE;
            var outerRadius = _radius * 0.682 * _FACE_SCALE;
            var penWidth = 1;
            if ((mark % 5) == 0) {
                outerRadius = _radius * 0.65 * _FACE_SCALE;
                penWidth = 3;
            }
            if ((mark % 15) == 0) {
                outerRadius = _radius * 0.635 * _FACE_SCALE;
                penWidth = 4;
            }
            var halfWidth = scaledPenWidth(penWidth) / 2.0;
            var sideX = -sin;
            var sideY = cos;
            var innerX = _cx + (cos * innerRadius);
            var innerY = _cy + (sin * innerRadius);
            var outerX = _cx + (cos * outerRadius);
            var outerY = _cy + (sin * outerRadius);
            tickCoordinates.add(innerX + (sideX * halfWidth));
            tickCoordinates.add(innerY + (sideY * halfWidth));
            tickCoordinates.add(outerX + (sideX * halfWidth));
            tickCoordinates.add(outerY + (sideY * halfWidth));
            tickCoordinates.add(outerX - (sideX * halfWidth));
            tickCoordinates.add(outerY - (sideY * halfWidth));
            tickCoordinates.add(innerX - (sideX * halfWidth));
            tickCoordinates.add(innerY - (sideY * halfWidth));
        }
        _dialTickCoordinates = tickCoordinates;

        var numeralCoordinates = [];
        var numeralIndex;
        for (numeralIndex = 0; numeralIndex < 6; numeralIndex += 1) {
            var degrees = numeralIndex * 60.0;
            var radians = ((degrees - 90.0) * Math.PI) / 180.0;
            numeralCoordinates.add(_cx + (Math.cos(radians) * _radius * 0.52 * _FACE_SCALE));
            numeralCoordinates.add(_cy + (Math.sin(radians) * _radius * 0.52 * _FACE_SCALE));
        }
        _dialNumeralCoordinates = numeralCoordinates;

        var labelDegrees = [];
        for (numeralIndex = 0; numeralIndex < 10; numeralIndex += 1) {
            labelDegrees.add(numeralIndex * 36.0);
        }
        _altitudeLabelDegrees = labelDegrees;
    }

    // Scales a font size defined for the 260 px reference display to the current display.
    private function scaledFontSize(size as Number) as Number {
        var scaled = (size * _scale + 0.5).toNumber();
        if (scaled < 1) {
            return 1;
        }
        return scaled;
    }

    // Scales a pen width defined for the 260 px reference display; never returns less than 1.
    private function scaledPenWidth(width as Number) as Number {
        var scaled = (width * _scale + 0.5).toNumber();
        if (scaled < 1) {
            return 1;
        }
        return scaled;
    }

    // Builds the ten ring labels for one altitude range, starting at rangeStart and stepping by
    // tickInterval (for example 0..9,000 ft or 3,000..5,700 m). The range's end value is omitted.
    static function buildAltitudeLabels(
        rangeStart as Number,
        tickInterval as Number
    ) as Array<String> {
        var labels = [];
        var index;
        for (index = 0; index < 10; index += 1) {
            labels.add(RingRenderer.formatAltitudeTick(rangeStart + (index * tickInterval)));
        }
        return labels;
    }

    // Draws one complete frame. Layers, bottom to top: compass letters, secondary-city pointer,
    // compass pointer (so it sits over the city pointer), case rings that mask the pointers'
    // bases, altitude scale, readout windows and battery, dial marks, heading text, hour and
    // minute hands, the red second hand (awake only), the altitude pointer, and the center hub.
    // On burn-in-protected (AMOLED) displays the asleep face is a separate minimal drawing.
    function draw(
        dc as Dc,
        hour as Number,
        minute as Number,
        second as Number,
        awake as Boolean,
        cityTime as Float?,
        cityCode as String?,
        compassHeading as Float?,
        altitude as AltitudeModel,
        temperature as Float?,
        pressureChangeHpa as Float?,
        dayOfMonth as Number,
        battery as Float,
        requiresBurnInProtection as Boolean,
        settings as SummitSettings
    ) as Void {
        ensureLayout(dc);
        var cx = _cx;
        var cy = _cy;
        if (requiresBurnInProtection && !awake) {
            drawBurnInProtectedFace(dc, hour, minute);
            return;
        }

        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        drawCompassRose(dc);

        if (cityTime != null) {
            var cityHour = cityTime as Float;
            var cityAngle = GMTModel.getPointerAngle(cityHour);
            var gmtColor = _GMT_AM;
            if (GMTModel.isPM(cityHour)) {
                gmtColor = _GMT_PM;
            }
            drawGMTPointer(dc, cx, cy, cityAngle, gmtColor);
        }

        if (compassHeading != null) {
            drawCompassPointer(dc, cx, cy, compassHeading as Float);
        }

        drawCaseRings(dc, cx, cy);
        drawAltitudeScale(dc, altitude, settings.isAltitudeMetric());

        drawWindows(dc, temperature, dayOfMonth, altitude, pressureChangeHpa, settings);
        drawBatteryIndicator(dc, battery);
        drawDialIndices(dc);
        if (compassHeading != null) {
            drawHeadingReadout(dc, compassHeading as Float);
        }
        var handAccentColor = settings.getGMTColor();
        drawHourHand(dc, cx, cy, hour, minute, second, handAccentColor);
        drawMinuteHand(dc, cx, cy, minute, second, handAccentColor);
        if (awake) {
            drawSecondHand(dc, cx, cy, second);
        }
        if (altitude.hasAltitude()) {
            var altitudeTickOuterRadius = _altitudeInnerRadius + (_radius * 0.05);
            var altitudePointerOuterRadius = _outerRadius - (1.5 * _scale);
            drawPointer(dc, cx, cy, altitude.getPointerFraction() * 360.0,
                altitudeTickOuterRadius, altitudePointerOuterRadius,
                _altitudePointerHalfWidth, _ALTITUDE);
        }
        drawCenter(dc, cx, cy);
    }

    // Asleep face for AMOLED displays: black background with only the light-gray hour and
    // minute hands, to limit lit pixels and burn-in.
    private function drawBurnInProtectedFace(
        dc as Dc,
        hour as Number,
        minute as Number
    ) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Move the hand pivot through four corners so no pixel stays lit
        // for more than a minute or two.
        var shift = 3.0 * _scale;
        var offsetX = shift;
        var offsetY = shift;
        var step = minute % 4;
        if (step == 1 || step == 2) {
            offsetX = -shift;
        }
        if (step >= 2) {
            offsetY = -shift;
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.setPenWidth(scaledPenWidth(2));
        drawHandLine(dc, _cx + offsetX, _cy + offsetY,
            ((((hour % 12) * 60.0) + minute) / 720.0) * 360.0,
            _hourHandLength);
        drawHandLine(dc, _cx + offsetX, _cy + offsetY,
            (minute / 60.0) * 360.0, _minuteHandLength);
    }

    // Compass letters are Fenix 8/9 only; Fenix 7 builds use the empty variant below.
    // Dim cardinal letters sit in the band between the clock face and the
    // altitude ring, with their tops pointing outward like a compass rose.
    (:live_compass)
    private function drawCompassRose(dc as Dc) as Void {
        var radius = ((_clockFaceRadius + _altitudeInnerRadius) / 2.0)
            - (_ringLabelFontHeight * 0.5) + (_radius * 0.012);
        for (var i = 0; i < 8; i += 1) {
            drawRadialLabel(dc, _cx, _cy, _altitudeLabelFont as VectorFont,
                _COMPASS_LABELS[i], i * 45.0, radius, _COMPASS_DIM);
        }
    }

    // Fenix 7 variant: no compass letters.
    (:no_compass)
    private function drawCompassRose(dc as Dc) as Void {
    }

    // Draws the current heading as whole degrees (0-359, no cardinal) under the 12 o'clock block,
    // in the same green as the compass pointer.
    private function drawHeadingReadout(dc as Dc, degrees as Float) as Void {
        var heading = degrees.toNumber() % 360;
        drawDialText(dc, _cx, _headingY, _readoutFont as VectorFont,
            heading.toString() + "°", _COMPASS, _readoutFontHeight);
    }

    // Draws the case rings: fills the clock face black (masking the pointer bases), then
    // outlines the clock face and the inner edge of the altitude ring.
    private function drawCaseRings(dc as Dc, cx as Float, cy as Float) as Void {
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.fillCircle(cx, cy, _clockFaceRadius);
        dc.setColor(_MUTED, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        dc.drawCircle(cx, cy, _altitudeInnerRadius);
        dc.drawCircle(cx, cy, _clockFaceRadius);
    }

    // Draws the 100 altitude ticks and the ten radial labels for the active range and unit.
    private function drawAltitudeScale(
        dc as Dc,
        altitude as AltitudeModel,
        isMetric as Boolean
    ) as Void {
        var tickCoordinates = _altitudeTickCoordinates;
        var mark;
        dc.setColor(_INK, _BACKGROUND);
        for (mark = 0; mark < 100; mark += 1) {
            var coordinateIndex = mark * 8;
            dc.fillPolygon([
                [tickCoordinates[coordinateIndex], tickCoordinates[coordinateIndex + 1]],
                [tickCoordinates[coordinateIndex + 2], tickCoordinates[coordinateIndex + 3]],
                [tickCoordinates[coordinateIndex + 4], tickCoordinates[coordinateIndex + 5]],
                [tickCoordinates[coordinateIndex + 6], tickCoordinates[coordinateIndex + 7]]
            ]);
        }

        var rangeIndex = altitude.getRangeIndex();
        var labels = _altitudeFeetLowLabels;
        if (isMetric) {
            labels = _altitudeMetricLowLabels;
            if (rangeIndex == 1) {
                labels = _altitudeMetricHighLabels;
            } else if (rangeIndex == 2) {
                labels = _altitudeMetricTopLabels;
            }
        } else if (rangeIndex == 1) {
            labels = _altitudeFeetHighLabels;
        } else if (rangeIndex == 2) {
            labels = _altitudeFeetTopLabels;
        }
        var labelFont = _altitudeLabelFont as VectorFont;
        var glyphHeight = dc.getFontHeight(labelFont) * 0.47;
        dc.setColor(_INK, _BACKGROUND);
        for (mark = 0; mark < 10; mark += 1) {
            var degrees = _altitudeLabelDegrees[mark] as Float;
            if (degrees > 90.0 && degrees < 270.0) {
                // Below the 9-to-3 line: counter-clockwise so the numbers read upright, left to
                // right. Glyph tops point inward, so the baseline radius moves out by the glyph
                // height to keep the digits in the same band.
                dc.drawRadialText(_cx, _cy, labelFont, labels[mark],
                    Graphics.TEXT_JUSTIFY_CENTER, 90.0 - degrees,
                    _altitudeLabelRadius + glyphHeight,
                    Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE);
            } else {
                drawRadialLabel(dc, _cx, _cy, labelFont, labels[mark], degrees,
                    _altitudeLabelRadius, _INK);
            }
        }
    }

    // Writes FEET or METERS along the outermost edge of the altitude ring, centered on the line
    // from the dial center through the 5,500 mark (198 degrees clockwise from 12), in the
    // altitude pointer color. Counter-clockwise text keeps the glyphs upright along the bottom
    // of the dial.
    private function drawAltitudeUnitsArc(dc as Dc, isMetric as Boolean) as Void {
        var text = "FEET";
        if (isMetric) {
            text = "METERS";
        }
        dc.setColor(_ALTITUDE, _BACKGROUND);
        dc.drawRadialText(
            _cx,
            _cy,
            _altitudeUnitsFont as VectorFont,
            text,
            Graphics.TEXT_JUSTIFY_CENTER,
            90.0 - _ALTITUDE_UNITS_DEGREES,
            _altitudeUnitsRadius,
            Graphics.RADIAL_TEXT_DIRECTION_COUNTER_CLOCKWISE
        );
    }

    // Formats one altitude label: just the number in both unit systems (the units arc and the
    // readout show the unit).
    static function formatAltitudeTick(altitude as Number) as String {
        return altitude.toString();
    }

    // Draws text along a circle of the given radius, centered at clockwiseDegrees (0 = 12
    // o'clock, increasing clockwise), with the glyph tops pointing outward. drawRadialText
    // measures angles counter-clockwise from 3 o'clock, hence the 90 - degrees conversion.
    private function drawRadialLabel(
        dc as Dc,
        cx as Float,
        cy as Float,
        font as VectorFont,
        label as String,
        clockwiseDegrees as Float,
        radius as Float,
        color as Number
    ) as Void {
        dc.setColor(color, _BACKGROUND);
        dc.drawRadialText(
            cx,
            cy,
            font,
            label,
            Graphics.TEXT_JUSTIFY_CENTER,
            90.0 - clockwiseDegrees,
            radius,
            Graphics.RADIAL_TEXT_DIRECTION_CLOCKWISE
        );
    }

    // Draws the 12 o'clock split block marker, the 59 minute/hour ticks from the cached
    // quadrilaterals, and the even-hour numerals (12, 2, 4, 6, 8, 10).
    private function drawDialIndices(dc as Dc) as Void {
        var mark;
        var tickCoordinates = _dialTickCoordinates;
        dc.setColor(_INK, _BACKGROUND);
        var indexGap = scaledPenWidth(1) / 2.0;
        var indexBevel = _twelveBlockWidth * 0.14;
        var indexBottom = _twelveBlockY + _twelveBlockHeight;
        var indexRight = _twelveBlockX + _twelveBlockWidth;
        dc.fillPolygon([
            [_twelveBlockX, _twelveBlockY],
            [_cx - indexGap, _twelveBlockY],
            [_cx - indexGap, indexBottom],
            [_twelveBlockX + indexBevel, indexBottom],
            [_twelveBlockX, indexBottom - indexBevel]
        ]);
        dc.fillPolygon([
            [_cx + indexGap, _twelveBlockY],
            [indexRight, _twelveBlockY],
            [indexRight, indexBottom - indexBevel],
            [indexRight - indexBevel, indexBottom],
            [_cx + indexGap, indexBottom]
        ]);
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(1));
        dc.drawLine(_cx, _twelveBlockY + _scale, _cx, indexBottom);
        dc.setColor(_INK, _BACKGROUND);
        for (mark = 0; mark < 59; mark += 1) {
            var coordinateIndex = mark * 8;
            dc.fillPolygon([
                [tickCoordinates[coordinateIndex], tickCoordinates[coordinateIndex + 1]],
                [tickCoordinates[coordinateIndex + 2], tickCoordinates[coordinateIndex + 3]],
                [tickCoordinates[coordinateIndex + 4], tickCoordinates[coordinateIndex + 5]],
                [tickCoordinates[coordinateIndex + 6], tickCoordinates[coordinateIndex + 7]]
            ]);
        }

        var numeralFont = _dialNumeralFont as VectorFont;
        var numeralIndex;
        for (numeralIndex = 0; numeralIndex < 6; numeralIndex += 1) {
            var coordinateIndex = numeralIndex * 2;
            drawDialText(
                dc,
                _dialNumeralCoordinates[coordinateIndex],
                _dialNumeralCoordinates[coordinateIndex + 1],
                numeralFont,
                _dialNumeralLabels[numeralIndex],
                _INK,
                _dialNumeralFontHeight
            );
        }
    }

    // Draws the minute hand; its angle includes the seconds so it moves smoothly.
    private function drawMinuteHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        minute as Number,
        second as Number,
        handAccentColor as Number
    ) as Void {
        var minuteAngle = ((minute + (second / 60.0)) / 60.0) * 360.0;
        drawClockHand(dc, cx, cy, minuteAngle, _minuteHandLength,
            _radius * _MINUTE_HAND_HALF_WIDTH, handAccentColor);
    }

    // Draws the hour hand on a 12-hour dial; its angle includes minutes and seconds.
    private function drawHourHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        hour as Number,
        minute as Number,
        second as Number,
        handAccentColor as Number
    ) as Void {
        var hourAngle = ((((hour % 12) * 3600.0) + (minute * 60.0) + second)
            / 43200.0) * 360.0;
        drawClockHand(dc, cx, cy, hourAngle, _hourHandLength,
            _radius * _HOUR_HAND_HALF_WIDTH, handAccentColor);
    }

    // Draws the thin red second hand with a short white tip. Only called while awake.
    private function drawSecondHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        second as Number
    ) as Void {
        var degrees = (second / 60.0) * 360.0;
        var redLength = _secondHandLength * (1.0 - _SECOND_HAND_TIP_LENGTH);
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var alongX = Math.cos(radians);
        var alongY = Math.sin(radians);
        var tipStartX = cx + (alongX * redLength);
        var tipStartY = cy + (alongY * redLength);

        dc.setColor(_SECONDS, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        drawHandLine(dc, cx, cy, degrees, redLength);
        dc.setColor(_INK, _BACKGROUND);
        dc.drawLine(tipStartX, tipStartY,
            cx + (alongX * _secondHandLength),
            cy + (alongY * _secondHandLength));
    }

    // Draws the readouts: the date window at 3 o'clock, temperature and altitude on the lower
    // centerline, and the pressure-trend arrow beside the temperature when a trend is known.
    private function drawWindows(
        dc as Dc,
        temperature as Float?,
        dayOfMonth as Number,
        altitude as AltitudeModel,
        pressureChangeHpa as Float?,
        settings as SummitSettings
    ) as Void {
        drawWindowFrame(dc, _dateX, _dateY, _dateWidth, _dateHeight);

        drawDialText(dc, _cx, _temperatureCenterY,
            _readoutFont as VectorFont, getTemperatureText(temperature, settings), _INK,
            _readoutFontHeight);
        drawWindowText(dc, _dateCenterX, _cy, _ringLabelFont as VectorFont,
            getDateLabel(dayOfMonth), _ringLabelFontHeight);

        drawDialText(dc, _cx, _altitudeCenterY, _readoutFont as VectorFont,
            altitude.getAltitudeLabel(settings.isAltitudeMetric()), _ALTITUDE,
            _readoutFontHeight);
        if (pressureChangeHpa != null) {
            drawPressureTrendArrow(dc, pressureChangeHpa as Float);
        }
    }

    // Returns the temperature label such as "63°F" ("--" when unavailable), converting from
    // Celsius for Fahrenheit and rounding to a whole degree. The string is cached until the
    // value or unit changes to avoid rebuilding it on every redraw.
    private function getTemperatureText(temperature as Float?, settings as SummitSettings) as String {
        var isCelsius = settings.isTemperatureCelsius();
        if (!_hasCachedTemperatureLabel
            || (_cachedTemperature != temperature)
            || (_cachedTemperatureIsCelsius != isCelsius)) {
            _cachedTemperature = temperature;
            _cachedTemperatureIsCelsius = isCelsius;
            _hasCachedTemperatureLabel = true;
            if (temperature == null) {
                _cachedTemperatureLabel = "--";
            } else {
                var value = temperature as Float;
                var units = "C";
                if (!isCelsius) {
                    value = (value * 1.8) + 32.0;
                    units = "F";
                }
                var rounded = value;
                if (value < 0.0) {
                    rounded = (value - 0.5).toNumber();
                } else {
                    rounded = (value + 0.5).toNumber();
                }
                _cachedTemperatureLabel = rounded.toString() + "°" + units;
            }
        }
        return _cachedTemperatureLabel;
    }

    // Returns the day of month as text, cached so the string is rebuilt only when the day changes.
    private function getDateLabel(dayOfMonth as Number) as String {
        if (_cachedDate != dayOfMonth) {
            _cachedDate = dayOfMonth;
            _cachedDateLabel = dayOfMonth.format("%02d");
        }
        return _cachedDateLabel;
    }

    // Draws the pressure-trend arrow beside the temperature. Its slope follows the rate of
    // change (hPa per three hours) and its color encodes the trend: white rising, gray steady,
    // yellow falling, red falling fast (thresholds +1, -1 and -2 hPa).
    private function drawPressureTrendArrow(
        dc as Dc,
        changeHpaOverThreeHours as Float
    ) as Void {
        var color = Graphics.COLOR_LT_GRAY;
        if (changeHpaOverThreeHours > 1.0) {
            color = Graphics.COLOR_WHITE;
        } else if (changeHpaOverThreeHours < -2.0) {
            color = Graphics.COLOR_RED;
        } else if (changeHpaOverThreeHours < -1.0) {
            color = Graphics.COLOR_YELLOW;
        }

        var slope = BarometricTrendModel.getArrowSlope(changeHpaOverThreeHours);
        var tipX = _pressureArrowCenterX + _pressureArrowHalfLength;
        var tipY = _pressureArrowCenterY - (slope * _pressureArrowHalfLength);
        var tailX = _pressureArrowCenterX - _pressureArrowHalfLength;
        var tailY = _pressureArrowCenterY + (slope * _pressureArrowHalfLength);
        var vectorLength = Math.sqrt(1.0 + (slope * slope));
        var unitX = 1.0 / vectorLength;
        var unitY = -slope / vectorLength;
        var backX = tipX - (unitX * _pressureArrowHeadLength);
        var backY = tipY - (unitY * _pressureArrowHeadLength);
        var perpendicularX = -unitY;
        var perpendicularY = unitX;
        var headHalfWidth = _pressureArrowHeadLength * 0.55;

        dc.setColor(color, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(1));
        dc.drawLine(tailX, tailY, tipX, tipY);
        dc.drawLine(tipX, tipY,
            backX + (perpendicularX * headHalfWidth),
            backY + (perpendicularY * headHalfWidth));
        dc.drawLine(tipX, tipY,
            backX - (perpendicularX * headHalfWidth),
            backY - (perpendicularY * headHalfWidth));
    }

    // Draws a recessed, beveled readout window (outer bevel, then an inset black well). The
    // date and battery windows share this so they are exactly the same size and style.
    private function drawWindowFrame(
        dc as Dc,
        x as Float,
        y as Float,
        width as Float,
        height as Float
    ) as Void {
        dc.setColor(0x454545, 0x454545);
        dc.fillRectangle(x, y, width, height);
        var bevelWidth = scaledPenWidth(1);
        dc.setPenWidth(bevelWidth);
        dc.setColor(0x080808, _BACKGROUND);
        dc.drawLine(x, y, x + width, y);
        dc.drawLine(x, y, x, y + height);
        dc.setColor(0xA0A0A0, _BACKGROUND);
        dc.drawLine(x, y + height, x + width, y + height);
        dc.drawLine(x + width, y, x + width, y + height);

        var inset = bevelWidth * 2;
        var innerX = x + inset;
        var innerY = y + inset;
        var innerWidth = width - (inset * 2);
        var innerHeight = height - (inset * 2);
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.fillRectangle(innerX, innerY, innerWidth, innerHeight);
        dc.setPenWidth(bevelWidth);
        dc.setColor(0x000000, _BACKGROUND);
        dc.drawLine(innerX, innerY, innerX + innerWidth, innerY);
        dc.drawLine(innerX, innerY, innerX, innerY + innerHeight);
        dc.setColor(0x505050, _BACKGROUND);
        dc.drawLine(innerX, innerY + innerHeight,
            innerX + innerWidth, innerY + innerHeight);
        dc.drawLine(innerX + innerWidth, innerY,
            innerX + innerWidth, innerY + innerHeight);
    }

    // Draws the battery gauge in a window mirroring the date window at 9 o'clock: a text-free
    // bar that shrinks with charge (green, yellow at 20% or less, red at 10% or less).
    private function drawBatteryIndicator(dc as Dc, battery as Float) as Void {
        drawWindowFrame(dc, _batteryWindowX, _dateY, _batteryWindowWidth, _dateHeight);
        var fraction = battery / 100.0;
        if (fraction < 0.0) {
            fraction = 0.0;
        } else if (fraction > 1.0) {
            fraction = 1.0;
        }
        var barColor = Graphics.COLOR_GREEN;
        if (battery <= _BATTERY_RED_PERCENT) {
            barColor = Graphics.COLOR_RED;
        } else if (battery <= _BATTERY_YELLOW_PERCENT) {
            barColor = Graphics.COLOR_YELLOW;
        }
        var margin = scaledPenWidth(1) * 4;
        var barWidth = (_batteryWindowWidth - (2.0 * margin)) * fraction;
        if (barWidth < 1.0) {
            barWidth = 1.0;
        }
        dc.setColor(barColor, barColor);
        dc.fillRectangle(_batteryWindowX + margin, _dateY + margin,
            barWidth, _dateHeight - (2.0 * margin));
    }

    // Draws the black center hub with a white outline over the hand roots. Drawn last.
    private function drawCenter(dc as Dc, cx as Float, cy as Float) as Void {
        dc.setColor(_BACKGROUND, _INK);
        dc.fillCircle(cx, cy, _centerHubRadius);
        dc.setColor(_INK, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(1));
        dc.drawCircle(cx, cy, _centerHubRadius);
    }

    // Draws a tapered hour/minute hand pointing at the given clockwise angle: a themed-color
    // outline polygon (root, shoulder, tip) with a smaller white polygon inset on top.
    // length is from the center to the tip; halfWidth is the half width at the root.
    private function drawClockHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        degrees as Float,
        length as Float,
        halfWidth as Float,
        handAccentColor as Number
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var alongX = Math.cos(radians);
        var alongY = Math.sin(radians);
        var sideX = -alongY;
        var sideY = alongX;
        var rootRadius = _radius * 0.035;
        var shoulderRadius = length - (_radius * _HAND_TIP_LENGTH);
        var shoulderHalfWidth = halfWidth * _HAND_SHOULDER_WIDTH_RATIO;
        var rootX = cx + (alongX * rootRadius);
        var rootY = cy + (alongY * rootRadius);
        var shoulderX = cx + (alongX * shoulderRadius);
        var shoulderY = cy + (alongY * shoulderRadius);
        var tipX = cx + (alongX * length);
        var tipY = cy + (alongY * length);
        var borderWidth = _radius * _HAND_BORDER_WIDTH;

        dc.setColor(handAccentColor, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [rootX + (sideX * halfWidth), rootY + (sideY * halfWidth)],
            [shoulderX + (sideX * shoulderHalfWidth), shoulderY + (sideY * shoulderHalfWidth)],
            [tipX, tipY],
            [shoulderX - (sideX * shoulderHalfWidth), shoulderY - (sideY * shoulderHalfWidth)],
            [rootX - (sideX * halfWidth), rootY - (sideY * halfWidth)]
        ]);

        // The inner apex sits back far enough to keep the border even along the slanted edges.
        var innerRootRadius = rootRadius + borderWidth;
        var innerShoulderRadius = shoulderRadius - (borderWidth * 0.4);
        var innerTipRadius = length - (borderWidth * 1.4);
        var innerRootHalfWidth = halfWidth - borderWidth;
        var innerShoulderHalfWidth = shoulderHalfWidth - borderWidth;
        var innerRootX = cx + (alongX * innerRootRadius);
        var innerRootY = cy + (alongY * innerRootRadius);
        var innerShoulderX = cx + (alongX * innerShoulderRadius);
        var innerShoulderY = cy + (alongY * innerShoulderRadius);
        var innerTipX = cx + (alongX * innerTipRadius);
        var innerTipY = cy + (alongY * innerTipRadius);

        dc.setColor(_INK, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [innerRootX + (sideX * innerRootHalfWidth), innerRootY + (sideY * innerRootHalfWidth)],
            [innerShoulderX + (sideX * innerShoulderHalfWidth), innerShoulderY + (sideY * innerShoulderHalfWidth)],
            [innerTipX, innerTipY],
            [innerShoulderX - (sideX * innerShoulderHalfWidth), innerShoulderY - (sideY * innerShoulderHalfWidth)],
            [innerRootX - (sideX * innerRootHalfWidth), innerRootY - (sideY * innerRootHalfWidth)]
        ]);
    }

    // Draws a single line from (cx, cy) at a clockwise angle in degrees, in the current color.
    private function drawHandLine(dc as Dc, cx as Lang.Numeric, cy as Lang.Numeric, degrees as Lang.Numeric, length as Lang.Numeric) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        dc.drawLine(cx, cy, cx + (Math.cos(radians) * length),
            cy + (Math.sin(radians) * length));
    }

    // Draws the altitude pointer: a filled arc-sector between innerRadius and outerRadius,
    // centered on the given clockwise angle, with a black center line down its middle.
    private function drawPointer(
        dc as Dc,
        cx as Lang.Numeric,
        cy as Lang.Numeric,
        degrees as Lang.Numeric,
        innerRadius as Float,
        outerRadius as Float,
        halfWidth as Float,
        color as Number
    ) as Void {
        var centerRadius = (innerRadius + outerRadius) / 2.0;
        var halfAngleDegrees = (halfWidth / centerRadius) * 180.0 / Math.PI;
        var arcSegments = 6;
        var points = [];
        var segment;
        var angle;
        var radians;
        for (segment = 0; segment <= arcSegments; segment += 1) {
            angle = (degrees - halfAngleDegrees)
                + ((2.0 * halfAngleDegrees * segment) / arcSegments);
            radians = ((angle - 90.0) * Math.PI) / 180.0;
            points.add([
                cx + (Math.cos(radians) * outerRadius),
                cy + (Math.sin(radians) * outerRadius)
            ]);
        }
        for (segment = arcSegments; segment >= 0; segment -= 1) {
            angle = (degrees - halfAngleDegrees)
                + ((2.0 * halfAngleDegrees * segment) / arcSegments);
            radians = ((angle - 90.0) * Math.PI) / 180.0;
            points.add([
                cx + (Math.cos(radians) * innerRadius),
                cy + (Math.sin(radians) * innerRadius)
            ]);
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(points);
        var centerRadians = ((degrees - 90.0) * Math.PI) / 180.0;
        var centerX = Math.cos(centerRadians);
        var centerY = Math.sin(centerRadians);
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        dc.drawLine(
            cx + (centerX * innerRadius),
            cy + (centerY * innerRadius),
            cx + (centerX * outerRadius),
            cy + (centerY * outerRadius)
        );
    }

    // Draws the secondary-city pointer: a triangle whose tip touches the clock face edge and
    // whose wide base sits on the altitude ring's inner edge (points inward).
    private function drawGMTPointer(
        dc as Dc,
        cx as Lang.Numeric,
        cy as Lang.Numeric,
        degrees as Lang.Numeric,
        color as Number
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var cos = Math.cos(radians);
        var sin = Math.sin(radians);
        var tangentX = -sin;
        var tangentY = cos;
        var tipRadius = _clockFaceRadius;
        var headBaseRadius = _altitudeInnerRadius;
        var headHalfWidth = _gmtPointerHalfWidth;
        var tipX = cx + (cos * tipRadius);
        var tipY = cy + (sin * tipRadius);
        var headBaseX = cx + (cos * headBaseRadius);
        var headBaseY = cy + (sin * headBaseRadius);

        dc.setColor(color, _BACKGROUND);
        dc.fillPolygon([
            [tipX, tipY],
            [headBaseX + (tangentX * headHalfWidth), headBaseY + (tangentY * headHalfWidth)],
            [headBaseX - (tangentX * headHalfWidth), headBaseY - (tangentY * headHalfWidth)]
        ]);
    }

    // Draws the green compass pointer at the heading angle: a triangle with its base on the
    // clock face edge and its tip at the altitude ring's inner edge (points outward).
    private function drawCompassPointer(
        dc as Dc,
        cx as Lang.Numeric,
        cy as Lang.Numeric,
        degrees as Float
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var cos = Math.cos(radians);
        var sin = Math.sin(radians);
        var tangentX = -sin;
        var tangentY = cos;
        var tipRadius = _altitudeInnerRadius;
        var baseRadius = _clockFaceRadius;
        var halfWidth = _gmtPointerHalfWidth;
        var tipX = cx + (cos * tipRadius);
        var tipY = cy + (sin * tipRadius);
        var baseX = cx + (cos * baseRadius);
        var baseY = cy + (sin * baseRadius);

        dc.setColor(_COMPASS, _BACKGROUND);
        dc.fillPolygon([
            [tipX, tipY],
            [baseX + (tangentX * halfWidth), baseY + (tangentY * halfWidth)],
            [baseX - (tangentX * halfWidth), baseY - (tangentY * halfWidth)]
        ]);
    }

    // Draws text horizontally centered at x and vertically centered at centerY, on the
    // background color.
    private function drawDialText(
        dc as Dc,
        x as Lang.Numeric,
        centerY as Lang.Numeric,
        font as FontType or VectorFont,
        text as String,
        color as Number,
        fontHeight as Number
    ) as Void {
        dc.setColor(color, _BACKGROUND);
        var y = centerY - (fontHeight / 2.0);
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Same as drawDialText but with a transparent background, for text inside a window frame.
    private function drawWindowText(
        dc as Dc,
        x as Lang.Numeric,
        centerY as Lang.Numeric,
        font as FontType or VectorFont,
        text as String,
        fontHeight as Number
    ) as Void {
        dc.setColor(_INK, Graphics.COLOR_TRANSPARENT);
        var y = centerY - (fontHeight / 2.0);
        dc.drawText(x, y, font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
