// 武陵听雷 • Original UI code for NinebotDash 1.7.2. Release 1.4.1.
// Artwork and reference credits are listed in 设计素材.md.
import Foundation

// @ninebot-theme
// id: wuling_river
// name: 武陵听雷 · 江山
// shortTag: 武陵江山
// author: Codex
// appearance: dark
// brands: zeeho
// screens: 6.2inch
// entry: drawWulingRiverTheme
// reactive: true
// navigation: true
// mapBackdrop: false
// usesGear: true
// continuousDynamic: true

private let wlJade = rgba(128.0,247.0,217.0)
private let wlGold = rgba(255.0,219.0,140.0)
private let wlWhite = rgba(247.0,253.0,253.0)
private let wlDim = rgba(180.0,206.0,204.0)
private let wlRed = rgba(255.0,93.0,91.0)
private let wlGreen = rgba(70.0,255.0,169.0)
// FluxVM copies scalar globals for every draw. This object is local to this
// module and independent of the state advanced by beginReactiveThemeFrame.
private let wlMemory = ReactiveThemeState()

private func wlLabel(_ c: DashCanvas, _ t: String, _ x: Double, _ y: Double, _ size: Double, _ color: DashColor) {
    c.drawText(text: t, x: x, y: y, size: size, weight: DashFontWeight.bold, color: color, align: DashTextAlign.center, monoDigits: true)
}
private func wlBox(_ c: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: DashColor) {
    c.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: col)
}
private func wlDigit(_ c: DashCanvas, _ v: Int, _ x: Double, _ w: Double) {
    c.drawImage(name: "n" + fmt0(toDouble(v)), cx: x, cy: 143.0, width: w, height: 122.0)
}
private func wlSpeed(_ c: DashCanvas, _ v: Double) {
    let n = iClamp(roundInt(v), 0, 999)
    if n < 10 {
        wlDigit(c,n,512.0,107.0)
    } else if n < 100 {
        wlDigit(c,n / 10,461.0,107.0)
        wlDigit(c,n % 10,563.0,107.0)
    } else {
        wlDigit(c,n / 100,431.0,84.0)
        wlDigit(c,(n / 10) % 10,512.0,84.0)
        wlDigit(c,n % 10,593.0,84.0)
    }
}
private func wlArc(_ c: DashCanvas, _ a: Double, _ b: Double, _ col: DashColor) {
    // Quartz needs increasing angles, including when the right hand needle travels up.
    let lo = dMin(a,b)
    let hi = dMax(a,b)
    if hi - lo > 0.002 {
        c.drawArc(cx:512.0, cy:181.0, radius:219.0, startDeg:lo, endDeg:hi, color:withAlpha(col,0.17), lineWidth:15.0, cap:DashLineCap.butt)
        c.drawArc(cx:512.0, cy:181.0, radius:219.0, startDeg:lo, endDeg:hi, color:col, lineWidth:7.0, cap:DashLineCap.butt)
    }
}
private func wlNeedle(_ c: DashCanvas, _ a: Double, _ col: DashColor, _ pulse: Double) {
    let r = a * 0.0174532925199433
    let x = 512.0 + 219.0*dCos(r)
    let y = 181.0 + 219.0*dSin(r)
    c.drawRadialGlow(cx:x,cy:y,radius:14.0 + pulse*6.0,innerColor:withAlpha(col,0.86),outerColor:withAlpha(col,0.0))
    c.drawLine(x1:x-8.0*dCos(r),y1:y-8.0*dSin(r),x2:x+10.0*dCos(r),y2:y+10.0*dSin(r),color:wlWhite,width:3.0)
    c.fillCircle(cx:x,cy:y,radius:5.8,color:col)
    c.fillCircle(cx:x,cy:y,radius:3.4,color:wlWhite)
}
private func wlGauges(_ c: DashCanvas, _ s: TelemetrySnapshot, _ now: Double, _ valid: Bool, _ wlVelocity: Double, _ wlWatts: Double) {
    let pulse = 0.5 + 0.5*dSin(now*5.6)
    let va = 139.0 + 82.0*dClamp(wlVelocity/120.0,0.0,1.0)
    let vr = 139.0 + 82.0*100.0/120.0
    if valid {
        wlArc(c,139.0,dMin(va,vr),wlJade)
        if va > vr { wlArc(c,vr,va,wlRed) }
        wlNeedle(c,va,s.speedKmh >= 100.0 ? wlRed : wlJade,s.speedKmh >= 100.0 ? pulse : 0.0)
        wlSpeed(c,s.speedKmh)
    } else {
        wlLabel(c,"—",512.0,140.0,82.0,wlDim)
    }
    let v0 = 41.0 - 82.0*2.0/17.0
    let pr = 41.0 - 82.0*14.0/17.0
    let pa = 41.0 - 82.0*dClamp((wlWatts+2000.0)/17000.0,0.0,1.0)
    var tint = wlGold
    if let w = s.vehiclePowerWatts {
        if w < 0.0 { tint = wlGreen }
        if w >= 12000.0 { tint = rgba(255.0,128.0,113.0) }
        if pa > v0 {
            wlArc(c,v0,pa,wlGreen)
        } else {
            wlArc(c,v0,dMax(pa,pr),wlGold)
            if pa < pr { wlArc(c,pr,pa,wlRed) }
        }
        wlNeedle(c,pa,tint,w >= 12000.0 ? pulse : 0.0)
        let text = fmt0(w)
        let z = strLen(text) > 5 ? 30.0 : 36.0
        let inset = dClamp(5.0-toDouble(strLen(text)),0.0,3.0)*9.0
        wlLabel(c,w < 0.0 ? "回收" : "功率",417.0+inset,274.0,19.0,tint)
        wlLabel(c,text,521.0,273.0,z,wlWhite)
        wlLabel(c,"W",616.0-inset,274.0,23.0,tint)
    } else {
        // A missing sample must not turn a power scale into a second G meter.
        wlLabel(c,"功率",444.0,274.0,19.0,wlDim)
        wlLabel(c,"—",521.0,273.0,33.0,wlDim)
        wlLabel(c,"W",589.0,274.0,23.0,wlDim)
    }
    let g = dAbs(s.longitudinalG) < 0.005 ? 0.0 : s.longitudinalG
    let gc = g < 0.0 ? rgba(255.0,156.0,128.0) : (g > 0.0 ? wlJade : wlWhite)
    // One continuous, centre-zero rail. Only the marker and active span move.
    let tip = 512.0 + 136.0*dClamp(g/0.6,-1.0,1.0)
    if dAbs(tip-512.0) > 0.1 {
        c.drawLine(x1:512.0,y1:331.0,x2:tip,y2:331.0,color:gc,width:4.5)
    }
    c.drawRadialGlow(cx:tip,cy:331.0,radius:8.0,innerColor:withAlpha(gc,0.78),outerColor:withAlpha(gc,0.0))
    c.fillCircle(cx:tip,cy:331.0,radius:3.0,color:wlWhite)
    wlLabel(c,"纵向",469.0,310.0,17.0,wlWhite)
    wlLabel(c,fmtSigned2(g),522.0,310.0,23.0,gc)
    wlLabel(c,"G",566.0,310.0,17.0,wlGold)
}

