// Copyright (c) 2026 <Your Name>
// SPDX-License-Identifier: GPL-3.0-only
// Licensed under the GNU General Public License v3.0 with additional terms under Section 7 (see NOTICE).

import Foundation

// @ninebot-theme
// id: evaconsole
// swiftCase: evaconsole
// kotlinCase: EVACONSOLE
// tier: community
// order: 1076
// name: EVA 终端
// shortTag: NERV 座舱
// subtitle: 蜂窝底纹 · 档位环境光 · 六边形徽章
// description: 以 NERV 座舱界面为语言的无框仪表：全屏蜂窝底纹、45° 危险斜纹、琥珀单线描边与切角面板；电量走分段色块，档位收进六边形徽章，中段是速度同步波形与负载分段条，驻车时整条危险带横贯全屏。
// author: @yourname
// appearance: dark
// brands: all
// screens: all
// tags: scifi, mechanical
// entry: drawEvaConsoleTheme
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: true
// usesGear: true

// MARK: - Community Theme: EVA Console 终端 (pure vector, Spec v3.5 reactive source)
// Auto-synced to Android Kotlin via `Tools/sync_themes.py`.
//
// Language: NERV cockpit plates. A full-panel honeycomb field sits under amber single-pixel rules,
// every container is a chamfered polygon instead of a card, all meters are discrete segments, and
// hazard stripes are reserved for state changes (parked / redline).
//
// Adaptation: the hero band is split into three hero-relative zones (battery / speed / output).
// Zones collapse in this order as usable width shrinks — left battery block fades out first when the
// map docks, the ghost watermark drops on compact panels, labels shorten to a single CN token, and
// the deck's fourth cell swaps 極速 for 電量 whenever the battery block is hidden.

// MARK: - palette

private func evaAmber() -> DashColor { return rgba(232.0, 137.0, 42.0) }
private func evaHazard() -> DashColor { return rgba(242.0, 185.0, 48.0) }
private func evaGreen() -> DashColor { return rgba(139.0, 224.0, 60.0) }
private func evaRed() -> DashColor { return rgba(214.0, 50.0, 60.0) }
private func evaPurple() -> DashColor { return rgba(142.0, 99.0, 200.0) }

private func makeEvaPalette() -> DashThemePalette {
    return DashThemePalette(
        isDark: true,
        bgPrimary: rgba(11.0, 5.0, 12.0),
        surfaceFill: rgba(26.0, 13.0, 24.0),
        surfaceStroke: rgba(232.0, 137.0, 42.0, 0.55),
        trackFill: rgba(232.0, 137.0, 42.0, 0.18),
        textPrimary: rgba(244.0, 237.0, 228.0),
        textSecondary: rgba(201.0, 174.0, 134.0),
        textMuted: rgba(138.0, 116.0, 96.0),
        accentPrimary: rgba(232.0, 137.0, 42.0),
        accentSecondary: rgba(139.0, 224.0, 60.0),
        accentWarn: rgba(242.0, 185.0, 48.0),
        accentDanger: rgba(214.0, 50.0, 60.0),
        accentRegen: rgba(142.0, 99.0, 200.0)
    )
}

// MARK: - primitives

/// Regular hexagon (pointy-top) used for the honeycomb field and the gear emblem.
private func evaHexPath(_ cx: Double, _ cy: Double, _ r: Double) -> DashPath {
    let p = DashPath()
    var i = 0
    while i < 6 {
        let a = (60.0 * toDouble(i) - 30.0) * DASH_PI / 180.0
        let px = cx + r * dCos(a)
        let py = cy + r * dSin(a)
        if i == 0 {
            p.moveTo(px, py)
        } else {
            p.lineTo(px, py)
        }
        i += 1
    }
    p.close()
    return p
}

/// Rect with the two outer corners sliced off, matching the reference plate silhouette.
private func evaPlatePath(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ cut: Double) -> DashPath {
    let p = DashPath()
    p.moveTo(x + cut, y)
    p.lineTo(x + w - cut, y)
    p.lineTo(x + w, y + cut)
    p.lineTo(x + w, y + h - cut * 0.6)
    p.lineTo(x + w - cut * 0.6, y + h)
    p.lineTo(x + cut, y + h)
    p.lineTo(x, y + h - cut)
    p.lineTo(x, y + cut)
    p.close()
    return p
}

/// Discrete block meter. `frac` drives how many blocks are lit; no continuous bars anywhere.
private func evaSegments(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    count: Int,
    frac: Double,
    onCol: DashColor,
    offCol: DashColor,
    alpha: Double
) {
    let gap = mPx(m, 2.0)
    let cw = (w - gap * toDouble(count - 1)) / toDouble(count)
    let lit = roundInt(dClamp(frac, 0.0, 1.0) * toDouble(count))
    var i = 0
    while i < count {
        let sx = x + (cw + gap) * toDouble(i)
        let col = i < lit ? onCol : offCol
        canvas.fillRect(rect: DashRect(x: sx, y: y, width: cw, height: h), color: withAlpha(col, alpha))
        i += 1
    }
}

