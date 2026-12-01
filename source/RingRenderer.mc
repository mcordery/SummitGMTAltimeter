import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Draws all static rings and the analog display in one pass. The second hand is
//! omitted in low-power mode; the system refreshes the rest of the face once/minute.
class RingRenderer {
    private const _BACKGROUND = 0x050505;
    private const _INK = 0xFFFFFF;
    private const _MUTED = 0x858585;
    private const _SECONDS = 0xE33A32;
    private const _HAND_RECESS = 0xE8E8E8;
    private const _HAND_HIGHLIGHT = 0xFAFAFA;
    private const _HAND_INSET_SHADOW = 0xD8D8D8;
    private const _HAND_CAST_SHADOW = 0x202020;
    private const _HAND_INSET_SHADE_OFFSET = 0.004;
    private const _HAND_CAST_SHADOW_OFFSET = 0.003;
    private const _ALTITUDE = 0xD6B65F;
    private const _COMPASS = 0x00FF00;
    private const _GMT_AM = 0xFFFF00;
    private const _GMT_PM = 0xFF0000;
    private const _ALTITUDE_INNER_RADIUS = 0.84;
    private const _HAND_BASE_HALF_WIDTH = 0.04;
    private const _HAND_HUB_HALF_WIDTH_RATIO = 0.008;
    private const _HOUR_HAND_TIP_HALF_WIDTH = 0.032;
    private const _MINUTE_HAND_TIP_HALF_WIDTH = 0.03;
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
    private var _handBaseHalfWidth as Float;
    private var _handHubHalfWidth as Float;
    private var _handCastShadowOffset as Float;
    private var _handInsetShadeOffset as Float;
    private var _handHubRadius as Float;
    private var _handBaseRadius as Float;
    private var _handHeadBaseOffset as Float;
    private var _insetStartRadius as Float;
    private var _insetBaseRadius as Float;
    private var _insetHeadBaseOffset as Float;
    private var _insetTipOffset as Float;
    private var _insetHighlightStartOffset as Float;
    private var _insetHighlightEndOffset as Float;
    private var _insetStartHalfWidth as Float;
    private var _insetBaseHalfWidth as Float;
    private var _insetHeadHalfWidth as Float;
    private var _hourHandTipHalfWidth as Float;
    private var _minuteHandTipHalfWidth as Float;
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
    private var _dialNumeralFont as VectorFont?;
    private var _readoutFont as VectorFont?;
    private var _cityCodeFont as VectorFont?;
    private var _dialNumeralFontHeight as Number;
    private var _readoutFontHeight as Number;
    private var _cityCodeFontHeight as Number;
    private var _altitudeTickCoordinates as Array<Float>;
    private var _altitudeTickPenWidths as Array<Number>;
    private var _dialTickCoordinates as Array<Float>;
    private var _dialTickPenWidths as Array<Number>;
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
        _handBaseHalfWidth = 0.0;
        _handHubHalfWidth = 0.0;
        _handCastShadowOffset = 0.0;
        _handInsetShadeOffset = 0.0;
        _handHubRadius = 0.0;
        _handBaseRadius = 0.0;
        _handHeadBaseOffset = 0.0;
        _insetStartRadius = 0.0;
        _insetBaseRadius = 0.0;
        _insetHeadBaseOffset = 0.0;
        _insetTipOffset = 0.0;
        _insetHighlightStartOffset = 0.0;
        _insetHighlightEndOffset = 0.0;
        _insetStartHalfWidth = 0.0;
        _insetBaseHalfWidth = 0.0;
        _insetHeadHalfWidth = 0.0;
        _hourHandTipHalfWidth = 0.0;
        _minuteHandTipHalfWidth = 0.0;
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
        _readoutFontHeight = 0;
        _cityCodeFontHeight = 0;
        _readoutFont = null;
        _cityCodeFont = null;
        _altitudeTickCoordinates = [];
        _altitudeTickPenWidths = [];
        _dialTickCoordinates = [];
        _dialTickPenWidths = [];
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
        _outerRadius = _radius * 0.985;
        _altitudeInnerRadius = _radius * _ALTITUDE_INNER_RADIUS;
        _clockFaceRadius = _radius * 0.72;
        _altitudeLabelRadius = _radius * 0.90;
        _altitudePointerHalfWidth = _radius * 0.048;
        _gmtPointerHalfWidth = (_altitudeInnerRadius - _clockFaceRadius) / Math.sqrt(3.0);
        _centerHubRadius = _radius * 0.07;
        _hourHandLength = _radius * 0.52;
        _minuteHandLength = _radius * 0.655;
        _secondHandLength = _radius * 0.62;
        _handBaseHalfWidth = _radius * _HAND_BASE_HALF_WIDTH;
        _handHubHalfWidth = _radius * _HAND_HUB_HALF_WIDTH_RATIO;
        _handCastShadowOffset = _radius * _HAND_CAST_SHADOW_OFFSET;
        _handInsetShadeOffset = _radius * _HAND_INSET_SHADE_OFFSET;
        _handHubRadius = _radius * 0.025;
        _handBaseRadius = _radius * 0.12;
        _handHeadBaseOffset = _radius * 0.05;
        _insetStartRadius = _radius * 0.055;
        _insetBaseRadius = _radius * 0.14;
        _insetHeadBaseOffset = _radius * 0.075;
        _insetTipOffset = _radius * 0.025;
        _insetHighlightStartOffset = _radius * 0.01;
        _insetHighlightEndOffset = _radius * 0.015;
        _insetStartHalfWidth = _radius * 0.012;
        _insetBaseHalfWidth = _radius * 0.024;
        _insetHeadHalfWidth = _radius * 0.022;
        _hourHandTipHalfWidth = _radius * _HOUR_HAND_TIP_HALF_WIDTH;
        _minuteHandTipHalfWidth = _radius * _MINUTE_HAND_TIP_HALF_WIDTH;
        _dateWidth = _radius * 0.30;
        _dateHeight = _radius * 0.24;
        _dateX = _cx + (_radius * 0.50) - (_dateWidth / 2.0);
        _dateY = _cy - (_dateHeight / 2.0);
        _dateCenterX = _dateX + (_dateWidth / 2.0);
        _temperatureCenterY = _cy + (_radius * 0.20);
        _altitudeCenterY = _cy + (_radius * 0.37);
        _cityCodeAboveTemperatureY = _temperatureCenterY - (12.0 * _scale);
        _cityCodeBelowTwelveY = _cy - (_radius * 0.32);
        _pressureArrowCenterX = _cx + (_radius * 0.25);
        _pressureArrowCenterY = _temperatureCenterY;
        _pressureArrowHalfLength = _radius * 0.075;
        _pressureArrowHeadLength = _radius * 0.035;
        _batteryWidth = _radius * 0.12;
        _batteryHeight = _radius * 0.10;
        _batteryTerminalWidth = _radius * 0.022;
        _batteryPercentCenterX = _cx - (_clockFaceRadius * 0.50);
        var batteryPercentFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(20)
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
        _twelveBlockWidth = _radius * 0.05;
        _twelveBlockX = _cx - (_twelveBlockWidth / 2.0);
        _twelveBlockY = _cy - (_radius * 0.72);
        _twelveBlockHeight = _radius * 0.09;

