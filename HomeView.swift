import SwiftUI

struct HomeView: View {
    @EnvironmentObject var store: PrayerStore
    @EnvironmentObject var loc: LocationManager

    private static let timeFmt: DateFormatter = {
        let f = DateFormatter(); f.locale = Locale(identifier: "ar"); f.dateFormat = "h:mm a"; return f
    }()
    private static let hijriFmt: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .islamicUmmAlQura)
        f.locale = Locale(identifier: "ar")
        f.dateFormat = "EEEE d MMMM yyyy هـ"
        return f
    }()

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { ctx in
            let now = ctx.date
            let (nextP, nextT) = store.next(after: now)
            let today = store.times(for: now)
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text(Self.hijriFmt.string(from: now)).font(.headline)
                        Label(loc.placeName, systemImage: "mappin.and.ellipse")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    nextCard(nextP, nextT, now)
                    VStack(spacing: 0) {
                        ForEach(Prayer.allCases) { p in
                            row(p, today.times[p], isNext: p == nextP && nextT.timeIntervalSince(now) < 86400)
                            if p != .isha { Divider() }
                        }
                    }
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 18))
                }
                .padding()
                .frame(maxWidth: 700)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func nextCard(_ p: Prayer, _ t: Date, _ now: Date) -> some View {
        let s = max(0, Int(t.timeIntervalSince(now)))
        let txt = String(format: "%02d:%02d:%02d", s / 3600, (s % 3600) / 60, s % 60)
        return VStack(spacing: 8) {
            Text("الصلاة القادمة").font(.subheadline).opacity(0.8)
            Text(p.title).font(.system(size: 44, weight: .bold))
            Text(txt).font(.system(size: 38, weight: .semibold, design: .monospaced))
            Text(Self.timeFmt.string(from: t)).font(.title3).opacity(0.85)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity).padding(.vertical, 28)
        .background(LinearGradient(colors: [Theme.deep, Theme.accent], startPoint: .topLeading, endPoint: .bottomTrailing),
                    in: RoundedRectangle(cornerRadius: 24))
    }

    private func row(_ p: Prayer, _ t: Date?, isNext: Bool) -> some View {
        HStack {
            Image(systemName: p.icon).frame(width: 32).foregroundStyle(Theme.accent)
            Text(p.title).font(.title3)
            Spacer()
            Text(t.map { Self.timeFmt.string(from: $0) } ?? "—").font(.title3.monospacedDigit())
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .background(isNext ? Theme.accent.opacity(0.15) : .clear)
        .fontWeight(isNext ? .bold : .regular)
    }
}