/// 45° hazard band. Stripes are drawn as butt-capped diagonals so a full-width band costs one line each.
private func evaHazardBand(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    alpha: Double
) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: withAlpha(rgba(9.0, 4.0, 7.0), 0.94 * alpha))
    let pitch = dMax(7.0, h * 0.46)
    let stripe = dMax(2.5, h * 0.20)
    var sx = x - h
    while sx < x + w + h {
        canvas.drawLine(
            x1: sx, y1: y + h,
            x2: sx + h, y2: y,
            color: withAlpha(evaHazard(), 0.88 * alpha),
            width: stripe,
            cap: DashLineCap.butt
        )
        sx = sx + pitch
    }
}

// MARK: - backdrop

/// Parked detection shared by the badge and the backdrop.
private func evaParkLocked(_ ctx: DashThemeContext) -> Bool {
    let s = ctx.s
    return s.vehicleMainPowerOn == false && s.speedKmh < 0.5 && (s.bleConnected || ctx.signals.hasVehicleGear)
}

/// Backdrop reads the same gear hue, so badge and ambient light can never drift apart.
private func evaBackdropTint(_ label: String) -> DashColor {
    if strLen(label) == 0 {
        return evaAmber()
    }
    return evaGearHue(label)
}

private func evaBackdropLabel(_ ctx: DashThemeContext) -> String {
    if evaParkLocked(ctx) {
        return "P"
    }
    if strLen(ctx.fx.activeGearLabel) > 0 {
        return ctx.fx.activeGearLabel
    }
    return ctx.effectiveGear.label
}

private func drawEvaBackdrop(canvas: DashCanvas, ctx: DashThemeContext) {
    let sp = ctx.screen
    let m = ctx.metrics

    // Gear drives the plate hue. No gear signal at all leaves the original warm plate untouched,
    // so bikes without gear reporting look exactly as before.
    let label = evaBackdropLabel(ctx)
    let tint = evaBackdropTint(label)
    let tintMix = label == "P" ? 1.0 : dClamp(ctx.fx.gearMix, 0.0, 1.0)
    let pulse = dClamp(ctx.fx.gearShiftPulse, 0.0, 1.0)

    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: sp.height,
        colors: [
            mixColor(rgba(9.0, 4.0, 10.0), tint, 0.02 * tintMix),
            mixColor(rgba(19.0, 9.0, 18.0), tint, 0.20 * tintMix),
            mixColor(rgba(28.0, 12.0, 22.0), tint, 0.15 * tintMix),
            mixColor(rgba(9.0, 4.0, 9.0), tint, 0.02 * tintMix)
        ],
        locations: [0.0, 0.42, 0.74, 1.0]
    )

    // Core glow follows the gear tint instead of a fixed ember.
    canvas.drawRadialGlow(
        cx: sp.width * 0.42, cy: sp.height * 0.33, radius: sp.width * 0.36,
        innerColor: withAlpha(mixColor(rgba(120.0, 52.0, 30.0), tint, tintMix), 0.10),
        outerColor: rgba(0.0, 0.0, 0.0, 0.0)
    )

    // One-shot bloom on each gear change, so the hue swap reads as a shift rather than a glitch.
    if pulse > 0.01 {
        canvas.drawRadialGlow(
            cx: sp.width * 0.42, cy: sp.height * 0.33, radius: sp.width * 0.66,
            innerColor: withAlpha(tint, 0.26 * pulse),
            outerColor: rgba(0.0, 0.0, 0.0, 0.0)
        )
    }

    // Honeycomb field: identity stays amber on purpose - only the plate and glow follow the gear.
    let r = mPx(m, 42.0)
    let dx = r * 1.7320508
    let dy = r * 1.5
    let lineW = mLine(m, 1.0)
    var row = 0
    var cy = -r * 0.6
    while cy < sp.height + r {
        var cx = -r
        if row % 2 == 1 {
            cx = cx + dx * 0.5
        }
        while cx < sp.width + dx {
            canvas.strokePath(
                path: evaHexPath(cx, cy, r),
                color: rgba(232.0, 137.0, 42.0, 0.075),
                lineWidth: lineW,
                cap: DashLineCap.butt,
                join: DashLineJoin.miter,
                dash: nil
            )
            cx = cx + dx
        }
        row = row + 1
        cy = cy + dy
    }

    // Vignette to sink the panel edges, as on the reference plate.
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: sp.height * 0.72, width: sp.width, height: sp.height * 0.28),
        x1: 0.0, y1: sp.height * 0.72, x2: 0.0, y2: sp.height,
        colors: [rgba(6.0, 2.0, 6.0, 0.0), rgba(6.0, 2.0, 6.0, 0.85)],
        locations: [0.0, 1.0]
    )
}