// This module-private ReactiveThemeState is persistent in FluxVM.
// loadOutFrac stores net Wh, loadRegenFrac marks a sampled session.
// ambientPhase, starPhase and warpPhase remember duration, source and mode.
// The displayed number only includes contiguous, observed power samples.
private func wlNetEnergy(_ s: TelemetrySnapshot, _ dt: Double, _ hadPower: Bool) {
    let memo = wlMemory
    var source = 0.0
    if s.telemetrySource == TelemetrySource.externalController { source = 1.0 }
    if s.telemetrySource == TelemetrySource.vehicleBLE { source = 2.0 }
    let mode = s.isSimulated ? 1.0 : 0.0
    let restart = memo.starPhase == source && s.tripDurationSec+0.5 < memo.ambientPhase
    let reset = restart || mode != memo.warpPhase
    if reset {
        memo.loadOutFrac = 0.0
        memo.loadRegenFrac = 0.0
    }
    if let watts = s.vehiclePowerWatts {
        if !reset && hadPower && dt > 0.0 && dt <= 2.0 {
            let increment = (memo.lastValidPowerWatts+watts)*dt/7200.0
            memo.loadOutFrac = memo.loadOutFrac+increment
        }
        memo.lastValidPowerWatts = watts
        memo.loadRegenFrac = 1.0
    }
    memo.ambientPhase = s.tripDurationSec
    memo.starPhase = source
    memo.warpPhase = mode
}

