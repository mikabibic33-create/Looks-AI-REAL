import SwiftUI
import UIKit

// MARK: - Progress tab

struct ProgressTabView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    private var week: [Double] { store.week { min(1, Double($0.quests) / 9) } }

    var body: some View {
        Screen {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("THIS WEEK · \(PlanDates.range(PlanDates.day(-6), PlanDates.day(0)).uppercased())")
                        .font(.inter(12, .semibold)).foregroundStyle(p.secondary)
                    Text("Progress").font(.screenTitle).foregroundStyle(p.text)
                }
                Spacer()
                StreakPill()
                AvatarLink()
            }
            .padding(.top, 8)

            Card {
                HStack(spacing: 18) {
                    ZStack {
                        Ring(progress: Double(store.weekQuests) / 63, size: 96, line: 10)
                        VStack(spacing: 0) {
                            Text("\(store.weekQuests)/63").font(.inter(20, .bold)).foregroundStyle(p.text)
                            Text("habits kept").font(.inter(9)).foregroundStyle(p.secondary)
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text("This week").font(.cardTitle).foregroundStyle(p.text)
                        WeekBars(values: week).frame(height: 70)
                    }
                }
            }
            .stagger(0)

            HStack(spacing: 8) {
                mini("\(store.weekMeals)", "meals logged")
                mini("\(store.lessonsDone.count)", "lessons")
                mini("\(store.weekQuests)", "quests")
            }
            .stagger(1)

            SectionHeader(title: "Wins this week")
            Card(padding: 0) {
                VStack(spacing: 0) {
                    let done = Array(store.today.quests.sorted().prefix(3))
                    if done.isEmpty {
                        Text("Tick a quest on Today and your wins show up here.")
                            .font(.inter(13)).foregroundStyle(p.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(14)
                    } else {
                        ForEach(done.indices, id: \.self) { i in
                            win(done[i], "Today")
                            if i < done.count - 1 { HairLine() }
                        }
                    }
                }
            }
            .stagger(2)

            NavigationLink(value: Route.checkIn) {
                Card(padding: 12, radius: 18) {
                    HStack(spacing: 12) {
                        FacePhoto(radius: 10).frame(width: 44, height: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sunday check-in photo").font(.inter(14, .semibold)).foregroundStyle(p.text)
                            Text("Same window, same angle. Only you see it.").font(.inter(11)).foregroundStyle(p.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(p.secondary)
                    }
                }
            }
            .buttonStyle(PressStyle())

            HStack {
                Text("Your week in 30 seconds").font(.section).foregroundStyle(p.text)
                Spacer()
                Text("Sunday").font(.small).foregroundStyle(p.secondary)
            }
            WeekRecap().stagger(3)

            HStack(spacing: 10) {
                NavigationLink(value: Route.progressPhotos) { MiniLink(icon: "photo.on.rectangle", title: "Your glow-up") }
                NavigationLink(value: Route.weeklyReport) { MiniLink(icon: "doc.text", title: "Week 1 report") }
            }
            .buttonStyle(PressStyle())
        }
    }

    private func mini(_ v: String, _ l: String) -> some View {
        Card(padding: 12, radius: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text(v).font(.inter(22, .bold)).foregroundStyle(p.text).contentTransition(.numericText())
                Text(l).font(.inter(10)).foregroundStyle(p.secondary)
            }
        }
    }

    private func win(_ t: String, _ d: String) -> some View {
        HStack(spacing: 10) {
            CheckCircle(done: true, size: 20)
            Text(t).font(.inter(13)).foregroundStyle(p.text)
            Spacer()
            Text(d).font(.inter(11)).foregroundStyle(p.secondary)
        }
        .padding(12)
    }
}