// MARK: - hero zones

private func drawEvaBattery(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    pal: DashThemePalette,
    x: Double,
    y: Double,
    w: Double,
    alpha: Double
) {
    if alpha <= 0.02 {
        return
    }
    let m = ctx.metrics
    let b = ctx.battery
    let amber = evaAmber()
    let pct = b.percent == nil ? 0 : b.percent!
    let pctFrac = dClamp(toDouble(pct) / 100.0, 0.0, 1.0)

    canvas.drawText(
        text: m.isCompactScreen ? "內部電源" : "內部電源 BATTERY",
        x: x, y: y,
        size: mSp(m, 10.5),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textMuted, 0.92 * alpha),
        align: DashTextAlign.left
    )

    let numText = b.hasData ? "\(pct)" : "--"
    let numSz = mSp(m, 44.0)
    canvas.drawText(
        text: numText,
        x: x, y: y + mHy(m, 44.0),
        size: numSz,
        weight: DashFontWeight.heavy,
        color: withAlpha(amber, alpha),
        align: DashTextAlign.left,
        monoDigits: true,
        glowColor: withAlpha(amber, 0.22 * alpha)
    )
    canvas.drawText(
        text: "%",
        x: x + toDouble(strLen(numText)) * numSz * 0.62 + mPx(m, 2.0),
        y: y + mHy(m, 50.0),
        size: mSp(m, 16.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(amber, 0.85 * alpha),
        align: DashTextAlign.left
    )

    let barCol = pct <= 20 ? evaRed() : evaGreen()
    evaSegments(
        canvas: canvas, m: m,
        x: x, y: y + mHy(m, 70.0),
        w: w, h: mHy(m, 9.0),
        count: 12, frac: pctFrac,
        onCol: barCol, offCol: rgba(232.0, 137.0, 42.0, 0.16),
        alpha: alpha
    )

    let rangeText = evaRangeText(ctx: ctx)
    canvas.drawText(
        text: rangeText,
        x: x, y: y + mHy(m, 92.0),
        size: mSp(m, 11.5),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textSecondary, 0.95 * alpha),
        align: DashTextAlign.left,
        monoDigits: true
    )

    if !m.isCompactScreen {
        let volt = b.voltageVolts == nil ? "" : "\(fmt1(b.voltageVolts!)) V"
        if strLen(volt) > 0 {
            canvas.drawText(
                text: volt,
                x: x, y: y + mHy(m, 110.0),
                size: mSp(m, 10.0),
                weight: DashFontWeight.bold,
                color: withAlpha(pal.textMuted, 0.85 * alpha),
                align: DashTextAlign.left,
                monoDigits: true
            )
        }
    }
}

private func evaRangeText(ctx: DashThemeContext) -> String {
    let r = ctx.s.vehicleRangeKm
    if r == nil {
        return "續航 -- km"
    }
    return "續航 \(fmt1(r!)) km"
}

private func drawEvaSpeed(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    pal: DashThemePalette,
    cx: Double,
    cy: Double,
    size: Double,
    ghost: Bool,
    alpha: Double
) {
    let s = ctx.s
    let speedText = "\(iMax(0, roundInt(s.speedKmh)))"

    if ghost {
        canvas.drawText(
            text: speedText,
            x: cx - mPx(ctx.metrics, 7.0), y: cy - mPx(ctx.metrics, 7.0),
            size: size * 1.02,
            weight: DashFontWeight.heavy,
            color: rgba(244.0, 237.0, 228.0, 0.045 * alpha),
            align: DashTextAlign.center,
            monoDigits: true,
            kern: -2.0
        )
    }

    canvas.drawText(
        text: speedText,
        x: cx, y: cy,
        size: size,
        weight: DashFontWeight.heavy,
        color: rgba(244.0, 237.0, 228.0, alpha),
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: rgba(232.0, 137.0, 42.0, 0.16 * alpha),
        kern: -2.0
    )

    canvas.drawText(
        text: ctx.metrics.isCompactScreen ? "KM/H" : "KM/H  時速",
        x: cx, y: cy + size * 0.44,
        size: mSp(ctx.metrics, 11.0),
        weight: DashFontWeight.bold,
        color: withAlpha(evaAmber(), 0.88 * alpha),
        align: DashTextAlign.center,
        kern: 1.2
    )
}

