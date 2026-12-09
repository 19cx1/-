import Foundation

enum CalcMethod: String, CaseIterable, Identifiable {
    case ummAlQura, mwl, egypt, karachi, isna
    var id: String { rawValue }
    var title: String {
        switch self {
        case .ummAlQura: return "أم القرى (مكة)"
        case .mwl: return "رابطة العالم الإسلامي"
        case .egypt: return "الهيئة المصرية العامة للمساحة"
        case .karachi: return "جامعة العلوم الإسلامية - كراتشي"
        case .isna: return "أمريكا الشمالية (ISNA)"
        }
    }
    var fajrAngle: Double {
        switch self {
        case .ummAlQura: return 18.5
        case .mwl: return 18
        case .egypt: return 19.5
        case .karachi: return 18
        case .isna: return 15
        }
    }
    var ishaAngle: Double {
        switch self {
        case .ummAlQura: return 0
        case .mwl: return 17
        case .egypt: return 17.5
        case .karachi: return 18
        case .isna: return 15
        }
    }
    /// أم القرى: العشاء بعد المغرب بـ 90 دقيقة
    var ishaMinutesAfterMaghrib: Double? { self == .ummAlQura ? 90 : nil }
}

enum Madhab: String, CaseIterable, Identifiable {
    case shafii, hanafi
    var id: String { rawValue }
    var title: String { self == .shafii ? "الجمهور (شافعي/مالكي/حنبلي)" : "حنفي" }
    var factor: Double { self == .shafii ? 1 : 2 }
}

enum Prayer: String, CaseIterable, Identifiable {
    case fajr, sunrise, dhuhr, asr, maghrib, isha
    var id: String { rawValue }
    var title: String {
        switch self {
        case .fajr: return "الفجر"
        case .sunrise: return "الشروق"
        case .dhuhr: return "الظهر"
        case .asr: return "العصر"
        case .maghrib: return "المغرب"
        case .isha: return "العشاء"
        }
    }
    var icon: String {
        switch self {
        case .fajr: return "sunrise.fill"
        case .sunrise: return "sun.horizon.fill"
        case .dhuhr: return "sun.max.fill"
        case .asr: return "sun.min.fill"
        case .maghrib: return "sunset.fill"
        case .isha: return "moon.stars.fill"
        }
    }
    var isObligatory: Bool { self != .sunrise }
}

struct PrayerTimesDay {
    let date: Date
    let times: [Prayer: Date]
}

struct PrayerCalculator {
    private static func rad(_ d: Double) -> Double { d * .pi / 180 }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func fixAngle(_ a: Double) -> Double { let r = a - 360 * floor(a / 360); return r }
    private static func fixHour(_ h: Double) -> Double { h - 24 * floor(h / 24) }

    private static func julian(_ y: Int, _ m: Int, _ d: Int) -> Double {
        var y = Double(y), m = Double(m)
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(y / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + Double(d) + b - 1524.5
    }

    private static func sunPosition(_ jd: Double) -> (decl: Double, eqt: Double) {
        let D = jd - 2451545.0
        let g = fixAngle(357.529 + 0.98560028 * D)
        let q = fixAngle(280.459 + 0.98564736 * D)
        let L = fixAngle(q + 1.915 * sin(rad(g)) + 0.020 * sin(rad(2 * g)))
        let e = 23.439 - 0.00000036 * D
        let RA = fixHour(deg(atan2(cos(rad(e)) * sin(rad(L)), cos(rad(L)))) / 15)
        let eqt = q / 15 - RA
        let decl = deg(asin(sin(rad(e)) * sin(rad(L))))
        return (decl, eqt)
    }

    static func compute(date: Date, lat: Double, lng: Double,
                        method: CalcMethod, madhab: Madhab) -> PrayerTimesDay {
        let cal = Calendar.current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let jd = julian(c.year!, c.month!, c.day!) - lng / (15 * 24)
        let startOfDay = cal.startOfDay(for: date)
        let tz = Double(TimeZone.current.secondsFromGMT(for: startOfDay.addingTimeInterval(43200))) / 3600

        func midDay(_ t: Double) -> Double { fixHour(12 - sunPosition(jd + t).eqt) }
        func angleTime(_ angle: Double, _ t: Double, ccw: Bool) -> Double {
            let decl = sunPosition(jd + t).decl
            let noon = midDay(t)
            let a = (-sin(rad(angle)) - sin(rad(decl)) * sin(rad(lat))) / (cos(rad(decl)) * cos(rad(lat)))
            let h = deg(acos(a)) / 15
            return noon + (ccw ? -h : h)
        }
        func asrTime(_ t: Double) -> Double {
            let decl = sunPosition(jd + t).decl
            let x = madhab.factor + tan(rad(abs(lat - decl)))
            let angle = -deg(atan(1 / x))
            return angleTime(angle, t, ccw: false)
        }

        var t: [Double] = [5, 6, 12, 13, 18, 18].map { $0 / 24 }
        var r = [Double](repeating: 0, count: 6)
        for _ in 0..<2 {
            r[0] = angleTime(method.fajrAngle, t[0], ccw: true)
            r[1] = angleTime(0.833, t[1], ccw: true)
            r[2] = midDay(t[2])
            r[3] = asrTime(t[3])
            r[4] = angleTime(0.833, t[4], ccw: false)
            if let m = method.ishaMinutesAfterMaghrib {
                r[5] = r[4] + m / 60
            } else {
                r[5] = angleTime(method.ishaAngle, t[5], ccw: false)
            }
            t = r.map { $0 / 24 }
        }
        let shift = tz - lng / 15
        let order: [Prayer] = [.fajr, .sunrise, .dhuhr, .asr, .maghrib, .isha]
        var out: [Prayer: Date] = [:]
        for (i, p) in order.enumerated() where !r[i].isNaN {
            var h = r[i] + shift
            if p == .dhuhr { h += 1.0 / 60 } // احتياط دقيقة بعد الزوال
            out[p] = startOfDay.addingTimeInterval(h * 3600)
        }
        return PrayerTimesDay(date: date, times: out)
    }

    /// اتجاه القبلة بالدرجات من الشمال الحقيقي
    static func qiblaBearing(lat: Double, lng: Double) -> Double {
        let kLat = rad(21.4225), kLng = rad(39.8262)
        let l1 = rad(lat), dL = kLng - rad(lng)
        let y = sin(dL)
        let x = cos(l1) * tan(kLat) - sin(l1) * cos(dL)
        return fixAngle(deg(atan2(y, x)))
    }
}