// Heading comes from Core Location via the snapshot. This state lives in the
// module's own memo, independent of the stock reactive frame's state.
private func wlCompass(_ c: DashCanvas, _ s: TelemetrySnapshot, _ dt: Double, _ fresh: Bool, _ extra: Double) {
    let memo = wlMemory
    let cx = 517.0
    let cy = 435.0
    let radius = 39.5 + 0.19*extra
    c.drawImage(name:"bezel",cx:cx,cy:cy,width:radius*2.3,height:radius*2.3)
    if !s.hasGPSFix {
        memo.powerDialShiftReset = true
        wlLabel(c,"待定位",cx,cy,16.5,wlDim)
        return
    }
    let dest = dRem(s.headingDegrees+360.0,360.0)
    var h = memo.headingSmooth
    if fresh || memo.powerDialShiftReset {
        h = dest
    } else {
        let delta = dRem(dest-h+540.0,360.0)-180.0
        h = dRem(h+delta*(1.0-dExp(-dt/0.13))+360.0,360.0)
    }
    memo.headingSmooth = h
    memo.powerDialShiftReset = false
    c.drawImage(name:"rose",cx:cx,cy:cy,width:radius*2.0,height:radius*2.0,rotationDeg:0.0-h)
    let rad = h*0.0174532925199433
    let dx = radius*0.645*dSin(rad)
    let dy = radius*0.645*dCos(rad)
    let z = 16.2 + extra*0.049
    wlLabel(c,"北",cx-dx,cy-dy,z,rgba(255.0,112.0,100.0))
    wlLabel(c,"东",cx+dy,cy-dx,z,wlWhite)
    wlLabel(c,"南",cx+dx,cy+dy,z,wlWhite)
    wlLabel(c,"西",cx-dy,cy+dx,z,wlWhite)
    let deg = h >= 359.5 ? "0" : fmt0(h)
    wlLabel(c,deg+"°",cx,cy,12.5+extra*0.04,wlGold)
}

