import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Draws all static rings and the analog display in one pass. The second hand is
//! omitted in low-power mode; the system refreshes the rest of the face once/minute.
class RingRenderer {
    private const _BACKGROUND = 0x000000;
    private const _INK = 0xFFFFFF;
    private const _MUTED = 0x858585;
    private const _SECONDS = 0xE33A32;
    private const _SECOND_HAND_TIP_LENGTH = 0.18;
    private const _ALTITUDE = 0xD6B65F;
    private const _COMPASS = 0x00FF00;
    private const _GMT_AM = 0xFFFF00;
    private const _GMT_PM = 0xFF0000;
    private const _ALTITUDE_INNER_RADIUS = 0.82;
    private const _FACE_SCALE = 0.96;
    private const _ALTITUDE_LABEL_FONT_SIZE = 16;
    private const _HOUR_HAND_HALF_WIDTH = 0.055;
    private const _MINUTE_HAND_HALF_WIDTH = 0.050;
    private const _HAND_SHOULDER_WIDTH_RATIO = 0.68;
    private const _HAND_BORDER_WIDTH = 0.010;
    private const _HAND_TIP_LENGTH = 0.032;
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
    private var _batteryBodyX as Float;
    private var _batteryCenterY as Float;
    private var _batteryPercentCenterY as Float;
    private var _batteryWidth as Float;
    private var _batteryHeight as Float;
    private var _batteryTerminalWidth as Float;
    private var _batteryPercentCenterX as Float;
    private var _batteryPercentFont as VectorFont?;
    private var _batteryPercentFontHeight as Number;
    private var _pressureArrowCenterX as Float;
    private var _pressureArrowCenterY as Float;
    private var _pressureArrowHalfLength as Float;
    private var _pressureArrowHeadLength as Float;
    private var _cityCodeAboveTemperatureY as Float;
    private var _cityCodeBelowTwelveY as Float;
    private var _twelveBlockX as Float;
    private var _twelveBlockY as Float;
    private var _twelveBlockWidth as Float;
    private var _twelveBlockHeight as Float;
    private var _ringLabelFont as VectorFont?;
    private var _altitudeLabelFont as VectorFont?;
    private var _dialNumeralFont as VectorFont?;
    private var _readoutFont as VectorFont?;
    private var _cityCodeFont as VectorFont?;
    private var _dialNumeralFontHeight as Number;
    private var _ringLabelFontHeight as Number;
    private var _readoutFontHeight as Number;
    private var _cityCodeFontHeight as Number;
    private var _altitudeTickCoordinates as Array<Float>;
    private var _altitudeTickPenWidths as Array<Number>;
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
    private var _cachedDate as Number?;
    private var _cachedDateLabel as String;
    private var _hasCachedTemperatureLabel as Boolean;
    private var _cachedTemperature as Float?;
    private var _cachedTemperatureIsCelsius as Boolean;
    private var _cachedTemperatureLabel as String;
    private var _hasCachedBatteryLabel as Boolean;
    private var _cachedBattery as Float;
    private var _cachedBatteryLabel as String;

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
        _batteryBodyX = 0.0;
        _batteryCenterY = 0.0;
        _batteryPercentCenterY = 0.0;
        _batteryWidth = 0.0;
        _batteryHeight = 0.0;
        _batteryTerminalWidth = 0.0;
        _batteryPercentCenterX = 0.0;
        _batteryPercentFont = null;
        _batteryPercentFontHeight = 0;
        _pressureArrowCenterX = 0.0;
        _pressureArrowCenterY = 0.0;
        _pressureArrowHalfLength = 0.0;
        _pressureArrowHeadLength = 0.0;
        _cityCodeAboveTemperatureY = 0.0;
        _cityCodeBelowTwelveY = 0.0;
        _twelveBlockX = 0.0;
        _twelveBlockY = 0.0;
        _twelveBlockWidth = 0.0;
        _twelveBlockHeight = 0.0;
        _dialNumeralFontHeight = 0;
        _ringLabelFontHeight = 0;
        _readoutFontHeight = 0;
        _cityCodeFontHeight = 0;
        _readoutFont = null;
        _altitudeLabelFont = null;
        _cityCodeFont = null;
        _altitudeTickCoordinates = [];
        _altitudeTickPenWidths = [];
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
        _hasCachedBatteryLabel = false;
        _cachedBattery = 0.0;
        _cachedBatteryLabel = "--%";
    }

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
        _cityCodeAboveTemperatureY = _temperatureCenterY - (12.0 * _scale);
        _cityCodeBelowTwelveY = _cy - (_radius * 0.32);
        _pressureArrowCenterX = _cx + (_radius * 0.25);
        _pressureArrowCenterY = _temperatureCenterY;
        _pressureArrowHalfLength = _radius * 0.075;
        _pressureArrowHeadLength = _radius * 0.035;
        _batteryWidth = _radius * 0.10;
        _batteryHeight = _radius * 0.08;
        _batteryTerminalWidth = _radius * 0.018;
        _batteryPercentCenterX = _cx - (_clockFaceRadius * 0.50);
        var batteryPercentFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(18)
        });
        if (batteryPercentFont == null) {
            throw new Lang.InvalidValueException("No vector font available for battery percentage");
        }
        _batteryPercentFont = batteryPercentFont as VectorFont;
        _batteryPercentFontHeight = Graphics.getFontHeight(_batteryPercentFont as VectorFont);
        var batteryPercentGap = _scale * 0.04;
        var batteryGroupHeight = _batteryHeight + batteryPercentGap
            + _batteryPercentFontHeight;
        _batteryBodyX = _batteryPercentCenterX - (_batteryWidth / 2.0);
        _batteryCenterY = _cy - (batteryGroupHeight / 2.0)
            + (_batteryHeight / 2.0);
        _batteryPercentCenterY = _cy - (batteryGroupHeight / 2.0)
            + _batteryHeight + batteryPercentGap
            + (_batteryPercentFontHeight / 2.0);
        var readoutFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(20)
        });
        if (readoutFont == null) {
            throw new Lang.InvalidValueException("No vector font available for dial readouts");
        }
        _readoutFont = readoutFont as VectorFont;
        _readoutFontHeight = Graphics.getFontHeight(_readoutFont as VectorFont);
        var cityCodeFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(20)
        });
        if (cityCodeFont == null) {
            throw new Lang.InvalidValueException("No vector font available for city code");
        }
        _cityCodeFont = cityCodeFont as VectorFont;
        _cityCodeFontHeight = Graphics.getFontHeight(_cityCodeFont as VectorFont);
        _cityCodeAboveTemperatureY = _temperatureCenterY
            - (_readoutFontHeight * 1.35);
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
        var dialNumeralFont = Graphics.getVectorFont({
            :face => ["Swiss721Bold", "RobotoBold", "RobotoRegular"],
            :size => scaledFontSize(22)
        });
        if (dialNumeralFont == null) {
            throw new Lang.InvalidValueException("No vector font available for dial numerals");
        }
        _dialNumeralFont = dialNumeralFont as VectorFont;
        _dialNumeralFontHeight = Graphics.getFontHeight(_dialNumeralFont as VectorFont);

        cacheAltitudeTicks();
        cacheDialTicksAndNumerals();
        if (!_staticLabelsInitialized) {
            _altitudeFeetLowLabels = RingRenderer.buildAltitudeLabels(0, 1000, "ft");
            _altitudeFeetHighLabels = RingRenderer.buildAltitudeLabels(10000, 1000, "ft");
            _altitudeFeetTopLabels = RingRenderer.buildAltitudeLabels(20000, 1000, "ft");
            _altitudeMetricLowLabels = RingRenderer.buildAltitudeLabels(0, 300, "m");
            _altitudeMetricHighLabels = RingRenderer.buildAltitudeLabels(3000, 300, "m");
            _altitudeMetricTopLabels = RingRenderer.buildAltitudeLabels(6000, 300, "m");
            _staticLabelsInitialized = true;
        }
        _layoutInitialized = true;
    }

    private function cacheAltitudeTicks() as Void {
        var coordinates = [];
        var penWidths = [];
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
            coordinates.add(_cx + (cos * _altitudeInnerRadius));
            coordinates.add(_cy + (sin * _altitudeInnerRadius));
            coordinates.add(_cx + (cos * (_altitudeInnerRadius + length)));
            coordinates.add(_cy + (sin * (_altitudeInnerRadius + length)));
            penWidths.add(penWidth);
        }
        _altitudeTickCoordinates = coordinates;
        _altitudeTickPenWidths = penWidths;
    }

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

    private function scaledFontSize(size as Number) as Number {
        var scaled = (size * _scale + 0.5).toNumber();
        if (scaled < 1) {
            return 1;
        }
        return scaled;
    }

    private function scaledPenWidth(width as Number) as Number {
        var scaled = (width * _scale + 0.5).toNumber();
        if (scaled < 1) {
            return 1;
        }
        return scaled;
    }

    static function buildAltitudeLabels(
        rangeStart as Number,
        tickInterval as Number,
        units as String
    ) as Array<String> {
        var labels = [];
        var index;
        for (index = 0; index < 10; index += 1) {
            labels.add(RingRenderer.formatAltitudeTick(
                rangeStart + (index * tickInterval),
                units
            ));
        }
        return labels;
    }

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
        if (cityCode != null) {
            drawCityCode(dc, cityCode as String, compassHeading == null);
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

    private function drawBurnInProtectedFace(
        dc as Dc,
        hour as Number,
        minute as Number
    ) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var offset = -1.0;
        if ((minute % 2) == 0) {
            offset = 1.0;
        }
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_BLACK);
        dc.setPenWidth(scaledPenWidth(2));
        drawHandLine(dc, _cx + offset, _cy + offset,
            ((((hour % 12) * 60.0) + minute) / 720.0) * 360.0,
            _hourHandLength);
        drawHandLine(dc, _cx + offset, _cy + offset,
            (minute / 60.0) * 360.0, _minuteHandLength);
    }

    private function drawCityCode(
        dc as Dc,
        cityCode as String,
        compassIsHidden as Boolean
    ) as Void {
        var centerY = _cityCodeAboveTemperatureY;
        if (compassIsHidden) {
            centerY = _cityCodeBelowTwelveY;
        }
        drawDialText(dc, _cx, centerY, _cityCodeFont as VectorFont,
            cityCode, Graphics.COLOR_LT_GRAY, _cityCodeFontHeight);
    }

    private function drawCaseRings(dc as Dc, cx as Float, cy as Float) as Void {
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.fillCircle(cx, cy, _clockFaceRadius);
        dc.setColor(_MUTED, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        dc.drawCircle(cx, cy, _altitudeInnerRadius);
        dc.drawCircle(cx, cy, _clockFaceRadius);
    }

    private function drawAltitudeScale(
        dc as Dc,
        altitude as AltitudeModel,
        isMetric as Boolean
    ) as Void {
        var tickCoordinates = _altitudeTickCoordinates;
        var tickPenWidths = _altitudeTickPenWidths;
        var mark;
        dc.setColor(_INK, _BACKGROUND);
        for (mark = 0; mark < 100; mark += 1) {
            var coordinateIndex = mark * 4;
            dc.setPenWidth(scaledPenWidth(tickPenWidths[mark]));
            dc.drawLine(
                tickCoordinates[coordinateIndex],
                tickCoordinates[coordinateIndex + 1],
                tickCoordinates[coordinateIndex + 2],
                tickCoordinates[coordinateIndex + 3]
            );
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
        for (mark = 0; mark < 10; mark += 1) {
            drawRadialLabel(dc, _cx, _cy, labelFont, labels[mark],
                _altitudeLabelDegrees[mark] as Float, _altitudeLabelRadius, _INK);
        }
    }

    static function formatAltitudeTick(altitude as Number, units as String) as String {
        var value = altitude;
        var suffix = "";
        if (units.equals("m")) {
            suffix = "m";
        }

        return value.toString() + suffix;
    }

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

    private function drawWindows(
        dc as Dc,
        temperature as Float?,
        dayOfMonth as Number,
        altitude as AltitudeModel,
        pressureChangeHpa as Float?,
        settings as SummitSettings
    ) as Void {
        dc.setColor(0x454545, 0x454545);
        dc.fillRectangle(_dateX, _dateY, _dateWidth, _dateHeight);
        var bevelWidth = scaledPenWidth(1);
        dc.setPenWidth(bevelWidth);
        dc.setColor(0x080808, _BACKGROUND);
        dc.drawLine(_dateX, _dateY, _dateX + _dateWidth, _dateY);
        dc.drawLine(_dateX, _dateY, _dateX, _dateY + _dateHeight);
        dc.setColor(0xA0A0A0, _BACKGROUND);
        dc.drawLine(_dateX, _dateY + _dateHeight,
            _dateX + _dateWidth, _dateY + _dateHeight);
        dc.drawLine(_dateX + _dateWidth, _dateY,
            _dateX + _dateWidth, _dateY + _dateHeight);

        var inset = bevelWidth * 2;
        var innerX = _dateX + inset;
        var innerY = _dateY + inset;
        var innerWidth = _dateWidth - (inset * 2);
        var innerHeight = _dateHeight - (inset * 2);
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

        drawDialText(dc, _cx, _temperatureCenterY,
            _readoutFont as VectorFont, getTemperatureText(temperature, settings), _INK,
            _readoutFontHeight);
        drawWindowText(dc, _dateCenterX, _cy, _ringLabelFont as VectorFont,
            getDateLabel(dayOfMonth), _ringLabelFontHeight);

        drawDialText(dc, _cx, _altitudeCenterY, _readoutFont as VectorFont,
            altitude.getAltitudeLabel(settings.isAltitudeMetric()), _INK,
            _readoutFontHeight);
        if (pressureChangeHpa != null) {
            drawPressureTrendArrow(dc, pressureChangeHpa as Float);
        }
    }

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
                _cachedTemperatureLabel = rounded.toString() + units;
            }
        }
        return _cachedTemperatureLabel;
    }

    private function getDateLabel(dayOfMonth as Number) as String {
        if (_cachedDate != dayOfMonth) {
            _cachedDate = dayOfMonth;
            _cachedDateLabel = dayOfMonth.format("%02d");
        }
        return _cachedDateLabel;
    }

    private function getBatteryText(battery as Float) as String {
        if (!_hasCachedBatteryLabel || (_cachedBattery != battery)) {
            _cachedBattery = battery;
            _hasCachedBatteryLabel = true;
            var percentage = battery;
            if (percentage < 0.0) {
                percentage = 0.0;
            } else if (percentage > 100.0) {
                percentage = 100.0;
            }
            _cachedBatteryLabel = (percentage + 0.5).toNumber().toString() + "%";
        }
        return _cachedBatteryLabel;
    }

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

    private function drawBatteryIndicator(dc as Dc, battery as Float) as Void {
        var fillPercentage = battery;
        if (fillPercentage < 0.0) {
            fillPercentage = 0.0;
        } else if (fillPercentage > 100.0) {
            fillPercentage = 100.0;
        }

        dc.setColor(Graphics.COLOR_LT_GRAY, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        dc.drawRectangle(_batteryBodyX, _batteryCenterY - (_batteryHeight / 2.0),
            _batteryWidth, _batteryHeight);
        dc.fillRectangle(_batteryBodyX + _batteryWidth,
            _batteryCenterY - (_batteryHeight * 0.20),
            _batteryTerminalWidth, _batteryHeight * 0.40);

        var inset = _scale;
        var interiorWidth = _batteryWidth - (2.0 * inset);
        var interiorHeight = _batteryHeight - (2.0 * inset);
        var filledWidth = interiorWidth * (fillPercentage / 100.0);
        if (filledWidth > 0.0) {
            var fillColor = Graphics.COLOR_LT_GRAY;
            if (fillPercentage <= 10.0) {
                fillColor = Graphics.COLOR_RED;
            } else if (fillPercentage <= 20.0) {
                fillColor = Graphics.COLOR_YELLOW;
            }
            dc.setColor(fillColor, _BACKGROUND);
            dc.fillRectangle(_batteryBodyX + inset,
                _batteryCenterY - (interiorHeight / 2.0),
                filledWidth, interiorHeight);
        }

        drawDialText(dc, _batteryPercentCenterX, _batteryPercentCenterY,
            _batteryPercentFont as VectorFont, getBatteryText(battery),
            Graphics.COLOR_LT_GRAY,
            _batteryPercentFontHeight);
    }

    private function drawCenter(dc as Dc, cx as Float, cy as Float) as Void {
        dc.setColor(_BACKGROUND, _INK);
        dc.fillCircle(cx, cy, _centerHubRadius);
        dc.setColor(_INK, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(1));
        dc.drawCircle(cx, cy, _centerHubRadius);
    }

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

    private function drawHandLine(dc as Dc, cx as Lang.Numeric, cy as Lang.Numeric, degrees as Lang.Numeric, length as Lang.Numeric) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        dc.drawLine(cx, cy, cx + (Math.cos(radians) * length),
            cy + (Math.sin(radians) * length));
    }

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
