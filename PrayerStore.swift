import Foundation
import CoreLocation
import UserNotifications

final class PrayerStore: ObservableObject {
    @Published var coordinate = CLLocationCoordinate2D(latitude: 21.4225, longitude: 39.8262)
    @Published var method: CalcMethod { didSet { save(); scheduleNotifications() } }
    @Published var madhab: Madhab { didSet { save(); scheduleNotifications() } }
    @Published var notificationsOn: Bool { didSet { save(); scheduleNotifications() } }

    private let d = UserDefaults.standard

    init() {
        method = CalcMethod(rawValue: d.string(forKey: "method") ?? "") ?? .ummAlQura
        madhab = Madhab(rawValue: d.string(forKey: "madhab") ?? "") ?? .shafii
        notificationsOn = d.object(forKey: "notif") as? Bool ?? true
    }

    private func save() {
        d.set(method.rawValue, forKey: "method")
        d.set(madhab.rawValue, forKey: "madhab")
        d.set(notificationsOn, forKey: "notif")
    }

    func times(for date: Date) -> PrayerTimesDay {
        PrayerCalculator.compute(date: date, lat: coordinate.latitude, lng: coordinate.longitude,
                                 method: method, madhab: madhab)
    }

    func next(after now: Date) -> (Prayer, Date) {
        let today = times(for: now)
        for p in Prayer.allCases where p.isObligatory {
            if let t = today.times[p], t > now { return (p, t) }
        }
        let tomorrow = times(for: Calendar.current.date(byAdding: .day, value: 1, to: now)!)
        return (.fajr, tomorrow.times[.fajr] ?? now.addingTimeInterval(3600))
    }

    func scheduleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard notificationsOn else { return }
        center.requestAuthorization(options: [.alert, .sound]) { [weak self] ok, _ in
            guard ok, let self = self else { return }
            let now = Date()
            for offset in 0..<7 {
                guard let day = Calendar.current.date(byAdding: .day, value: offset, to: now) else { continue }
                let t = self.times(for: day)
                for p in Prayer.allCases where p.isObligatory {
                    guard let when = t.times[p], when > now else { continue }
                    let content = UNMutableNotificationContent()
                    content.title = "حان الآن موعد صلاة \(p.title)"
                    content.body = "حيَّ على الصلاة"
                    content.sound = .default
                    let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: when)
                    let trig = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                    center.add(UNNotificationRequest(identifier: "\(p.rawValue)-\(offset)", content: content, trigger: trig))
                }
            }
        }
    }
}