private func drawEvaOutput(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    pal: DashThemePalette,
    rightX: Double,
    topY: Double,
    alpha: Double
) {
    if alpha <= 0.02 {
        return
    }
    let m = ctx.metrics
    let pm = dClamp(ctx.fx.powerMix, 0.0, 1.0)

    canvas.drawText(
        text: "輸出 POWER",
        x: rightX, y: topY,
        size: mSp(m, 10.5),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textMuted, 0.92 * alpha),
        align: DashTextAlign.right
    )

    if pm > 0.02 {
        let watts = ctx.s.vehiclePowerWatts == nil ? ctx.fx.lastValidPowerWatts : ctx.s.vehiclePowerWatts!
        let kwText = fmt1(dAbs(watts) / 1000.0)
        let isRegen = watts < -40.0
        let col = isRegen ? evaPurple() : mixColor(evaAmber(), evaRed(), dClamp((ctx.fx.loadOutFrac - 0.78) / 0.22, 0.0, 1.0))
        canvas.drawText(
            text: kwText,
            x: rightX, y: topY + mHy(m, 40.0),
            size: mSp(m, 40.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(col, alpha * pm),
            align: DashTextAlign.right,
            monoDigits: true,
            glowColor: withAlpha(col, 0.26 * alpha * pm)
        )
        canvas.drawText(
            text: isRegen ? "kW · 回收" : "kW",
            x: rightX, y: topY + mHy(m, 58.0),
            size: mSp(m, 11.0),
            weight: DashFontWeight.bold,
            color: withAlpha(pal.textSecondary, alpha * pm),
            align: DashTextAlign.right
        )
    }

    if pm < 0.98 {
        let g = ctx.s.longitudinalG
        canvas.drawText(
            text: fmtSigned2(g),
            x: rightX, y: topY + mHy(m, 40.0),
            size: mSp(m, 34.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(pal.textPrimary, alpha * (1.0 - pm)),
            align: DashTextAlign.right,
            monoDigits: true
        )
        canvas.drawText(
            text: "G · 縱向",
            x: rightX, y: topY + mHy(m, 58.0),
            size: mSp(m, 11.0),
            weight: DashFontWeight.bold,
            color: withAlpha(pal.textSecondary, alpha * (1.0 - pm)),
            align: DashTextAlign.right
        )
    }

    let peak = ctx.s.peakPowerWatts
    if peak > 10.0 {
        canvas.drawText(
            text: "峰值 \(fmt1(peak / 1000.0)) kW",
            x: rightX, y: topY + mHy(m, 76.0),
            size: mSp(m, 10.0),
            weight: DashFontWeight.bold,
            color: withAlpha(pal.textMuted, 0.85 * alpha),
            align: DashTextAlign.right,
            monoDigits: true
        )
    }
}

/// Single source of truth for gear hue. Badge, backdrop and bloom all read this table.
/// A 助力 ASSIST - mint, the softest end of the ladder
/// E 经济 ECO    - the reference plate green
/// C 滑行 COAST  - cool blue, no drive torque
/// F 激烈 SPORT  - the reference plate red
/// X1 个性化 1 / X2 个性化 2 - custom slots, deliberately off the strength ladder
private func evaGearHue(_ label: String) -> DashColor {
    if label == "A" {
        return rgba(112.0, 226.0, 196.0)
    }
    if label == "E" {
        return evaGreen()
    }
    if label == "C" {
        return rgba(70.0, 179.0, 230.0)
    }
    if label == "F" {
        return rgba(226.0, 62.0, 58.0)
    }
    if label == "X1" {
        return rgba(142.0, 99.0, 200.0)
    }
    if label == "X2" {
        return rgba(224.0, 96.0, 192.0)
    }
    if label == "P" {
        return evaAmber()
    }
    return evaAmber()
}

private func evaGearColor(_ label: String) -> DashColor {
    return evaGearHue(label)
}

private func drawEvaGearHex(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    cx: Double,
    cy: Double,
    r: Double,
    alpha: Double
) {
    let m = ctx.metrics
    let isLockedPark = evaParkLocked(ctx)
    let rawLabel = strLen(ctx.fx.activeGearLabel) > 0 ? ctx.fx.activeGearLabel : ctx.effectiveGear.label
    // Park wins over any stale reading, and a lowercase reading is normalised so the badge
    // always prints a clean "P".
    let gearLabel = isLockedPark ? "P" : (rawLabel == "p" ? "P" : rawLabel)
    let isParkLabel = gearLabel == "P"
    let mix = (isLockedPark || isParkLabel) ? 1.0 : dClamp(ctx.fx.gearMix, 0.0, 1.0)
    // Park keeps the badge readable: the hero dims to 8% around it, but P must stay legible.
    let a = isParkLabel ? 0.88 : alpha * mix
    if a <= 0.02 || strLen(gearLabel) == 0 {
        return
    }

    let pulse = dClamp(ctx.fx.gearShiftPulse, 0.0, 1.0)
    let col = evaGearColor(gearLabel)

    canvas.fillPath(path: evaHexPath(cx, cy, r), color: rgba(9.0, 4.0, 8.0, 0.72 * a))
    canvas.strokePath(
        path: evaHexPath(cx, cy, r + pulse * r * 0.18),
        color: withAlpha(col, (0.92 - 0.5 * pulse) * a),
        lineWidth: mLine(m, 1.6),
        cap: DashLineCap.butt,
        join: DashLineJoin.miter,
        dash: nil
    )
    canvas.strokePath(
        path: evaHexPath(cx, cy, r * 0.80),
        color: withAlpha(col, 0.30 * a),
        lineWidth: mLine(m, 1.0),
        cap: DashLineCap.butt,
        join: DashLineJoin.miter,
        dash: nil
    )

    let multi = strLen(gearLabel) >= 2
    canvas.drawText(
        text: gearLabel,
        x: cx, y: cy,
        size: mSp(m, multi ? 16.0 : 22.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(col, a),
        align: DashTextAlign.center,
        monoDigits: true,
        glowColor: withAlpha(col, 0.30 * a)
    )
}

// MARK: - mid band

private func drawEvaWave(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    pal: DashThemePalette,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    alpha: Double
) {
    if alpha <= 0.02 {
        return
    }
    let m = ctx.metrics
    let s = ctx.s

    canvas.drawText(
        text: "SYNC 速度同步",
        x: x, y: y + mHy(m, 6.0),
        size: mSp(m, 10.0),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textMuted, 0.9 * alpha),
        align: DashTextAlign.left
    )

    let top = y + mHy(m, 18.0)
    let bot = y + h
    let chartH = dMax(12.0, bot - top)

    var grid = 0
    while grid <= 2 {
        let gy = top + chartH * toDouble(grid) / 2.0
        canvas.drawLine(
            x1: x, y1: gy, x2: x + w, y2: gy,
            color: withAlpha(evaAmber(), 0.10 * alpha),
            width: mLine(m, 1.0),
            cap: DashLineCap.butt
        )
        grid += 1
    }

    let hist = s.speedHistory
    let count = hist.count
    if count >= 2 {
        let maxS = dMax(40.0, s.maxScaleKmh)
        let trace = DashPath()
        var i = 0
        while i < count {
            let u = toDouble(i) / toDouble(count - 1)
            let px = x + w * u
            let vFrac = dClamp(hist[i] / maxS, 0.0, 1.0)
            let py = bot - chartH * vFrac
            if i == 0 {
                trace.moveTo(px, py)
            } else {
                trace.lineTo(px, py)
            }
            i += 1
        }
        canvas.strokePath(
            path: trace,
            color: withAlpha(evaGreen(), 0.92 * alpha),
            lineWidth: mLine(m, 2.0),
            cap: DashLineCap.round,
            join: DashLineJoin.round,
            dash: nil
        )
    }
}

private func drawEvaLoad(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    pal: DashThemePalette,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    alpha: Double
) {
    if alpha <= 0.02 {
        return
    }
    let m = ctx.metrics
    let outFrac = dClamp(ctx.fx.loadOutFrac, 0.0, 1.0)
    let regenFrac = dClamp(ctx.fx.loadRegenFrac, 0.0, 1.0)
    let isRegen = regenFrac > 0.02 && regenFrac >= outFrac
    let frac = isRegen ? regenFrac : outFrac
    let col = isRegen ? evaPurple() : mixColor(evaGreen(), evaAmber(), dClamp((frac - 0.45) / 0.35, 0.0, 1.0))

    canvas.drawText(
        text: isRegen ? "回收 REGEN" : "負載 LOAD",
        x: x + w, y: y + mHy(m, 6.0),
        size: mSp(m, 10.0),
        weight: DashFontWeight.bold,
        color: withAlpha(isRegen ? evaPurple() : pal.textMuted, 0.92 * alpha),
        align: DashTextAlign.right
    )

    let barY = y + mHy(m, 24.0)
    let barH = mHy(m, 12.0)
    evaSegments(
        canvas: canvas, m: m,
        x: x, y: barY, w: w, h: barH,
        count: 16, frac: frac,
        onCol: col, offCol: rgba(232.0, 137.0, 42.0, 0.14),
        alpha: alpha
    )

    canvas.drawText(
        text: "\(roundInt(frac * 100.0))%",
        x: x + w, y: barY + barH + mHy(m, 12.0),
        size: mSp(m, 13.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(col, 0.95 * alpha),
        align: DashTextAlign.right,
        monoDigits: true
    )

    // Hazard ticks mark the redline zone of the load meter.
    canvas.fillRect(
        rect: DashRect(x: x + w - mPx(m, 3.0), y: barY, width: mPx(m, 3.0), height: barH),
        color: withAlpha(evaRed(), 0.55 * alpha)
    )
}

// MARK: - entry

public func drawEvaConsoleTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "evaconsole",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let pal = makeEvaPalette()
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let hero = stage.upperHeroSlot.rect
    let navMix = dClamp(stage.navMixEase, 0.0, 1.0)
    let leftAlpha = 1.0 - navMix
    let parkMix = dClamp(1.0 - s.speedKmh / 3.0, 0.0, 1.0)

    // 1. Full-panel honeycomb + warm core, painted before keep-out clipping (Spec v3.5 dynamic rule).
    drawEvaBackdrop(canvas: canvas, ctx: ctx)

    // 2. Parked hazard wings span the whole panel edge-to-edge; the plate covers the seam later.
    let plateW = mWx(m, 252.0)
    let plateH = mHy(m, 60.0)
    let plateX = hero.midX - plateW * 0.5
    let plateY = hero.midY - plateH * 0.5
    if parkMix > 0.02 {
        evaHazardBand(canvas: canvas, m: m, x: 0.0, y: plateY, w: plateX, h: plateH, alpha: parkMix * 0.62)
        evaHazardBand(canvas: canvas, m: m, x: plateX + plateW, y: plateY, w: sp.width - plateX - plateW, h: plateH, alpha: parkMix * 0.62)
    }

    // 3. Readable HUD is clipped strictly outside the vehicle keep-outs.
    canvas.save()
    canvas.clipOutKeepouts()

    // 3a. Hero corner brackets — the plate framing from the reference.
    let arm = mWx(m, 14.0)
    let inset = mWx(m, 3.0)
    let bracketCol = withAlpha(evaAmber(), 0.30)
    let bracketW = mLine(m, 1.4)
    canvas.drawLine(x1: hero.minX + inset, y1: hero.minY + inset + arm, x2: hero.minX + inset, y2: hero.minY + inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.minX + inset, y1: hero.minY + inset, x2: hero.minX + inset + arm, y2: hero.minY + inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.maxX - inset - arm, y1: hero.minY + inset, x2: hero.maxX - inset, y2: hero.minY + inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.maxX - inset, y1: hero.minY + inset, x2: hero.maxX - inset, y2: hero.minY + inset + arm, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.minX + inset, y1: hero.maxY - inset - arm, x2: hero.minX + inset, y2: hero.maxY - inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.minX + inset, y1: hero.maxY - inset, x2: hero.minX + inset + arm, y2: hero.maxY - inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.maxX - inset - arm, y1: hero.maxY - inset, x2: hero.maxX - inset, y2: hero.maxY - inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)
    canvas.drawLine(x1: hero.maxX - inset, y1: hero.maxY - inset - arm, x2: hero.maxX - inset, y2: hero.maxY - inset, color: bracketCol, width: bracketW, cap: DashLineCap.butt)

    // 3b. Battery zone (collapses first when the map docks).
    let heroPadX = mWx(m, 8.0)
    let batteryW = mWx(m, 118.0)
    drawEvaBattery(
        canvas: canvas, ctx: ctx, pal: pal,
        x: hero.minX + heroPadX,
        y: hero.minY + mHy(m, 26.0),
        w: batteryW,
        alpha: leftAlpha * (1.0 - 0.92 * parkMix)
    )

    // 3c. Speed: zone width shrinks with the battery zone so digits never crowd the map.
    let outW = mWx(m, 132.0)
    let zoneL = hero.minX + heroPadX + batteryW * leftAlpha + mWx(m, 6.0)
    let zoneR = hero.maxX - heroPadX - outW
    let speedCx = (zoneL + zoneR) * 0.5
    let speedText = "\(iMax(0, roundInt(s.speedKmh)))"
    let fitPt = (zoneR - zoneL) / (toDouble(iMax(2, strLen(speedText))) * 0.68)
    let heightPt = dClamp(hero.height * 0.56, 92.0, 190.0) * (strLen(speedText) >= 3 ? 1.0 : 1.10)
    let speedSz = dMin(dMin(mSp(m, heightPt), fitPt), hero.height * 0.58)
    let speedCy = hero.midY - mHy(m, 4.0)
    drawEvaSpeed(
        canvas: canvas, ctx: ctx, pal: pal,
        cx: speedCx, cy: speedCy, size: speedSz,
        ghost: !m.isCompactScreen,
        alpha: 1.0 - parkMix
    )

    // 3d. Status tag above the digits: READY / PARK.
    let tagW = mWx(m, 78.0)
    let tagH = mHy(m, 21.0)
    let tagY = hero.minY + mHy(m, 12.0)
    let tagCol = parkMix > 0.5 ? evaAmber() : evaGreen()
    let tagText = parkMix > 0.5 ? "PARK" : "READY"
    canvas.fillPath(
        path: evaPlatePath(speedCx - tagW * 0.5, tagY, tagW, tagH, mHy(m, 7.0)),
        color: withAlpha(tagCol, 0.16)
    )
    canvas.strokePath(
        path: evaPlatePath(speedCx - tagW * 0.5, tagY, tagW, tagH, mHy(m, 7.0)),
        color: withAlpha(tagCol, 0.85),
        lineWidth: mLine(m, 1.2),
        cap: DashLineCap.butt,
        join: DashLineJoin.miter,
        dash: nil
    )
    canvas.drawText(
        text: tagText,
        x: speedCx, y: tagY + tagH * 0.5,
        size: mSp(m, 11.0),
        weight: DashFontWeight.heavy,
        color: withAlpha(tagCol, 0.95),
        align: DashTextAlign.center,
        kern: 2.0
    )

    // 3e. Gear hex emblem + output zone on the right.
    let outRight = hero.maxX - heroPadX
    drawEvaGearHex(
        canvas: canvas, ctx: ctx,
        cx: outRight - mWx(m, 22.0),
        cy: hero.minY + mHy(m, 34.0),
        r: mWx(m, 21.0),
        alpha: 1.0 - 0.92 * parkMix
    )
    drawEvaOutput(
        canvas: canvas, ctx: ctx, pal: pal,
        rightX: outRight,
        topY: hero.minY + mHy(m, 64.0),
        alpha: 1.0 - 0.92 * parkMix
    )

    // 3f. Telemetry source chip, kept in the hero's lower-left gutter.
    let src = sourceIndicator(s: s, darkStyle: true)
    let srcX = hero.minX + heroPadX
    let srcY = hero.maxY - mHy(m, 12.0)
    canvas.fillCircle(cx: srcX + mPx(m, 3.0), cy: srcY, radius: mPx(m, 3.0), color: withAlpha(src.color, 0.86))
    canvas.drawText(
        text: src.label,
        x: srcX + mPx(m, 11.0), y: srcY,
        size: mSp(m, 10.0),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textMuted, 0.88),
        align: DashTextAlign.left,
        monoDigits: true
    )

    // 3g. Map viewport (docks left, mirrors right on top-left keepout vehicles).
    drawNavViewportWidget(
        canvas: canvas,
        slot: stage.navSlot,
        slideOffsetX: stage.navSlideOffsetX,
        ctx: ctx,
        pal: pal,
        frameStyle: NavFrameStyle.seamlessVignette
    )

    // 3h. Parked plate on top of the hazard wings.
    if parkMix > 0.02 {
        canvas.fillPath(
            path: evaPlatePath(plateX, plateY, plateW, plateH, mHy(m, 12.0)),
            color: rgba(10.0, 4.0, 9.0, 0.94 * parkMix)
        )
        canvas.strokePath(
            path: evaPlatePath(plateX, plateY, plateW, plateH, mHy(m, 12.0)),
            color: withAlpha(evaHazard(), 0.92 * parkMix),
            lineWidth: mLine(m, 1.8),
            cap: DashLineCap.butt,
            join: DashLineJoin.miter,
            dash: nil
        )
        canvas.drawText(
            text: "駐車中",
            x: hero.midX, y: plateY + plateH * 0.40,
            size: mSp(m, 24.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(rgba(244.0, 237.0, 228.0), parkMix),
            align: DashTextAlign.center,
            kern: 4.0
        )
        canvas.drawText(
            text: "PARKED · 動力停止",
            x: hero.midX, y: plateY + plateH * 0.74,
            size: mSp(m, 9.5),
            weight: DashFontWeight.bold,
            color: withAlpha(evaHazard(), 0.85 * parkMix),
            align: DashTextAlign.center,
            kern: 1.4
        )
    }

    // 3i. Mid band: hazard divider, speed sync wave, discrete load meter.
    let mid = stage.midLoadSlot.rect
    evaHazardBand(canvas: canvas, m: m, x: 0.0, y: mid.minY, w: sp.width, h: mHy(m, 7.0), alpha: 1.0)

    let midTop = mid.minY + mHy(m, 15.0)
    let midH = dMax(30.0, mid.maxY - midTop - mHy(m, 2.0))
    let waveW = (mid.width - mWx(m, 18.0)) * 0.58
    drawEvaWave(
        canvas: canvas, ctx: ctx, pal: pal,
        x: mid.minX, y: midTop, w: waveW, h: midH,
        alpha: 1.0
    )
    drawEvaLoad(
        canvas: canvas, ctx: ctx, pal: pal,
        x: mid.minX + waveW + mWx(m, 26.0),
        y: midTop,
        w: mid.width - waveW - mWx(m, 26.0),
        h: midH,
        alpha: 1.0
    )

    // 3j. Lower deck: optional TPMS row, hairline, then four bordered cells.
    let lowX0 = stage.lowerLeftSlot.rect.minX
    let lowX1 = stage.lowerRightSlot.rect.maxX
    let span = dMax(140.0, lowX1 - lowX0)
    var rowTop = stage.lowerLeftSlot.rect.minY + mHy(m, 1.0)

    if hasPriorityTirePressure(ctx) {
        let tpW = dMin(span, mWx(m, 300.0))
        drawTirePressureWidget(
            canvas: canvas,
            rect: DashRect(x: lowX0 + (span - tpW) * 0.5, y: rowTop, width: tpW, height: mHy(m, 20.0)),
            ctx: ctx, pal: pal, showFrame: false
        )
        rowTop = rowTop + mHy(m, 22.0)
    }

    canvas.drawLine(
        x1: lowX0, y1: rowTop, x2: lowX1, y2: rowTop,
        color: withAlpha(evaAmber(), 0.42),
        width: mLine(m, 1.2),
        cap: DashLineCap.butt
    )

    let cellN = 4
    let cellW = span / toDouble(cellN)
    let cellTop = rowTop + mHy(m, 8.0)

    var seps = 1
    while seps < cellN {
        let sx = lowX0 + cellW * toDouble(seps)
        canvas.drawLine(
            x1: sx, y1: rowTop + mHy(m, 4.0), x2: sx, y2: stage.lowerRightSlot.rect.maxY,
            color: withAlpha(evaAmber(), 0.18),
            width: mLine(m, 1.0),
            cap: DashLineCap.butt
        )
        seps += 1
    }

    let trip = formatSingleMetric(kind: MetricKind.tripDistance, ctx: ctx, pal: pal)
    var rangeM = formatSingleMetric(kind: MetricKind.avgSpeed, ctx: ctx, pal: pal)
    if s.vehicleRangeKm != nil {
        rangeM = formatSingleMetric(kind: MetricKind.vehicleRange, ctx: ctx, pal: pal)
    }
    var fourth = formatSingleMetric(kind: MetricKind.maxSpeed, ctx: ctx, pal: pal)
    if navMix > 0.5 && ctx.battery.percent != nil {
        fourth = formatSingleMetric(kind: MetricKind.vehicleBattery, ctx: ctx, pal: pal)
    }
    let clock = formatSingleMetric(kind: MetricKind.clock, ctx: ctx, pal: pal)

    drawEvaCell(canvas: canvas, m: m, pal: pal, cx: lowX0 + cellW * 0.5, topY: cellTop, label: "里程 DIST", value: trip.value, unit: trip.unit, color: trip.color)
    drawEvaCell(canvas: canvas, m: m, pal: pal, cx: lowX0 + cellW * 1.5, topY: cellTop, label: rangeM.label, value: rangeM.value, unit: rangeM.unit, color: rangeM.color)
    drawEvaCell(canvas: canvas, m: m, pal: pal, cx: lowX0 + cellW * 2.5, topY: cellTop, label: fourth.label, value: fourth.value, unit: fourth.unit, color: fourth.color)
    drawEvaCell(canvas: canvas, m: m, pal: pal, cx: lowX0 + cellW * 3.5, topY: cellTop, label: clock.label, value: clock.value, unit: clock.unit, color: clock.color)

    canvas.restore()

    // 4. Bottom hazard hairline rides the panel edge, outside the keep-out clip for a full-bleed look.
    canvas.fillRect(
        rect: DashRect(x: 0.0, y: sp.height - mHy(m, 3.0), width: sp.width, height: mHy(m, 3.0)),
        color: withAlpha(evaAmber(), 0.30)
    )
}

private func drawEvaCell(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    pal: DashThemePalette,
    cx: Double,
    topY: Double,
    label: String,
    value: String,
    unit: String,
    color: DashColor
) {
    canvas.drawText(
        text: label,
        x: cx, y: topY,
        size: mSp(m, 10.0),
        weight: DashFontWeight.bold,
        color: withAlpha(pal.textMuted, 0.92),
        align: DashTextAlign.center
    )
    let line = strLen(unit) > 0 ? "\(value) \(unit)" : value
    canvas.drawText(
        text: line,
        x: cx, y: topY + mHy(m, 22.0),
        size: mSp(m, 18.0),
        weight: DashFontWeight.heavy,
        color: color,
        align: DashTextAlign.center,
        monoDigits: true
    )
}