private func wlBikeStatus(_ c: DashCanvas, _ s: TelemetrySnapshot, _ low: Bool) {
    if s.vehicleGear.hasData && !low {
        wlLabel(c,"档位",595.0,229.0,14.0,wlGold)
        wlLabel(c,s.vehicleGear.label,626.0,229.0,20.0,wlJade)
    }
}
private func wlNotice(_ c: DashCanvas, _ s: TelemetrySnapshot, _ active: Bool) {
    if active {
        if let n = s.navigation {
            wlBox(c,244.0,348.0,536.0,41.0,rgba(5.0,48.0,39.0))
            c.drawLine(x1:245.0,y1:348.0,x2:779.0,y2:348.0,color:wlJade,width:1.3)
            drawNavTurnGlyph(canvas:c,cx:267.0,cy:368.0,scale:1.05,maneuver:n.maneuver,color:wlGreen)
            wlLabel(c,navFormatLargeTurnDist(n.nextTurnDistanceMeters),329.0,368.0,20.0,wlWhite)
            wlLabel(c,navManeuverActionLabel(n.maneuver),407.0,368.0,16.0,wlJade)
            c.save()
            c.clipRect(rect:DashRect(x:449.0,y:350.0,width:146.0,height:37.0))
            let big = strLen(n.nextRoadName) > 8
            c.drawText(text:n.nextRoadName,x:450.0,y:368.0,size:big ? 15.0 : 18.0,weight:DashFontWeight.bold,color:wlWhite,align:DashTextAlign.left)
            c.restore()
            if strLen(n.nextRoadName) > 9 {
                wlBox(c,578.0,351.0,20.0,35.0,rgba(5.0,48.0,39.0))
                wlLabel(c,"…",586.0,368.0,16.0,wlWhite)
            }
            wlLabel(c,navFormatRemainingDist(n.remainingDistanceMeters),642.0,368.0,16.0,wlWhite)
            wlLabel(c,navFormatRemainingTime(n.remainingDurationSeconds),734.0,368.0,14.0,wlJade)
        }
    } else {
        c.drawImage(name:"ribbon",cx:512.0,cy:368.0,width:458.0,height:40.0)
        if s.tirePressure.hasSamples {
            let t = s.tirePressure
            wlTire(c,"前",416.0,t.frontPressureBar,t.frontTemperatureC)
            wlTire(c,"后",608.0,t.rearPressureBar,t.rearTemperatureC)
            c.fillCircle(cx:512.0,cy:369.0,radius:3.2,color:wlGold)
        } else {
            var peak = "—"
            if s.vehiclePowerWatts != nil || s.peakPowerWatts > 0.0 {
                peak = fmt1(s.peakPowerWatts/1000.0)
            }
            var used = "—"
            if wlMemory.loadRegenFrac > 0.5 {
                let total = wlMemory.loadOutFrac
                let net = dAbs(total) < 0.05 ? 0.0 : total
                used = dAbs(net) >= 1000.0 ? fmt0(net) : fmt1(net)
            }
            let size = strLen(used) > 5 ? 16.0 : 17.5
            wlLabel(c,"峰值  "+peak+" kW",390.0,368.0,17.0,wlWhite)
            wlBox(c,462.0,359.0,1.3,18.0,withAlpha(wlGold,0.70))
            wlLabel(c,"电耗  "+used+" Wh",541.0,368.0,size,wlJade)
            wlBox(c,620.0,359.0,1.3,18.0,withAlpha(wlGold,0.70))
            wlLabel(c,snapshotClockText(s),670.0,368.0,20.0,wlGold)
        }
    }
}
private func wlTire(_ c: DashCanvas, _ tag: String, _ x: Double, _ psi: Double?, _ temp: Double?) {
    var a = "—"
    var b = "—"
    var color = wlJade
    if let p = psi {
        a = fmt1(p)
        if p < 1.85 || p > 3.10 { color = wlGold }
        if p < 1.55 || p > 3.35 { color = wlRed }
    }
    if let t = temp {
        b = fmt0(t)+"°C"
        if t >= 52.0 && t < 62.0 { color = wlGold }
        if t >= 62.0 { color = wlRed }
    }
    c.fillCircle(cx:x-72.0,cy:369.0,radius:3.8,color:color)
    wlLabel(c,tag,x-53.0,369.0,16.0,wlDim)
    wlLabel(c,a,x-12.0,369.0,21.0,wlWhite)
    wlLabel(c,b,x+42.0,369.0,16.0,wlWhite)
}

