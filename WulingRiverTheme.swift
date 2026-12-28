// 武陵听雷 • Original UI code for NinebotDash 1.7.2. Adaptive 1.5.0.
// Artwork and reference credits are listed in 设计素材.md.
import Foundation

// @ninebot-theme
// id: wuling_flex
// name: 武陵听雷 · 江山 多屏版
// shortTag: 江山多屏
// author: Codex
// appearance: dark
// brands: all
// screens: all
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
// Tuning values are written by the offline editor. All values are display scales.
// A speed limit of zero selects the app's maximum dial setting.
private let wlVMax = 120.0
private let wlVRed = 100.0
private let wlKWMax = 15.0
private let wlKWRed = 12.0
private let wlRecoverKW = 2.0
private let wlBrakeG = 0.60
private let wlDriveG = 0.60
private let wlAh = 113.0
private let wlPreferAh = false

private func wlTopSpeed(_ s: TelemetrySnapshot) -> Double {
    if wlVMax > 0.0 { return wlVMax }
    return s.maxScaleKmh > 0.0 ? s.maxScaleKmh : 120.0
}
private func wlRedSpeed(_ top: Double) -> Double {
    if wlVMax > 0.0 { return wlVRed }
    return top*5.0/6.0
}
private func wlTextNum(_ x: Double) -> String {
    if dAbs(x-toDouble(roundInt(x))) < 0.001 { return fmt0(x) }
    return fmt1(x)
}
// Bound the regeneration sector so the zero tick and the end labels remain
// separated for asymmetric configurations. Both sides are independently linear.
private func wlZero() -> Double {
    if wlRecoverKW <= 0.0 { return 41.0 }
    let f = dClamp(wlRecoverKW/(wlRecoverKW+wlKWMax),0.14,0.34)
    return 41.0-82.0*f
}
private func wlKWAngle(_ kw: Double) -> Double {
    let zero = wlZero()
    if kw < 0.0 && wlRecoverKW > 0.0 {
        return zero+(41.0-zero)*dClamp(-kw/wlRecoverKW,0.0,1.0)
    }
    return zero-(zero+41.0)*dClamp(kw/wlKWMax,0.0,1.0)
}
private func wlRim(_ c: DashCanvas, _ lo: Double, _ hi: Double, _ r: Double, _ width: Double, _ color: DashColor) {
    if hi-lo > 0.001 {
        c.drawArc(cx:512.0,cy:181.0,radius:r,startDeg:lo,endDeg:hi,color:color,lineWidth:width,cap:DashLineCap.butt)
    }
}
private func wlTicks(_ c: DashCanvas, _ a: Double, _ b: Double, _ top: Double, _ red: Double, _ n: Int, _ speed: Bool, _ compact: Bool) {
    let steps = n*4
    for j in 0...steps {
        let f = toDouble(j)/toDouble(steps)
        let angle = (a+(b-a)*f)*0.0174532925199433
        let x = dCos(angle)
        let y = dSin(angle)
        let v = top*f
        let tint = v+0.00001 >= red ? wlRed : (speed ? wlJade : wlGold)
        let big = j%4 == 0
        let r = big ? 197.0 : 205.0
        c.drawLine(x1:512.0+211.0*x,y1:181.0+211.0*y,x2:512.0+r*x,y2:181.0+r*y,color:tint,width:big ? 2.8 : 1.45)
        if big {
            let text = wlTextNum(v)
            let z = compact ? 23.0 : 18.0
            let size = dMin(z,59.0/toDouble(strLen(text))*1.30)
            let radius = 178.0
            wlLabel(c,text,512.0+radius*x,181.0+radius*y,size,tint)
        }
    }
}
private func wlScale(_ c: DashCanvas, _ s: TelemetrySnapshot, _ compact: Bool) {
    let top = wlTopSpeed(s)
    let red = wlRedSpeed(top)
    let limit = wlTopSpeed(s)
    let red = wlRedSpeed(limit)
    let va = 139.0+82.0*red/top
    let zero = wlZero()
    let pa = wlKWAngle(wlKWRed)
    wlRim(c,139.0,221.0,231.0,1.25,withAlpha(wlGold,0.66))
    wlRim(c,-41.0,41.0,231.0,1.25,withAlpha(wlGold,0.66))
    wlRim(c,139.0,221.0,219.0,14.0,rgba(1.0,20.0,17.0))
    wlRim(c,-41.0,41.0,219.0,14.0,rgba(1.0,20.0,17.0))
    wlRim(c,139.0,va,219.0,7.0,rgba(32.0,75.0,70.0))
    wlRim(c,va,221.0,219.0,7.0,rgba(192.0,52.0,57.0))
    wlRim(c,va,221.0,230.0,2.5,wlRed)
    wlRim(c,-41.0,pa,219.0,7.0,rgba(192.0,52.0,57.0))
    wlRim(c,-41.0,pa,230.0,2.5,wlRed)
    wlRim(c,pa,zero,219.0,7.0,rgba(91.0,76.0,52.0))
    wlRim(c,zero,41.0,219.0,7.0,rgba(28.0,153.0,93.0))
    var count = 5
    if roundInt(top)%6 == 0 { count = 6 }
    else if roundInt(top)%5 != 0 && roundInt(top)%4 == 0 { count = 4 }
    wlTicks(c,139.0,221.0,top,red,count,true,compact)
    wlTicks(c,zero,-41.0,wlKWMax,wlKWRed,zero < 21.0 ? 4 : 5,false,compact)
    if wlRecoverKW > 0.0 {
        for j in 1...4 {
            let a = (zero+(41.0-zero)*toDouble(j)/4.0)*0.0174532925199433
            let r = j == 4 ? 197.0 : 205.0
            c.drawLine(x1:512.0+211.0*dCos(a),y1:181.0+211.0*dSin(a),x2:512.0+r*dCos(a),y2:181.0+r*dSin(a),color:wlGreen,width:j == 4 ? 2.7 : 1.6)
        }
        let text = "−"+wlTextNum(wlRecoverKW)
        wlLabel(c,text,646.0,298.0,dMin(compact ? 22.0 : 18.0,77.0/toDouble(strLen(text))),wlGreen)
    }
    let z = compact ? 18.0 : 15.0
    wlLabel(c,"km/h",432.0,51.0,z,wlJade)
    wlLabel(c,"kW",592.0,51.0,z+1.0,wlGold)
    wlLabel(c,"−"+fmt2(wlBrakeG),414.0,314.0,z,wlDim)
    wlLabel(c,"+"+fmt2(wlDriveG),610.0,314.0,z,wlDim)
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
private func wlGauges(_ c: DashCanvas, _ s: TelemetrySnapshot, _ now: Double, _ valid: Bool, _ wlVelocity: Double, _ wlWatts: Double, _ compact: Bool) {
    let pulse = 0.5 + 0.5*dSin(now*5.6)
    let limit = wlTopSpeed(s)
    let red = wlRedSpeed(limit)
    let va = 139.0 + 82.0*dClamp(wlVelocity/limit,0.0,1.0)
    let vr = 139.0 + 82.0*red/limit
    if valid {
        wlArc(c,139.0,dMin(va,vr),wlJade)
        if va > vr { wlArc(c,vr,va,wlRed) }
        wlNeedle(c,va,s.speedKmh >= red ? wlRed : wlJade,s.speedKmh >= red ? pulse : 0.0)
        wlSpeed(c,s.speedKmh)
    } else {
        wlLabel(c,"—",512.0,140.0,82.0,wlDim)
    }
    let v0 = wlZero()
    let pr = wlKWAngle(wlKWRed)
    let pa = wlKWAngle(wlWatts/1000.0)
    var tint = wlGold
    if let w = s.vehiclePowerWatts {
        if w < 0.0 { tint = wlGreen }
        if w >= wlKWRed*1000.0 { tint = rgba(255.0,128.0,113.0) }
        if pa > v0 {
            wlArc(c,v0,pa,wlGreen)
        } else {
            wlArc(c,v0,dMax(pa,pr),wlGold)
            if pa < pr { wlArc(c,pr,pa,wlRed) }
        }
        wlNeedle(c,pa,tint,w >= wlKWRed*1000.0 ? pulse : 0.0)
        let text = fmt0(w)
        let z = strLen(text) > 5 ? 30.0 : 36.0
        let inset = dClamp(5.0-toDouble(strLen(text)),0.0,3.0)*9.0
        wlLabel(c,w < 0.0 ? "回收" : "功率",417.0+inset,274.0,compact ? 22.0 : 19.0,tint)
        wlLabel(c,text,521.0,273.0,z,wlWhite)
        wlLabel(c,"W",616.0-inset,274.0,23.0,tint)
    } else {
        // A missing sample must not turn a power scale into a second G meter.
        wlLabel(c,"功率",444.0,274.0,compact ? 22.0 : 19.0,wlDim)
        wlLabel(c,"—",521.0,273.0,33.0,wlDim)
        wlLabel(c,"W",589.0,274.0,23.0,wlDim)
    }
    let g = dAbs(s.longitudinalG) < 0.005 ? 0.0 : s.longitudinalG
    let gc = g < 0.0 ? rgba(255.0,156.0,128.0) : (g > 0.0 ? wlJade : wlWhite)
    // One continuous, centre-zero rail. Only the marker and active span move.
    let tip = 512.0 + 136.0*dClamp(g/(g < 0.0 ? wlBrakeG : wlDriveG),-1.0,1.0)
    if dAbs(tip-512.0) > 0.1 {
        c.drawLine(x1:512.0,y1:331.0,x2:tip,y2:331.0,color:gc,width:4.5)
    }
    c.drawRadialGlow(cx:tip,cy:331.0,radius:8.0,innerColor:withAlpha(gc,0.78),outerColor:withAlpha(gc,0.0))
    c.fillCircle(cx:tip,cy:331.0,radius:3.0,color:wlWhite)
    wlLabel(c,"纵向",469.0,310.0,compact ? 21.0 : 17.0,wlWhite)
    wlLabel(c,fmtSigned2(g),522.0,310.0,compact ? 25.0 : 23.0,gc)
    wlLabel(c,"G",566.0,310.0,compact ? 21.0 : 17.0,wlGold)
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
private func wlNotice(_ c: DashCanvas, _ s: TelemetrySnapshot, _ active: Bool, _ docked: Bool) {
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
            if docked {
                wlLabel(c,"峰值  "+peak+" kW",411.0,368.0,20.5,wlWhite)
                wlBox(c,510.0,356.0,1.45,24.0,withAlpha(wlGold,0.75))
                wlLabel(c,"电耗  "+used+" Wh",611.0,368.0,size+3.0,wlJade)
            } else {
            wlLabel(c,"峰值  "+peak+" kW",390.0,368.0,17.0,wlWhite)
            wlBox(c,462.0,359.0,1.3,18.0,withAlpha(wlGold,0.70))
            wlLabel(c,"电耗  "+used+" Wh",541.0,368.0,size,wlJade)
            wlBox(c,620.0,359.0,1.3,18.0,withAlpha(wlGold,0.70))
            wlLabel(c,snapshotClockText(s),670.0,368.0,20.0,wlGold)
            }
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
    if s.vehicleRangeKm != nil && (!wlPreferAh || s.vehicleBatteryPercent == nil) {
        wlMetric(c,220.0,"续航",range,"km")
    } else if s.vehicleBatteryPercent != nil {
        wlMetric(c,220.0,"估余容量",fmt1(wlAh*f),"Ah")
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
private func wlBasin(_ c: DashCanvas, _ inset: Bool, _ t: Double, _ dt: Double, _ fresh: Bool, _ live: Bool, _ quiet: Bool, _ watts: Double) {
    let memo = wlMemory
    let a = t*0.05235987755983
    let calm = quiet ? 0.60 : 1.0
    let regen = live && watts < 0.0
    let load = live ? dClamp(dAbs(watts)/(regen ? dMax(1.0,wlRecoverKW*1000.0) : wlKWMax*1000.0),0.0,1.0) : 0.0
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
    c.drawImage(name:"riverSky",cx:512.0,cy:inset ? 220.0 : 251.0,width:1024.0,height:inset ? 580.0 : 550.0)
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
        wlBox(c,0.0,-70.0,1024.0,580.0,rgba(1.0,17.0,20.0,0.15))
    }
    c.restore()
}
// Scene time is integrated independently from page selection.
private func wlScene(_ c: DashCanvas, _ inset: Bool, _ dt: Double, _ fresh: Bool, _ v: Double, _ target: Int, _ live: Bool, _ quiet: Bool, _ watts: Double) {
    let memo = wlMemory
    var t = memo.rheoSliderPos
    var rate = memo.powerDialGSmooth
    let pace = quiet ? 0.65 : 0.78 + 0.67*dClamp(v/dMax(15.0,wlVMax*0.75),0.0,1.0)
    if fresh {
        t = 0.0
        rate = pace
    } else {
        rate = dLerp(rate,pace,1.0-dExp(-dt/0.45))
        t = dRem(t+dt*rate,120.0)
    }
    memo.rheoSliderPos = t
    memo.powerDialGSmooth = rate
    wlBasin(c,inset,t,dt,fresh,live,quiet,watts)
    wlLeaf(c,t,1.0,51.0,1.0,22.0)
    wlLeaf(c,t,1.0,225.0,4.6,17.0)
    wlLeaf(c,t,1.0,84.0,6.8,14.0)
    wlLeaf(c,t,-1.0,62.0,3.0,19.0)
    wlLeaf(c,t,-1.0,211.0,1.9,15.0)
    wlLeaf(c,t,-1.0,105.0,6.3,17.0)
    c.drawImage(name:"plinth",cx:512.0,cy:365.0,width:1024.0,height:50.0)
    wlCrossfade(c,dt,fresh,target)
}
private func wlFace(_ c: DashCanvas, _ s: TelemetrySnapshot, _ compact: Bool) {
    c.drawImage(name:"powerface",cx:512.0,cy:240.0,width:1024.0,height:480.0)
    wlScale(c,s,compact)
}
// The native card occupies the top corner. Keep all primary readings inside
// the adjacent rectangle. Its lower edge is the origin for the compass dock.
private func wlCell(_ c: DashCanvas, _ x: Double, _ title: String, _ text: String, _ unit: String, _ color: DashColor) {
    let size = dMin(34.0,216.0/dMax(1.0,toDouble(strLen(text))))
    wlLabel(c,title,x,19.0,21.0,wlDim)
    wlLabel(c,text,x,55.0,size,color)
    wlLabel(c,unit,x,88.0,19.5,wlGold)
}
private func wlSixCells(_ c: DashCanvas, _ s: TelemetrySnapshot, _ low: Bool) {
    wlBox(c,0.0,0.0,1024.0,108.0,rgba(5.0,27.0,30.0))
    wlBox(c,0.0,0.0,1024.0,1.6,withAlpha(wlGold,0.84))
    for j in 1...5 {
        wlBox(c,toDouble(j)*1024.0/6.0,11.0,1.25,86.0,withAlpha(wlGold,0.34))
    }
    var percent = "—"
    var title = "车电"
    if let b = s.vehicleBatteryPercent {
        percent = fmt0(toDouble(b))
        if s.batteryIsEstimated { title = "估算电量" }
        if low { title = "低电量" }
    } else if s.batteryLevel >= 0.0 {
        percent = fmt0(s.batteryLevel*100.0)
        title = "手机电量"
    }
    wlCell(c,85.0,title,percent,"%",low ? wlRed : wlJade)
    if let b = s.vehicleBatteryPercent {
        if wlPreferAh || s.vehicleRangeKm == nil {
            wlCell(c,256.0,"估余容量",fmt1(wlAh*toDouble(b)/100.0),"Ah",wlWhite)
        } else {
            wlCell(c,256.0,"续航",fmt0(s.vehicleRangeKm ?? 0.0),"km",wlWhite)
        }
    } else if let range = s.vehicleRangeKm {
        wlCell(c,256.0,"续航",fmt0(range),"km",wlWhite)
    } else {
        let fix = s.hasGPSFix && s.gpsAccuracyMeters >= 0.0
        wlCell(c,256.0,"定位精度",fix ? fmt0(s.gpsAccuracyMeters) : "—","m",wlWhite)
    }
    if let v = s.vehicleBatteryVoltage {
        wlCell(c,427.0,"电池电压",fmt1(v),"V",wlWhite)
    } else {
        wlCell(c,427.0,"骑行时长",fmt0(s.tripDurationSec/60.0),"min",wlWhite)
    }
    wlCell(c,597.0,"本次里程",fmt1(s.tripDistanceKm),"km",wlWhite)
    wlCell(c,768.0,"均速",fmt1(s.avgSpeedKmh),"km/h",wlWhite)
    wlCell(c,939.0,"极速",fmt0(s.maxSpeedKmh),"km/h",wlWhite)
}
private func wlDock(_ c: DashCanvas, _ s: TelemetrySnapshot, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ dt: Double, _ fresh: Bool) {
    wlBox(c,x,y,w,h,rgba(7.0,38.0,42.0))
    wlBox(c,x,y,w,1.6,withAlpha(wlGold,0.78))
    wlBox(c,x,y,1.5,h,withAlpha(wlJade,0.5))
    let scale = dMin((h-10.0)/86.0,w/191.0)
    c.save()
    c.translate(dx:x+w*0.265-517.0*scale,dy:y+h*0.5-435.0*scale)
    c.scale(sx:scale,sy:scale)
    wlCompass(c,s,dt,fresh,0.0)
    c.restore()
    wlLabel(c,"时间",x+w*0.745,y+h*0.285,18.5,wlDim)
    wlLabel(c,snapshotClockText(s),x+w*0.745,y+h*0.635,30.0,wlGold)
}


public func drawWulingRiverTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey:"wuling_flex",canvas:canvas,state:reactiveFX,powerFX:powerFX,s:s)
    let now = ctx.now
    let memo = wlMemory
    let wlLast = memo.gPeakStamp
    var wlVelocity = memo.speedFrac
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
    memo.speedFrac = wlVelocity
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
    // All geometry below uses the host's logical safe area, including the
    // ZEEHO 848x432 projection window and the phone's rounded edges.
    let screen = ctx.screen
    var sw = screen.width-screen.leftInset-screen.rightInset
    let sh = screen.height-screen.topInset-screen.bottomInset
    var left = screen.leftInset
    var wing = 0.0
    var dockY = 0.0
    var onLeft = false
    if let card = screen.floatingKeepout {
        onLeft = card.midX < screen.width*0.5
        let blocked = onLeft ? card.maxX-left : sw-(card.minX-left)
        if card.minY <= screen.topInset+10.0 && card.maxY < screen.topInset+sh*0.62 {
            wing = blocked+2.0
            dockY = card.maxY-screen.topInset+1.0
        } else {
            sw = sw-blocked-2.0
            if onLeft { left = card.maxX+2.0 }
        }
    }
    canvas.clipRect(rect:DashRect(x:left,y:screen.topInset,width:sw,height:sh))
    if wing > 0.0 {
        let k = sw/1024.0
        let H = sh/k
        let W = wing/k
        let split = 1024.0-W
        let row = H-108.0
        let chartH = row-55.0
        let x0 = onLeft ? W : 0.0
        let scale = split/1024.0
        let dialScale = dMin(scale*1.16,chartH/350.0)
        let compact = screen.width < 600.0
        canvas.translate(dx:left,dy:screen.topInset)
        canvas.scale(sx:k,sy:k)
        canvas.save()
        canvas.clipRect(rect:DashRect(x:x0,y:0.0,width:split,height:chartH))
        let rise = (chartH-390.0*scale)*0.5
        wlBox(canvas,x0,0.0,split,chartH,rgba(5.0,31.0,41.0))
        canvas.save()
        canvas.translate(dx:x0,dy:rise)
        canvas.scale(sx:scale,sy:scale)
        wlScene(canvas,wing > 0.0,dt,fresh,wlVelocity,wlArt,live,nav || low || !valid,watts)
        canvas.restore()
        canvas.translate(dx:x0+split*0.5-512.0*dialScale,dy:chartH*0.5-183.0*dialScale)
        canvas.scale(sx:dialScale,sy:dialScale)
        wlFace(canvas,s,compact)
        wlBikeStatus(canvas,s,low)
        wlGauges(canvas,s,now,valid,wlVelocity,wlWatts,compact)
        canvas.restore()
        let dock = dockY/k
        wlDock(canvas,s,onLeft ? 0.0 : split,dock,W,chartH-dock,dt,fresh)
        wlBox(canvas,0.0,chartH,1024.0,55.0,rgba(8.0,45.0,47.0))
        canvas.save()
        let ns = nav ? 1.31 : 1.33
        canvas.translate(dx:512.0-512.0*ns,dy:chartH+27.0-368.0*ns)
        canvas.scale(sx:ns,sy:ns)
        wlNotice(canvas,s,nav,true)
        canvas.restore()
        canvas.translate(dx:0.0,dy:row)
        wlSixCells(canvas,s,low)
    } else {
        let fit = dMin(sw/1024.0,sh/480.0)
        let extra = dClamp(sh/fit-480.0,0.0,110.0)
        let ox = left + (sw-1024.0*fit)*0.5
        let oy = screen.topInset + (sh-(480.0+extra)*fit)*0.5
        canvas.translate(dx:ox,dy:oy)
        canvas.scale(sx:fit,sy:fit)
        canvas.clipRect(rect:DashRect(x:0.0,y:0.0,width:1024.0,height:480.0+extra))
        canvas.save()
        canvas.translate(dx:0.0,dy:extra*0.20)
        wlScene(canvas,wing > 0.0,dt,fresh,wlVelocity,wlArt,live,nav || low || !valid,watts)
        wlFace(canvas,s,false)
        wlBikeStatus(canvas,s,low)
        wlGauges(canvas,s,now,valid,wlVelocity,wlWatts,false)
        canvas.restore()
        canvas.save()
        canvas.translate(dx:0.0,dy:extra*0.45)
        wlNotice(canvas,s,nav,false)
        canvas.restore()
        let top = 390.0+extra*0.52
        let height = 90.0+extra*0.48
        canvas.drawImage(name:"bank",cx:512.0,cy:top+height*0.5,width:1024.0,height:height)
        canvas.translate(dx:0.0,dy:extra*0.76)
        wlFooter(canvas,s,low)
        wlCompass(canvas,s,dt,fresh,dMin(55.0,extra))
    }
    canvas.restore()
}