/// A grid of the week's moments that plays as a little slideshow when tapped.
struct WeekRecap: View {
    @State private var playing = false
    @State private var index = 0
    private let tiles = ["recap_oats", "recap_bowl", "recap_water", "recap_skin", "recap_salmon"]
    private let timer = Timer.publish(every: 1.2, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            if playing {
                PhotoTile(image: tiles[index], symbol: "sparkles", radius: 22)
                    .id(index)
                    .transition(.asymmetric(insertion: .scale(scale: 1.1).combined(with: .opacity), removal: .opacity))
                VStack {
                    HStack(spacing: 3) {
                        ForEach(tiles.indices, id: \.self) { i in
                            Capsule().fill(i <= index ? Color.white : .white.opacity(0.3)).frame(height: 3)
                        }
                    }
                    .padding(12)
                    Spacer()
                }
            } else {
                Grid(horizontalSpacing: 6, verticalSpacing: 6) {
                    GridRow {
                        PhotoTile(image: tiles[0], symbol: "sparkles", radius: 14)
                        PhotoTile(image: tiles[1], symbol: "sparkles", radius: 14)
                        PhotoTile(image: tiles[2], symbol: "drop", radius: 14)
                    }
                    GridRow {
                        PhotoTile(image: tiles[3], symbol: "sparkles", radius: 14)
                        PhotoTile(image: tiles[4], symbol: "fork.knife", radius: 14).gridCellColumns(2)
                    }
                }
                Image(systemName: "play.fill").font(.system(size: 20)).foregroundStyle(Color(hex: 0x1B2418))
                    .frame(width: 56, height: 56).background(Circle().fill(Color(hex: 0xC8EE7A)))
                    .shadow(radius: 10)
            }
        }
        .frame(height: 230)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { playing.toggle(); index = 0 }
            Haptics.tap()
        }
        .onReceive(timer) { _ in
            guard playing else { return }
            withAnimation(.easeInOut(duration: 0.5)) {
                if index < tiles.count - 1 { index += 1 } else { playing = false; index = 0 }
            }
        }
    }
}

// MARK: - Progress photos

struct ProgressPhotosView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var tab = "Photos"
    @State private var selected = 2

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("YOUR PHOTOS").font(.inter(12, .semibold)).foregroundStyle(p.secondary)
                Spacer()
                ShareLink(item: "My Looks AI glow-up") {
                    Image(systemName: "square.and.arrow.up").foregroundStyle(p.text).frame(width: 36, height: 36).background(Circle().fill(p.card))
                }
            }
            .padding(.top, 6)
            Text("Your glow-up").font(.screenTitle).foregroundStyle(p.text)
            SegmentedPills(options: ["This week", "Glow-up", "Photos"], selection: $tab)

            if tab == "Photos" {
                let items = photoItems
                HStack { Text("Front").font(.cardTitle).foregroundStyle(p.text); Spacer(); Text(items.count == 1 ? "1 photo" : "\(items.count) photos").font(.small).foregroundStyle(p.secondary) }
                HStack(spacing: 8) {
                    PhotoThumb(item: items[0], radius: 16).frame(height: 180)
                    if items.count > 1 {
                        PhotoThumb(item: items[min(selected, items.count - 1)], radius: 16).frame(height: 180)
                            .id(selected)
                            .transition(.opacity)
                    } else {
                        RoundedRectangle(cornerRadius: 16, style: .continuous).fill(p.card)
                            .overlay(
                                VStack(spacing: 6) {
                                    Image(systemName: "camera").foregroundStyle(p.secondary)
                                    Text("Your first Sunday photo goes here").font(.inter(11)).foregroundStyle(p.secondary)
                                        .multilineTextAlignment(.center)
                                }.padding(12)
                            )
                            .frame(height: 180)
                    }
                }
                if items.count > 1 {
                    NavigationLink(value: Route.compare) {
                        Label("Compare two dates", systemImage: "rectangle.split.2x1").font(.inter(14, .semibold)).foregroundStyle(p.text)
                            .frame(maxWidth: .infinity).frame(height: 48).background(Capsule().fill(p.card))
                    }
                    .buttonStyle(PressStyle())
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(items.indices, id: \.self) { i in
                                Button { withAnimation(.easeInOut) { selected = i } } label: {
                                    ZStack(alignment: .bottomLeading) {
                                        PhotoThumb(item: items[i], radius: 14).frame(width: 104, height: 120)
                                        VStack(alignment: .leading, spacing: 0) {
                                            Text(items[i].label).font(.inter(11, .semibold))
                                            Text(items[i].date).font(.inter(9))
                                        }
                                        .foregroundStyle(.white).padding(8)
                                    }
                                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(selected == i ? p.accent : .clear, lineWidth: 3))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                Card(padding: 12, radius: 18) {
                    HStack {
                        Image(systemName: "camera.fill").foregroundStyle(p.accentText)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Sunday photo is due").font(.inter(14, .semibold)).foregroundStyle(p.text)
                            Text("Same spot, same light.").font(.inter(11)).foregroundStyle(p.secondary)
                        }
                        Spacer()
                        NavigationLink(value: Route.checkIn) {
                            Label("Take", systemImage: "camera.fill").font(.inter(12, .semibold)).foregroundStyle(p.onAccent)
                                .padding(.horizontal, 12).frame(height: 32).background(Capsule().fill(p.accent))
                        }
                    }
                }
                Label("Only you can see these. Nothing is posted.", systemImage: "lock").font(.inter(11)).foregroundStyle(p.secondary)
                    .frame(maxWidth: .infinity)
            } else if tab == "Glow-up" {
                BeforeAfterBox().frame(height: 420)
            } else {
                WeeklySummaryCard()
            }
        }
    }
}

