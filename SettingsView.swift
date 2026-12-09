import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: PrayerStore
    @EnvironmentObject var loc: LocationManager

    var body: some View {
        NavigationStack {
            Form {
                Section("طريقة الحساب") {
                    Picker("الطريقة", selection: $store.method) {
                        ForEach(CalcMethod.allCases) { Text($0.title).tag($0) }
                    }
                    Picker("المذهب (العصر)", selection: $store.madhab) {
                        ForEach(Madhab.allCases) { Text($0.title).tag($0) }
                    }
                }
                Section("التنبيهات") {
                    Toggle("تنبيه عند دخول وقت الصلاة", isOn: $store.notificationsOn)
                }
                Section("الموقع") {
                    LabeledContent("المدينة", value: loc.placeName)
                    LabeledContent("خط العرض", value: String(format: "%.4f", loc.coordinate.latitude))
                    LabeledContent("خط الطول", value: String(format: "%.4f", loc.coordinate.longitude))
                    Button("تحديث الموقع") { loc.start() }
                }
                Section {
                    Text("تُحسب المواقيت محلياً على الجهاز دون أي اتصال بالإنترنت، ولا يُرسَل موقعك لأي جهة.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("الإعدادات")
        }
    }
}