        var ringLabelFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedRegular", "RobotoRegular", "Swiss721Regular"],
            :size => scaledFontSize(14)
        });
        if (ringLabelFont == null) {
            throw new Lang.InvalidValueException("No vector font available for radial scale labels");
        }
        _ringLabelFont = ringLabelFont as VectorFont;

        var dialNumeralFont = Graphics.getVectorFont({
            :face => ["RobotoRegular", "Swiss721Regular"],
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
        var tickPenWidths = [];
        var mark;
        for (mark = 1; mark < 60; mark += 1) {
            var radians = ((mark * 6.0 - 90.0) * Math.PI) / 180.0;
            var cos = Math.cos(radians);
            var sin = Math.sin(radians);
            var innerRadius = _radius * 0.70;
            var outerRadius = _radius * 0.675;
            var penWidth = 1;
            if ((mark % 5) == 0) {
                outerRadius = _radius * 0.645;
                penWidth = 4;
            }
            tickCoordinates.add(_cx + (cos * innerRadius));
            tickCoordinates.add(_cy + (sin * innerRadius));
            tickCoordinates.add(_cx + (cos * outerRadius));
            tickCoordinates.add(_cy + (sin * outerRadius));
            tickPenWidths.add(penWidth);
        }
        _dialTickCoordinates = tickCoordinates;
        _dialTickPenWidths = tickPenWidths;

        var numeralCoordinates = [];
        var numeralIndex;
        for (numeralIndex = 0; numeralIndex < 6; numeralIndex += 1) {
            var degrees = numeralIndex * 60.0;
            var radians = ((degrees - 90.0) * Math.PI) / 180.0;
            numeralCoordinates.add(_cx + (Math.cos(radians) * _radius * 0.52));
            numeralCoordinates.add(_cy + (Math.sin(radians) * _radius * 0.52));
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
        drawHourHand(dc, cx, cy, hour, minute, second);
        drawMinuteHand(dc, cx, cy, minute, second);
        if (awake) {
            drawSecondHand(dc, cx, cy, second);
        }
        if (altitude.hasAltitude()) {
            drawPointer(dc, cx, cy, altitude.getPointerFraction() * 360.0,
                _altitudeInnerRadius, _outerRadius, _altitudePointerHalfWidth,
                _ALTITUDE);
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
        dc.drawCircle(cx, cy, _outerRadius);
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
        var labelFont = _ringLabelFont as VectorFont;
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
        var tickPenWidths = _dialTickPenWidths;
        dc.setColor(_INK, _BACKGROUND);
        dc.fillRectangle(
            _twelveBlockX,
            _twelveBlockY,
            _twelveBlockWidth,
            _twelveBlockHeight
        );
        for (mark = 0; mark < 59; mark += 1) {
            var coordinateIndex = mark * 4;
            dc.setPenWidth(scaledPenWidth(tickPenWidths[mark]));
            dc.drawLine(
                tickCoordinates[coordinateIndex],
                tickCoordinates[coordinateIndex + 1],
                tickCoordinates[coordinateIndex + 2],
                tickCoordinates[coordinateIndex + 3]
            );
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
        second as Number
    ) as Void {
        var minuteAngle = ((minute + (second / 60.0)) / 60.0) * 360.0;
        drawSwordHand(dc, cx, cy, _radius, minuteAngle, _minuteHandLength,
            _handBaseHalfWidth, _minuteHandTipHalfWidth);
    }

    private function drawHourHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        hour as Number,
        minute as Number,
        second as Number
    ) as Void {
        var hourAngle = ((((hour % 12) * 3600.0) + (minute * 60.0) + second)
            / 43200.0) * 360.0;
        drawSwordHand(dc, cx, cy, _radius, hourAngle, _hourHandLength,
            _handBaseHalfWidth, _hourHandTipHalfWidth);
    }

    private function drawSecondHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        second as Number
    ) as Void {
        dc.setColor(_SECONDS, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        drawHandLine(dc, cx, cy, (second / 60.0) * 360.0, _secondHandLength);
    }

    private function drawWindows(
        dc as Dc,
        temperature as Float?,
        dayOfMonth as Number,
        altitude as AltitudeModel,
        pressureChangeHpa as Float?,
        settings as SummitSettings
    ) as Void {
        dc.setColor(0x292929, 0x292929);
        dc.fillRectangle(_dateX, _dateY, _dateWidth, _dateHeight);
        dc.setPenWidth(scaledPenWidth(1));
        dc.setColor(_MUTED, _BACKGROUND);
        dc.drawRectangle(_dateX, _dateY, _dateWidth, _dateHeight);

        dc.setColor(0x101010, _BACKGROUND);
        var inset = _scale;
        dc.drawLine(_dateX + inset, _dateY + inset,
            _dateX + _dateWidth - inset, _dateY + inset);
        dc.drawLine(_dateX + inset, _dateY + inset,
            _dateX + inset, _dateY + _dateHeight - inset);
        dc.setColor(0x454545, _BACKGROUND);
        dc.drawLine(_dateX + inset, _dateY + _dateHeight - inset,
            _dateX + _dateWidth - inset, _dateY + _dateHeight - inset);
        dc.drawLine(_dateX + _dateWidth - inset, _dateY + inset,
            _dateX + _dateWidth - inset, _dateY + _dateHeight - inset);

        drawDialText(dc, _cx, _temperatureCenterY,
            _readoutFont as VectorFont, getTemperatureText(temperature, settings), _INK,
            _readoutFontHeight);
        drawWindowText(dc, _dateCenterX, _cy, _readoutFont as VectorFont,
            getDateLabel(dayOfMonth), _readoutFontHeight);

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

    private function drawSwordHand(
        dc as Dc,
        cx as Float,
        cy as Float,
        radius as Float,
        degrees as Float,
        length as Float,
        baseHalfWidth as Float,
        headHalfWidth as Float
    ) as Void {
        drawSwordHandShape(dc, cx, cy, degrees, length, baseHalfWidth,
            headHalfWidth, -_handCastShadowOffset,
            _handCastShadowOffset, _HAND_CAST_SHADOW);
        drawSwordHandShape(dc, cx, cy, degrees, length, baseHalfWidth,
            headHalfWidth, 0.0, 0.0, _INK);
        drawSwordHandInset(dc, cx, cy, degrees, length);
    }

    private function drawSwordHandShape(
        dc as Dc,
        cx as Float,
        cy as Float,
        degrees as Float,
        length as Float,
        baseHalfWidth as Float,
        headHalfWidth as Float,
        offsetX as Float,
        offsetY as Float,
        color as Number
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var alongX = Math.cos(radians);
        var alongY = Math.sin(radians);
        var sideX = -alongY;
        var sideY = alongX;
        var hubRadius = _handHubRadius;
        var baseRadius = _handBaseRadius;
        var headBaseRadius = length - _handHeadBaseOffset;
        var hubX = cx + (alongX * hubRadius) + offsetX;
        var hubY = cy + (alongY * hubRadius) + offsetY;
        var baseX = cx + (alongX * baseRadius) + offsetX;
        var baseY = cy + (alongY * baseRadius) + offsetY;
        var headBaseX = cx + (alongX * headBaseRadius) + offsetX;
        var headBaseY = cy + (alongY * headBaseRadius) + offsetY;
        var tipX = cx + (alongX * length) + offsetX;
        var tipY = cy + (alongY * length) + offsetY;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [hubX + (sideX * _handHubHalfWidth), hubY + (sideY * _handHubHalfWidth)],
            [baseX + (sideX * baseHalfWidth), baseY + (sideY * baseHalfWidth)],
            [headBaseX + (sideX * headHalfWidth), headBaseY + (sideY * headHalfWidth)],
            [tipX, tipY],
            [headBaseX - (sideX * headHalfWidth), headBaseY - (sideY * headHalfWidth)],
            [baseX - (sideX * baseHalfWidth), baseY - (sideY * baseHalfWidth)],
            [hubX - (sideX * _handHubHalfWidth), hubY - (sideY * _handHubHalfWidth)]
        ]);
    }

    private function drawSwordHandInset(
        dc as Dc,
        cx as Float,
        cy as Float,
        degrees as Float,
        length as Float
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var alongX = Math.cos(radians);
        var alongY = Math.sin(radians);
        var sideX = -alongY;
        var sideY = alongX;
        var insetStartRadius = _insetStartRadius;
        var insetBaseRadius = _insetBaseRadius;
        var insetHeadBaseRadius = length - _insetHeadBaseOffset;
        var insetTipRadius = length - _insetTipOffset;
        var insetStartHalfWidth = _insetStartHalfWidth;
        var insetBaseHalfWidth = _insetBaseHalfWidth;
        var insetHeadHalfWidth = _insetHeadHalfWidth;
        var startX = cx + (alongX * insetStartRadius);
        var startY = cy + (alongY * insetStartRadius);
        var baseX = cx + (alongX * insetBaseRadius);
        var baseY = cy + (alongY * insetBaseRadius);
        var headBaseX = cx + (alongX * insetHeadBaseRadius);
        var headBaseY = cy + (alongY * insetHeadBaseRadius);
        var tipX = cx + (alongX * insetTipRadius);
        var tipY = cy + (alongY * insetTipRadius);

        dc.setColor(_HAND_RECESS, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [startX + (sideX * insetStartHalfWidth), startY + (sideY * insetStartHalfWidth)],
            [baseX + (sideX * insetBaseHalfWidth), baseY + (sideY * insetBaseHalfWidth)],
            [headBaseX + (sideX * insetHeadHalfWidth), headBaseY + (sideY * insetHeadHalfWidth)],
            [tipX, tipY],
            [headBaseX - (sideX * insetHeadHalfWidth), headBaseY - (sideY * insetHeadHalfWidth)],
            [baseX - (sideX * insetBaseHalfWidth), baseY - (sideY * insetBaseHalfWidth)],
            [startX - (sideX * insetStartHalfWidth), startY - (sideY * insetStartHalfWidth)]
        ]);

        var highlightOffset = _handInsetShadeOffset;
        var highlightStartRadius = insetStartRadius + _insetHighlightStartOffset;
        var highlightEndRadius = insetHeadBaseRadius - _insetHighlightEndOffset;
        var highlightSide = 1.0;
        if ((sideX - sideY) < 0.0) {
            highlightSide = -1.0;
        }
        var highlightX = sideX * highlightSide * highlightOffset;
        var highlightY = sideY * highlightSide * highlightOffset;
        dc.setPenWidth(scaledPenWidth(1));
        dc.setColor(_HAND_HIGHLIGHT, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(
            cx + (alongX * highlightStartRadius) + highlightX,
            cy + (alongY * highlightStartRadius) + highlightY,
            cx + (alongX * highlightEndRadius) + highlightX,
            cy + (alongY * highlightEndRadius) + highlightY
        );
        dc.setColor(_HAND_INSET_SHADOW, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(
            cx + (alongX * highlightStartRadius) - highlightX,
            cy + (alongY * highlightStartRadius) - highlightY,
            cx + (alongX * highlightEndRadius) - highlightX,
            cy + (alongY * highlightEndRadius) - highlightY
        );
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
        tipRadius as Float,
        baseRadius as Float,
        halfWidth as Float,
        color as Number
    ) as Void {
        var radians = ((degrees - 90.0) * Math.PI) / 180.0;
        var cos = Math.cos(radians);
        var sin = Math.sin(radians);
        var tipX = cx + (cos * tipRadius);
        var tipY = cy + (sin * tipRadius);
        var baseX = cx + (cos * baseRadius);
        var baseY = cy + (sin * baseRadius);
        var tangentX = -sin * halfWidth;
        var tangentY = cos * halfWidth;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([
            [tipX + tangentX, tipY + tangentY],
            [baseX + tangentX, baseY + tangentY],
            [baseX - tangentX, baseY - tangentY],
            [tipX - tangentX, tipY - tangentY]
        ]);
        dc.setColor(_BACKGROUND, _BACKGROUND);
        dc.setPenWidth(scaledPenWidth(2));
        dc.drawLine(tipX, tipY, baseX, baseY);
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
