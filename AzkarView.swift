import SwiftUI

struct Dhikr: Identifiable {
    let id = UUID()
    let text: String
    let count: Int
}
struct DhikrGroup: Identifiable {
    let id = UUID()
    let title: String
    let items: [Dhikr]
}

let azkarData: [DhikrGroup] = [
    DhikrGroup(title: "أذكار الصباح والمساء", items: [
        Dhikr(text: "حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ", count: 7),
        Dhikr(text: "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ", count: 3),
        Dhikr(text: "رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صلى الله عليه وسلم نَبِيًّا", count: 3),
        Dhikr(text: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ", count: 100),
        Dhikr(text: "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ", count: 3),
    ]),
    DhikrGroup(title: "أذكار بعد الصلاة", items: [
        Dhikr(text: "أَسْتَغْفِرُ اللَّهَ", count: 3),
        Dhikr(text: "سُبْحَانَ اللَّهِ", count: 33),
        Dhikr(text: "الْحَمْدُ لِلَّهِ", count: 33),
        Dhikr(text: "اللَّهُ أَكْبَرُ", count: 34),
        Dhikr(text: "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ", count: 1),
    ]),
    DhikrGroup(title: "أذكار النوم", items: [
        Dhikr(text: "بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا", count: 1),
        Dhikr(text: "سُبْحَانَ اللَّهِ (33) وَالْحَمْدُ لِلَّهِ (33) وَاللَّهُ أَكْبَرُ (34)", count: 1),
    ]),
    DhikrGroup(title: "أذكار عامة", items: [
        Dhikr(text: "أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ", count: 100),
        Dhikr(text: "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ", count: 10),
        Dhikr(text: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ", count: 100),
    ]),
]

struct AzkarView: View {
    var body: some View {
        NavigationStack {
            List(azkarData) { g in
                NavigationLink(g.title) { GroupView(group: g) }.font(.title3).padding(.vertical, 6)
            }
            .navigationTitle("الأذكار")
        }
    }
}

struct GroupView: View {
    let group: DhikrGroup
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(group.items) { DhikrCard(item: $0) }
            }.padding().frame(maxWidth: 700).frame(maxWidth: .infinity)
        }
        .navigationTitle(group.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DhikrCard: View {
    let item: Dhikr
    @State private var remaining: Int
    init(item: Dhikr) { self.item = item; _remaining = State(initialValue: item.count) }

    var body: some View {
        Button {
            if remaining > 0 { remaining -= 1; UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        } label: {
            VStack(spacing: 12) {
                Text(item.text).font(.title3).lineSpacing(8).multilineTextAlignment(.center)
                Text(remaining == 0 ? "✓ تم" : "\(remaining) / \(item.count)")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(remaining == 0 ? .green : Theme.accent)
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity).padding(20)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: 18))
            .opacity(remaining == 0 ? 0.55 : 1)
        }
        .buttonStyle(.plain)
    }
}

struct TasbihView: View {
    @AppStorage("tasbih") private var count = 0
    var body: some View {
        VStack(spacing: 30) {
            Text("المسبحة").font(.largeTitle.bold())
            Button {
                count += 1
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } label: {
                Text("\(count)").font(.system(size: 80, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 260, height: 260)
                    .background(Circle().fill(LinearGradient(colors: [Theme.deep, Theme.accent], startPoint: .top, endPoint: .bottom)))
            }
            Button("تصفير", role: .destructive) { count = 0 }.buttonStyle(.bordered)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