struct PhotoItem {
    let label: String
    let date: String
    let image: UIImage?
    var after = false
}

extension ProgressPhotosView {
    /// Day one plus every Sunday photo saved on this phone. Screenshots use a sample set.
    var photoItems: [PhotoItem] {
        if Shot.active {
            return [PhotoItem(label: "Week 0", date: PlanDates.short(PlanDates.day(-42)), image: nil),
                    PhotoItem(label: "Week 3", date: PlanDates.short(PlanDates.day(-21)), image: nil),
                    PhotoItem(label: "Week 6", date: PlanDates.short(PlanDates.day(0)), image: nil, after: true)]
        }
        let weekly = PhotoVault.weekly()
        return [PhotoItem(label: "Day one", date: "", image: PhotoVault.load())]
            + weekly.enumerated().map { PhotoItem(label: "Week \($0.offset + 1)", date: PlanDates.short($0.element.0), image: $0.element.1) }
    }
}

struct PhotoThumb: View {
    let item: PhotoItem
    var radius: CGFloat = 14
    var body: some View {
        if let img = item.image {
            Color.clear.overlay { Image(uiImage: img).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        } else {
            FacePhoto(radius: radius, after: item.after)
        }
    }
}

struct WeeklySummaryCard: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text("This week").font(.cardTitle).foregroundStyle(p.text)
                WeekBars(values: store.week { min(1, Double($0.quests) / 9) }).frame(height: 100)
                Text(WeekText.summary(store)).font(.inter(13)).foregroundStyle(p.secondary)
            }
        }
    }
}

// MARK: - Weekly report

enum WeekText {
    static func best(_ store: AppStore) -> String {
        ["Body", "Skin", "Confidence"].max { store.weekDays(area: $0) < store.weekDays(area: $1) } ?? "Body"
    }
    static func summary(_ store: AppStore) -> String {
        if store.weekQuests == 0 { return "Tick your first quest and your week fills in here." }
        return "You kept \(store.weekQuests) of 63 habits. \(best(store)) was your best area this week."
    }
}

