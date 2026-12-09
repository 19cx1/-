import SwiftUI

struct QiblaView: View {
    @EnvironmentObject var loc: LocationManager

    var body: some View {
        let bearing = PrayerCalculator.qiblaBearing(lat: loc.coordinate.latitude, lng: loc.coordinate.longitude)
        let heading = loc.heading ?? 0
        let rotation = bearing - heading
        let aligned = loc.heading != nil && abs(((rotation + 540).truncatingRemainder(dividingBy: 360)) - 180) < 4

        VStack(spacing: 28) {
            Text("اتجاه القبلة").font(.largeTitle.bold())
            ZStack {
                Circle().stroke(Theme.accent.opacity(0.3), lineWidth: 6)
                ForEach(0..<12) { i in
                    Rectangle().fill(.secondary).frame(width: 2, height: i % 3 == 0 ? 18 : 9)
                        .offset(y: -150).rotationEffect(.degrees(Double(i) * 30))
                }
                Text("N").font(.headline).offset(y: -118).rotationEffect(.degrees(-heading))
                    .rotationEffect(.degrees(heading))
                VStack(spacing: 0) {
                    Image(systemName: "triangle.fill").font(.system(size: 34))
                    Rectangle().frame(width: 6, height: 90)
                    Image(systemName: "building.columns.fill").font(.system(size: 28)).padding(.top, 6)
                }
                .foregroundStyle(aligned ? .green : Theme.accent)
                .offset(y: -10)
                .rotationEffect(.degrees(rotation))
                .animation(.easeOut(duration: 0.2), value: rotation)
            }
            .frame(width: 320, height: 320)

            Text(String(format: "%.0f° من الشمال", bearing)).font(.title3.monospacedDigit())
            if loc.heading == nil {
                Text("البوصلة غير متاحة على هذا الجهاز. وجّه الجهاز نحو الشمال الحقيقي ثم اتجه بزاوية القبلة المعروضة.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal)
            } else if aligned {
                Label("أنت باتجاه القبلة", systemImage: "checkmark.circle.fill").foregroundStyle(.green).font(.title3)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