private func wlMetric(_ c: DashCanvas, _ x: Double, _ title: String, _ value: String, _ unit: String) {
    wlLabel(c,title,x,407.0,16.0,wlDim)
    let z = strLen(value) > 6 ? 23.0 : 28.0
    wlLabel(c,value,x,437.0,z,wlWhite)
    wlLabel(c,unit,x,464.0,15.0,wlGold)
}
private func wlFooter(_ c: DashCanvas, _ s: TelemetrySnapshot, _ low: Bool) {
    var soc = "—"
    var cap = "车电"
    var f = 0.0
    var hue = low ? wlRed : wlJade
    var volts = "—"
    var range = "—"
    var avg = s.avgSpeedKmh
    var peak = s.maxSpeedKmh
    var trip = s.tripDistanceKm
    if let b = s.vehicleBatteryPercent {
        soc = fmt0(toDouble(b))+"%"
        f = toDouble(b)/100.0
        if s.batteryIsEstimated { cap = "估算电量" }
        if low { cap = "低电量" }
    } else if s.batteryLevel >= 0.0 {
        cap = "手机电量"
        f = dClamp(s.batteryLevel,0.0,1.0)
        soc = fmt0(f*100.0)+"%"
        hue = wlDim
    }
    if let voltage = s.vehicleBatteryVoltage { volts = fmt1(voltage) }
    if let km = s.vehicleRangeKm { range = fmt0(km) }
    if low { wlBox(c,0.0,392.0,159.0,88.0,rgba(67.0,19.0,23.0)) }
    wlLabel(c,cap,80.0,406.0,16.0,low ? wlRed : wlDim)
    wlLabel(c,soc,80.0,433.0,29.0,hue)
    wlBox(c,25.0,469.0,110.0,3.0,rgba(39.0,68.0,65.0))
    if f > 0.0 { wlBox(c,25.0,469.0,dClamp(f,0.0,1.0)*110.0,3.0,hue) }
    if s.vehicleRangeKm != nil {
        wlMetric(c,220.0,"续航",range,"km")
    } else if s.vehicleBatteryPercent != nil {
        wlMetric(c,220.0,"估余容量",fmt1(113.0*f),"Ah")
    } else {
        let fix = s.hasGPSFix && s.gpsAccuracyMeters >= 0.0
        wlMetric(c,220.0,"定位精度",fix ? fmt0(s.gpsAccuracyMeters) : "—","m")
    }
    if s.vehicleBatteryVoltage != nil {
        wlMetric(c,366.0,"电池电压",volts,"V")
    } else {
        wlMetric(c,366.0,"骑行时长",fmt0(s.tripDurationSec/60.0),"min")
    }
    wlMetric(c,659.0,"本次里程",fmt1(trip),"km")
    wlMetric(c,805.0,"均速",fmt1(avg),"km/h")
    wlMetric(c,951.0,"极速",fmt0(peak),"km/h")
}
// t is elapsed scene time, in seconds. Hide the loop reset at zero alpha.
private func wlLeaf(_ c: DashCanvas, _ t: Double, _ side: Double, _ start: Double, _ offset: Double, _ size: Double) {
    let u = dRem(t + offset,8.0)/8.0
    let wind = u*6.28318530718
    let x = start + 17.0*dSin(1.5*wind+offset) + 13.0*dCos(wind)
    let y = 4.0 + 379.0*u
    let opacity = dClamp(dMin(u,1.0-u)*8.0,0.0,1.0)
    c.drawImage(name:"gingko",cx:512.0+side*(x-512.0),cy:y,width:size,height:size,rotationDeg:side*(53.0*dSin(wind*2.0)+u*198.0),alpha:opacity)
}
// Same response and opacity curve as the upstream Hajimiao theme (JZSTAR01)
// and ReactiveThemeCore (Fancy), with local thresholds for the AE5i Pro.
// The three layout images never move. Only their contributions change.
private func wlPage(_ c: DashCanvas, _ name: String, _ w: Double, _ gain: Double) {
    if w > 0.008 {
        let a = dClamp(w + gain*w*(1.0-w),0.0,1.0)
        c.drawImage(name:name,cx:512.0,cy:240.0,width:1024.0,height:480.0,alpha:a)
    }
}
private func wlCrossfade(_ c: DashCanvas, _ dt: Double, _ fresh: Bool, _ target: Int) {
    let memo = wlMemory
    // Each frame decays from the actual composition, even after a reversal.
    let keep = fresh ? 0.0 : dExp(-dt/0.28)
    let enter = 1.0-keep
    let a = memo.rheoW1*keep + (target == 0 ? enter : 0.0)
    let b = memo.rheoW2*keep + (target == 1 ? enter : 0.0)
    let d = memo.rheoW3*keep + (target == 2 ? enter : 0.0)
    let sum = dMax(0.0001,a+b+d)
    memo.rheoW1 = a/sum
    memo.rheoW2 = b/sum
    memo.rheoW3 = d/sum
    // When an interrupt leaves three translucent pages, compensate for
    // extra background bleed. Ordinary two-page fades keep the reference gain.
    let tail = dMin(memo.rheoW1,dMin(memo.rheoW2,memo.rheoW3))
    let gain = 0.36+0.60*tail
    wlPage(c,"coats",memo.rheoW1,gain)
    wlPage(c,"ink",memo.rheoW2,gain)
    wlPage(c,"jade",memo.rheoW3,gain)
}
// Matches the centre filament of the pre-rendered river textures. Both
// banks share a phase, with a soft fade near the ends of the path.
private func wlWake(_ c: DashCanvas, _ u: Double, _ dy: Double, _ level: Double, _ tint: DashColor) {
    let x = 174.0*u
    let y = 315.0 - 87.0*u*u*u*u + 4.5*dSin(6.28318530718*u) + dy
    let light = dClamp(dMin(u,1.0-u)*7.0,0.0,1.0)*level
    let radius = 8.0 + light*5.5
    let halo = withAlpha(tint,light*0.78)
    let soft = withAlpha(tint,0.0)
    let pearl = withAlpha(wlWhite,light)
    c.drawRadialGlow(cx:512.0-x,cy:y,radius:radius,innerColor:halo,outerColor:soft)
    c.drawRadialGlow(cx:512.0+x,cy:y,radius:radius,innerColor:halo,outerColor:soft)
    c.fillCircle(cx:512.0-x,cy:y,radius:1.2+light,color:pearl)
    c.fillCircle(cx:512.0+x,cy:y,radius:1.2+light,color:pearl)
}
private func wlBasin(_ c: DashCanvas, _ t: Double, _ dt: Double, _ fresh: Bool, _ live: Bool, _ quiet: Bool, _ watts: Double) {
    let memo = wlMemory
    let a = t*0.05235987755983
    let calm = quiet ? 0.60 : 1.0
    let regen = live && watts < 0.0
    let load = live ? dClamp(dAbs(watts)/(regen ? 2000.0 : 15000.0),0.0,1.0) : 0.0
    // Integrate travel. A new speed or a direction reversal cannot jump
    // the spark to a different place or reset the mountain parallax.
    var travel = memo.powerDialNeedleFrac
    var energy = memo.loadHoldFrac
    let rate = (0.24 + 0.46*load) * (regen ? -1.0 : 1.0)
    if fresh {
        travel = 0.22
        energy = load
    } else {
        travel = dRem(1.0+travel+dt*rate*calm,1.0)
        energy = dLerp(energy,load,1.0-dExp(-dt/0.2))
    }
    memo.powerDialNeedleFrac = travel
    memo.loadHoldFrac = energy
    c.save()
    // All planes are continuous across the gauge and both portraits.
    // Allow for maximal horizontal drift on both sides, even at loop reset.
    c.drawImage(name:"riverSky",cx:512.0,cy:251.0,width:1024.0,height:550.0)
    c.drawImage(name:"riverMoon",cx:512.0,cy:44.0,width:96.0,height:96.0,rotationDeg:t*9.0,alpha:0.97)
    c.drawImage(name:"riverFar",cx:512.0+13.0*dSin(a*7.0),cy:142.0,width:1152.0,height:268.0)
    c.drawImage(name:"riverMist",cx:512.0+48.0*dSin(a*9.0),cy:139.0+4.0*dSin(a*12.0),width:1152.0,height:224.0,alpha:0.92)
    c.drawImage(name:"riverNear",cx:512.0-21.0*dSin(a*10.0),cy:188.0,width:1152.0,height:248.0)
    c.drawImage(name:"lake",cx:512.0+32.0*dSin(a*11.0),cy:363.0+2.4*dCos(a*19.0),width:1152.0,height:294.0)
    c.drawImage(name:"wisp",cx:512.0+46.0*dCos(a*7.0),cy:228.0+3.0*dSin(a*13.0),width:1152.0,height:148.0)
    let tide = -11.0+2.6*dSin(a*22.0)
    var silk = "riverGold"
    if regen { silk = "riverGreen" }
    if !live { silk = "riverBlue" }
    let intensity = (0.60 + energy*0.34 + 0.055*dSin(a*23.0))*calm
    c.drawImage(name:silk,cx:512.0,cy:278.0+tide,width:384.0,height:136.0,alpha:intensity)
    if live && dAbs(watts) > 1.0 {
        let tint = regen ? wlGreen : wlGold
        let strength = (0.74+energy*0.26)*calm
        wlWake(c,travel,tide,strength,tint)
        wlWake(c,dRem(travel+0.5,1.0),tide,strength*0.72,tint)
    }
    if quiet {
        wlBox(c,0.0,-24.0,1024.0,550.0,rgba(1.0,17.0,20.0,0.15))
    }
    c.restore()
}
// Scene time is integrated independently from page selection.
private func wlScene(_ c: DashCanvas, _ dt: Double, _ fresh: Bool, _ v: Double, _ target: Int, _ live: Bool, _ quiet: Bool, _ watts: Double) {
    let memo = wlMemory
    var t = memo.rheoSliderPos
    var rate = memo.powerDialGSmooth
    let pace = quiet ? 0.65 : 0.78 + 0.67*dClamp(v/90.0,0.0,1.0)
    if fresh {
        t = 0.0
        rate = pace
    } else {
        rate = dLerp(rate,pace,1.0-dExp(-dt/0.45))
        t = dRem(t+dt*rate,120.0)
    }
    memo.rheoSliderPos = t
    memo.powerDialGSmooth = rate
    wlBasin(c,t,dt,fresh,live,quiet,watts)
    wlLeaf(c,t,1.0,51.0,1.0,22.0)
    wlLeaf(c,t,1.0,225.0,4.6,17.0)
    wlLeaf(c,t,1.0,84.0,6.8,14.0)
    wlLeaf(c,t,-1.0,62.0,3.0,19.0)
    wlLeaf(c,t,-1.0,211.0,1.9,15.0)
    wlLeaf(c,t,-1.0,105.0,6.3,17.0)
    c.drawImage(name:"plinth",cx:512.0,cy:365.0,width:1024.0,height:50.0)
    wlCrossfade(c,dt,fresh,target)
    c.drawImage(name:"powerface",cx:512.0,cy:240.0,width:1024.0,height:480.0)
}
public func drawWulingRiverTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey:"wuling_river",canvas:canvas,state:reactiveFX,powerFX:powerFX,s:s)
    let now = ctx.now
    let memo = wlMemory
    let wlLast = memo.gPeakStamp
    var wlVelocity = memo.speedFrac * 120.0
    var wlWatts = memo.powerDialWattsSmooth
    let wlWasLive = memo.powerDialRegenActive
    var wlArt = memo.rheoActiveTier
    var wlWait = memo.rheoPeakHoldSec
    var wlTarget = memo.virtualPowerGear
    let dt = now - wlLast
    let fresh = wlLast <= 0.0 || dt < 0.0 || dt > 1.0 || (ctx.fx.didSnap && dt > 0.0)
    let v = dMax(0.0,s.speedKmh)
    let watts = s.vehiclePowerWatts ?? 0.0
    let live = s.vehiclePowerWatts != nil
    let valid = s.telemetrySource != TelemetrySource.gpsIMU || s.hasGPSFix || s.isSimulated
    let low = (s.vehicleBatteryPercent ?? 100) <= 15
    let nav = ctx.signals.isNavActive
    if fresh || !valid {
        wlVelocity = v
    } else {
        wlVelocity = dLerp(wlVelocity,v,1.0-dExp(-dt/0.079))
    }
    if fresh || !live || !wlWasLive || watts*wlWatts < 0.0 {
        wlWatts = watts
    } else {
        wlWatts = dLerp(wlWatts,watts,1.0-dExp(-dt/0.104))
    }
    wlNetEnergy(s,dt,wlWasLive)
    memo.powerDialRegenActive = live
    memo.gPeakStamp = now
    memo.powerDialWattsSmooth = wlWatts
    memo.speedFrac = wlVelocity / 120.0
    var wanted = 1
    let stopped = v < (wlArt == 0 ? 2.0 : 0.8)
    let pulling = watts >= (wlArt == 2 ? 2200.0 : 3200.0)
    let regen = watts <= (wlArt == 2 ? -60.0 : -160.0)
    let gMode = !live && dAbs(s.longitudinalG) >= (wlArt == 2 ? 0.12 : 0.22)
    if !nav && !low && valid {
        if stopped { wanted = 0 }
        else if pulling || regen || gMode { wanted = 2 }
    }
    if wanted != wlTarget {
        wlTarget = wanted
        wlWait = 0.0
    }
    if fresh || nav || low || !valid {
        wlArt = wanted
        wlWait = 0.0
    } else if wlArt != wanted {
        wlWait = wlWait + dMax(0.0,dt)
        let hold = wanted == 0 ? 1.6 : (wanted == 1 ? 0.7 : 0.25)
        if wlWait >= hold { wlArt = wanted }
    } else {
        wlWait = 0.0
    }
    memo.rheoActiveTier = wlArt
    memo.rheoPeakHoldSec = wlWait
    memo.virtualPowerGear = wlTarget
    canvas.save()
    // The ZEEHO hot-theme viewport has already removed its 48 virtual rows.
    // Fit width, letting the lake and the bottom band absorb the extra height.
    let sw = ctx.screen.width - ctx.screen.leftInset - ctx.screen.rightInset
    let sh = ctx.screen.height - ctx.screen.topInset - ctx.screen.bottomInset
    let fit = dMin(sw/1024.0,sh/480.0)
    let extra = dClamp(sh/fit-480.0,0.0,42.0)
    let ox = ctx.screen.leftInset + (sw-1024.0*fit)*0.5
    let oy = ctx.screen.topInset + sh-(480.0+extra)*fit
    canvas.translate(dx:ox,dy:oy)
    canvas.scale(sx:fit,sy:fit)
    canvas.clipRect(rect:DashRect(x:0.0,y:0.0,width:1024.0,height:480.0+extra))
    canvas.save()
    canvas.translate(dx:0.0,dy:extra*0.20)
    wlScene(canvas,dt,fresh,wlVelocity,wlArt,live,nav || low || !valid,watts)
    wlBikeStatus(canvas,s,low)
    wlGauges(canvas,s,now,valid,wlVelocity,wlWatts)
    canvas.restore()
    canvas.save()
    canvas.translate(dx:0.0,dy:extra*0.45)
    wlNotice(canvas,s,nav)
    canvas.restore()
    let top = 390.0+extra*0.52
    let height = 90.0+extra*0.48
    canvas.drawImage(name:"bank",cx:512.0,cy:top+height*0.5,width:1024.0,height:height)
    canvas.translate(dx:0.0,dy:extra*0.76)
    wlFooter(canvas,s,low)
    wlCompass(canvas,s,dt,fresh,extra)
    canvas.restore()
}