struct WeeklyReportView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var planned = false

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            Eyebrow(text: "\(PlanDates.weekdayLong(PlanDates.day(0))), \(PlanDates.short(PlanDates.day(0))) · Week 1 done")
            Text("Week 1 report").font(.screenTitle).foregroundStyle(p.text)
            Card {
                HStack(spacing: 14) {
                    ZStack {
                        Ring(progress: Double(store.weekQuests) / 63, size: 70, line: 8)
                        Text("\(Int((Double(store.weekQuests) / 63 * 100).rounded()))%").font(.inter(16, .bold)).foregroundStyle(p.text)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Habits kept").font(.inter(15, .semibold)).foregroundStyle(p.text)
                        Text("\(WeekText.best(store)) was your best area").font(.inter(11)).foregroundStyle(p.secondary)
                        Pill(text: "+\(store.weekXP) XP", icon: "bolt.fill")
                    }
                    Spacer()
                    PhotoTile(image: "habit_sleep", symbol: "bed.double", radius: 12).frame(width: 60, height: 60)
                }
            }
            Text(WeekText.summary(store)).font(.inter(13)).foregroundStyle(p.secondary)
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                area("Skin", "\(store.weekDays(area: "Skin")) of 7 days", Double(store.weekDays(area: "Skin")) / 7, "habit_skin", "drop", 0)
                area("Body and posture", "\(store.weekDays(area: "Body")) of 7 days", Double(store.weekDays(area: "Body")) / 7, "win_posture", "figure.stand", 1)
                area("Confidence", "\(store.weekDays(area: "Confidence")) of 7 days", Double(store.weekDays(area: "Confidence")) / 7, "habit_sleep", "sparkles", 2)
                area("Food", "\(store.weekMeals) meals logged", min(1, Double(store.weekMeals) / 21), "habit_food", "fork.knife", 3)
            }
            Text("Next week").font(.cardTitle).foregroundStyle(p.text)
            VStack(alignment: .leading, spacing: 6) {
                Eyebrow(text: "Week 2 · Skin routine")
                Text("Add a 2-minute night routine").font(.inter(15, .semibold)).foregroundStyle(p.text)
                Label("One new habit next week. You can swap it for another.", systemImage: "sparkle")
                    .font(.inter(11)).foregroundStyle(p.secondary)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(p.chip))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(p.accent.opacity(0.6), lineWidth: 1))
            PrimaryButton(title: planned ? "Week 2 is set" : "Plan week 2", icon: planned ? "checkmark" : "arrow.right", style: .lime) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { planned = true }
                Haptics.success()
            }
        }
    }

    private func area(_ t: String, _ s: String, _ v: Double, _ img: String, _ sym: String, _ i: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            PhotoTile(image: img, symbol: sym, radius: 12).frame(height: 80)
            Text(t).font(.inter(14, .semibold)).foregroundStyle(p.text)
            Text(s).font(.inter(11)).foregroundStyle(p.secondary)
            Bar(progress: v)
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 16).fill(p.card))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(p.cardStroke, lineWidth: 1))
        .stagger(i)
    }
}

// MARK: - Compare two dates

struct CompareDatesView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var a = 0
    @State private var b = 2
    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Compare").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            BeforeAfterBox().frame(height: 440)
            HStack(spacing: 10) {
                picker("From", $a)
                picker("To", $b)
            }
            InlineNote(icon: "lock", text: "Your photos stay on this phone. Looks AI never scores faces.")
        }
    }

    private func picker(_ l: String, _ v: Binding<Int>) -> some View {
        Menu {
            ForEach(0..<3, id: \.self) { i in Button("Week \(i * 3) · \(PlanDates.short(PlanDates.day(i * 21)))") { v.wrappedValue = i } }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(l).font(.inter(11)).foregroundStyle(p.secondary)
                Text("Week \(v.wrappedValue * 3)").font(.inter(15, .semibold)).foregroundStyle(p.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(p.card))
        }
    }
}

/// The draggable before-and-after slider with its own state.
struct BeforeAfterBox: View {
    @State private var split: CGFloat = 0.5
    var body: some View {
        GeometryReader { g in
            BeforeAfter(split: $split, height: g.size.height)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.1).delay(0.3)) { split = 0.25 }
            withAnimation(.easeInOut(duration: 1.1).delay(1.4)) { split = 0.5 }
        }
    }
}
