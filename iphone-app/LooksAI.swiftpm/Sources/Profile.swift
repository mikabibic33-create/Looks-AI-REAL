import SwiftUI

// MARK: - Profile

struct ProfileView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Profile").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                NavigationLink(value: Route.settings) {
                    Image(systemName: "gearshape.fill").font(.system(size: 15)).foregroundStyle(p.text)
                        .frame(width: 36, height: 36).background(Circle().fill(p.card))
                }
            }
            .padding(.top, 6)

            VStack(spacing: 8) {
                FacePhoto(radius: 50).frame(width: 96, height: 96).clipShape(Circle())
                    .overlay(Circle().stroke(p.accent, lineWidth: 3))
                Text(store.profile.name).font(.inter(26, .bold)).foregroundStyle(p.text)
                Label("Level \(store.level) · Glow Starter", systemImage: "rosette")
                    .font(.inter(12, .semibold)).foregroundStyle(p.text)
                    .padding(.horizontal, 12).frame(height: 28).background(Capsule().fill(p.card))
            }
            .frame(maxWidth: .infinity)
            .stagger(0)

            HStack(spacing: 8) {
                stat("flame.fill", "Day streak", "\(store.streak)")
                stat("bolt.fill", "Total XP", "\(store.xp)")
                stat("book.fill", "Lessons", "\(store.lessonsDone.count)")
            }
            .stagger(1)

            Card(padding: 14, radius: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Next: Level \(store.level + 1)").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        Spacer()
                        Text("\(store.xp % 50) of 50 XP").font(.inter(12)).foregroundStyle(p.secondary)
                    }
                    Bar(progress: Double(store.xp % 50) / 50)
                }
            }
            .stagger(2)

            Card(padding: 0) {
                VStack(spacing: 0) {
                    link(.planBilling, "crown.fill", "Plan and billing", store.profile.plan == .none ? "Free" : "Free trial")
                    HairLine()
                    link(.notifications, "bell.fill", "Notifications", nil)
                    HairLine()
                    link(.gloSettings, "sparkle", store.profile.companion, store.profile.companionStyle)
                    HairLine()
                    link(.yourPlan, "calendar", "Your week", nil)
                }
            }
            .stagger(3)

            Card(padding: 0) {
                VStack(spacing: 0) {
                    link(.nutritionSettings, "fork.knife", "Food targets", "\(store.calorieTarget.formatted()) kcal")
                    HairLine()
                    link(.checkIn, "camera.fill", "Sunday check-in", nil)
                    HairLine()
                    link(.alarm, "alarm.fill", "Morning alarm", "6:45 AM")
                    HairLine()
                    link(.widgets, "square.grid.2x2.fill", "Widgets", nil)
                    HairLine()
                    link(.settings, "lock.fill", "Privacy", nil)
                }
            }
            .stagger(4)
        }
    }

    private func stat(_ icon: String, _ l: String, _ v: String) -> some View {
        Card(padding: 12, radius: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Label(l, systemImage: icon).font(.inter(10)).foregroundStyle(p.secondary)
                Text(v).font(.inter(22, .bold)).foregroundStyle(p.text).contentTransition(.numericText())
            }
        }
    }

    private func link(_ r: Route, _ icon: String, _ t: String, _ v: String?) -> some View {
        NavigationLink(value: r) {
            RowItem(icon: icon, title: t, value: v).padding(.horizontal, 14).padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings (rename and reset now live here as rows)

struct SettingsView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false
    @State private var renaming = false
    @State private var newName = ""
    @FocusState private var nameFocus: Bool

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Settings").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)

            Card(padding: 14, radius: 18) {
                HStack(spacing: 12) {
                    FacePhoto(radius: 20).frame(width: 40, height: 40).clipShape(Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your progress is saved on this phone only.").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        Text("No account, no cloud copy.").font(.inter(11)).foregroundStyle(p.secondary)
                    }
                    Spacer()
                    Image(systemName: "lock.fill").foregroundStyle(p.accentText)
                }
            }

            Eyebrow(text: "Look", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ForEach(LookTheme.allCases) { t in
                        Button {
                            withAnimation(.easeInOut(duration: 0.5)) { store.profile.theme = t }
                            Haptics.tap()
                        } label: {
                            HStack(spacing: 12) {
                                ThemeSwatch(theme: t)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(t.title).font(.inter(14, .semibold)).foregroundStyle(p.text)
                                    Text(t.subtitle).font(.inter(11)).foregroundStyle(p.secondary)
                                }
                                Spacer()
                                if store.profile.theme == t {
                                    Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(p.accentText)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .padding(12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if t != LookTheme.allCases.last { HairLine() }
                    }
                }
            }

            Eyebrow(text: "Your companion", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    // Rename, as a row (used to be its own screen)
                    VStack(alignment: .leading, spacing: 10) {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                renaming.toggle(); newName = store.profile.companion
                            }
                            nameFocus = renaming
                        } label: {
                            RowItem(icon: "pencil", title: "Rename \(store.profile.companion)", value: renaming ? nil : store.profile.companion, chevron: !renaming)
                        }
                        .buttonStyle(.plain)
                        if renaming {
                            TextField("Name", text: $newName)
                                .font(.inter(17, .semibold)).focused($nameFocus)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 12).stroke(p.accent, lineWidth: 1.5))
                                .onChange(of: newName) { _, v in if v.count > 12 { newName = String(v.prefix(12)) } }
                            HStack(spacing: 6) {
                                ForEach(["Glo", "Nova", "Orbit", "Max", "Sunny"], id: \.self) { n in
                                    Button { newName = n; Haptics.tap() } label: { Chip(text: n, selected: newName == n) }
                                        .buttonStyle(.plain)
                                }
                            }
                            Text("Up to 12 letters. Kind names only.").font(.inter(11)).foregroundStyle(p.secondary)
                            PrimaryButton(title: "Save name", icon: nil, style: .lime) {
                                let n = newName.trimmingCharacters(in: .whitespaces)
                                if !n.isEmpty { store.profile.companion = n }
                                withAnimation(.spring(response: 0.35)) { renaming = false }
                                Haptics.success()
                            }
                        }
                    }
                    .padding(12)
                    HairLine()
                    NavigationLink(value: Route.gloSettings) {
                        RowItem(icon: "sparkle", title: "\(store.profile.companion) settings", value: store.profile.companionStyle)
                            .padding(12)
                    }
                    .buttonStyle(.plain)
                }
            }

            Eyebrow(text: "Your day", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    Button {
                        withAnimation {
                            store.today.quests = []; store.today.meals = []
                            store.today.caloriesEaten = 0; store.today.proteinG = 0
                        }
                        Haptics.tap()
                    } label: {
                        RowItem(icon: "arrow.uturn.backward", title: "Untick today's quests and meals", chevron: false).padding(12)
                    }
                    .buttonStyle(.plain)
                    HairLine()
                    // Reset, as a row with a confirmation (used to be its own screen)
                    Button { confirmReset = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "trash").font(.system(size: 15, weight: .semibold)).foregroundStyle(Color(hex: 0xE5484D))
                                .frame(width: 34, height: 34).background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0xE5484D).opacity(0.12)))
                            Text("Reset all progress").font(.row).foregroundStyle(Color(hex: 0xE5484D))
                            Spacer()
                        }
                        .padding(12)
                    }
                    .buttonStyle(.plain)
                }
            }

            Eyebrow(text: "How Looks AI works", color: p.secondary)
            Card(padding: 14, radius: 18) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "heart.fill").foregroundStyle(p.accentText)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No face scores or grades, ever.").font(.inter(13, .semibold)).foregroundStyle(p.text)
                        Text("Small daily habits for sleep, food, skin, posture and confidence.").font(.inter(11)).foregroundStyle(p.secondary)
                    }
                }
            }
            Text("Looks AI 1.0 (12)").font(.inter(11)).foregroundStyle(p.secondary).frame(maxWidth: .infinity)
        }
        .confirmationDialog("Reset all progress?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset everything", role: .destructive) { store.resetAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This clears your quests, meals, lessons, streak and photos on this phone.")
        }
    }
}

struct ThemeSwatch: View {
    let theme: LookTheme
    var body: some View {
        let pal = Palette.of(theme)
        ZStack {
            RoundedRectangle(cornerRadius: 10).fill(pal.background)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.25), lineWidth: 1))
            Circle().fill(pal.accent).frame(width: 12, height: 12)
        }
        .frame(width: 34, height: 34)
    }
}

// MARK: - Glo settings

struct GloSettingsView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var sleep = true
    @State private var food = true
    @State private var mood = false
    @State private var mute = false

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            VStack(spacing: 6) {
                GloOrb(size: 64)
                Text(store.profile.companion).font(.inter(22, .bold)).foregroundStyle(p.text)
                NavigationLink(value: Route.settings) {
                    Label("Rename in Settings", systemImage: "pencil").font(.inter(12, .semibold)).foregroundStyle(p.accentText)
                }
            }
            .frame(maxWidth: .infinity)
            Eyebrow(text: "How often \(store.profile.companion) checks in", color: p.secondary)
            SegmentedPills(options: ["Quiet", "Balanced", "Chatty"], selection: Binding(
                get: { store.profile.companionStyle }, set: { store.profile.companionStyle = $0 }))
            Text(styleNote).font(.inter(11)).foregroundStyle(p.secondary).contentTransition(.opacity)
            Eyebrow(text: "\(store.profile.companion) can ask about", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ToggleRow(icon: "moon", title: "Sleep", isOn: $sleep).padding(12)
                    HairLine()
                    ToggleRow(icon: "fork.knife", title: "Food and water", isOn: $food).padding(12)
                    HairLine()
                    ToggleRow(icon: "heart", title: "Mood", isOn: $mood).padding(12)
                }
            }
            Card(padding: 0) { ToggleRow(icon: "speaker.slash", title: "Mute for today", isOn: $mute).padding(12) }
            InlineNote(icon: "heart.fill", text: "\(store.profile.companion) is always kind. It never comments on how you look.")
        }
    }

    private var styleNote: String {
        switch store.profile.companionStyle {
        case "Quiet": return "Quiet: one morning hello, nothing else."
        case "Chatty": return "Chatty: check-ins through the day, plus tips."
        default: return "Balanced: a morning hello, one tip at lunch, a wind-down at night."
        }
    }
}

struct SegmentedPills: View {
    @Environment(\.palette) private var p
    let options: [String]
    @Binding var selection: String
    @Namespace private var ns
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { o in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { selection = o }
                    Haptics.tap()
                } label: {
                    Text(o).font(.inter(13, .semibold)).foregroundStyle(selection == o ? p.onAccent : p.text)
                        .frame(maxWidth: .infinity).frame(height: 38)
                        .background {
                            if selection == o { Capsule().fill(p.accent).matchedGeometryEffect(id: "seg", in: ns) }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Capsule().fill(p.track))
    }
}

// MARK: - Notifications

struct NotificationsView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var wake = true
    @State private var meals = true
    @State private var lesson = true
    @State private var streakSaver = true
    @State private var checkIn = true
    @State private var report = true
    @State private var glo = false
    @State private var quiet = true
    @State private var from = Calendar.current.date(bySettingHour: 22, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var to = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date()) ?? Date()

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Notifications").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            Eyebrow(text: "Your day", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    row("alarm", "Wake-up alarm", "6:45 AM", $wake); HairLine()
                    row("fork.knife", "Meal reminders", "3 a day", $meals); HairLine()
                    row("book", "Lesson nudge", "Noon", $lesson); HairLine()
                    row("flame", "Streak saver", "8:00 PM", $streakSaver)
                }
            }
            Eyebrow(text: "Your week", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    row("camera", "Sunday check-in", "9:00 AM", $checkIn); HairLine()
                    row("chart.bar", "Weekly report", "Sunday", $report); HairLine()
                    row("sparkle", "Messages from Glo", nil, $glo)
                }
            }
            NavigationLink(value: Route.notifPreviews) {
                RowItem(icon: "eye", title: "See what they look like", sub: "Morning, quote and evening")
                    .padding(12).background(RoundedRectangle(cornerRadius: 16).fill(p.card))
            }
            .buttonStyle(.plain)
            Eyebrow(text: "Quiet hours", color: p.secondary)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    row("moon", "Quiet hours", nil, $quiet)
                    if quiet {
                        HairLine()
                        DatePicker("From", selection: $from, displayedComponents: .hourAndMinute).font(.inter(14)).padding(12)
                        HairLine()
                        DatePicker("To", selection: $to, displayedComponents: .hourAndMinute).font(.inter(14)).padding(12)
                    }
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: quiet)
            Label("Your alarm still rings in quiet hours.", systemImage: "info.circle").font(.inter(11)).foregroundStyle(p.secondary)
        }
    }

    private func row(_ icon: String, _ t: String, _ v: String?, _ b: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(p.accentText)
                .frame(width: 32, height: 32).background(RoundedRectangle(cornerRadius: 9).fill(p.chip))
            Text(t).font(.inter(14, .semibold)).foregroundStyle(p.text)
            Spacer()
            if let v { Text(v).font(.inter(12)).foregroundStyle(p.secondary) }
            Toggle("", isOn: b).labelsHidden().tint(p.accent)
        }
        .padding(12)
    }
}

// MARK: - Morning alarm

struct AlarmSettingsView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var days: Set<Int> = [0, 1, 2, 3, 4]
    @State private var quote = true
    @State private var sunrise = true
    @State private var plan = true
    @State private var lightsOut = false
    @State private var time = Calendar.current.date(bySettingHour: 6, minute: 45, second: 0, of: Date()) ?? Date()
    @State private var saved = false

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Morning alarm").font(.inter(16, .semibold)).foregroundStyle(p.text)
                Spacer()
                NavigationLink(value: Route.lockAlarm) {
                    Image(systemName: "play.fill").font(.system(size: 13)).foregroundStyle(p.text)
                        .frame(width: 36, height: 36).background(Circle().fill(p.card))
                }
            }
            .padding(.top, 6)
            ZStack(alignment: .bottomLeading) {
                PhotoTile(image: "alarm_sunrise", symbol: "sunrise", radius: 22).frame(height: 200)
                LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    DatePicker("", selection: $time, displayedComponents: .hourAndMinute).labelsHidden()
                        .colorScheme(.dark)
                    Text("Weekdays · 8 h 15 min after lights out").font(.inter(11)).foregroundStyle(.white.opacity(0.85))
                }
                .padding(14)
                VStack { HStack {
                    Label("Wake with Glo", systemImage: "alarm").font(.inter(10, .bold)).foregroundStyle(Color(hex: 0x1B2418))
                        .padding(.horizontal, 8).frame(height: 22).background(Capsule().fill(Color(hex: 0xC8EE7A)))
                    Spacer() }; Spacer() }.padding(12)
            }
            Eyebrow(text: "Repeat", color: p.secondary)
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { i in
                    let on = days.contains(i)
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { if on { days.remove(i) } else { days.insert(i) } }
                        Haptics.tap()
                    } label: {
                        Text(["M", "T", "W", "T", "F", "S", "S"][i]).font(.inter(13, .semibold))
                            .foregroundStyle(on ? p.onAccent : p.secondary)
                            .frame(width: 36, height: 36).background(Circle().fill(on ? p.accent : p.track))
                            .scaleEffect(on ? 1 : 0.92)
                    }
                    .buttonStyle(.plain)
                }
            }
            Card(padding: 0) {
                VStack(spacing: 0) {
                    ToggleRow(icon: "quote.opening", title: "Quote on wake-up", sub: "A short line from Glo with your alarm", isOn: $quote).padding(12); HairLine()
                    ToggleRow(icon: "sunrise", title: "Gentle sunrise sound", sub: "Gets louder over 60 seconds", isOn: $sunrise).padding(12); HairLine()
                    ToggleRow(icon: "list.bullet", title: "Good-morning plan", sub: "Today's 3 wins after you stop the alarm", isOn: $plan).padding(12); HairLine()
                    ToggleRow(icon: "moon", title: "Lights-out reminder", sub: "10:30 PM, so you get 8 hours", isOn: $lightsOut).padding(12)
                }
            }
            Eyebrow(text: "Sample quote", color: p.secondary)
            Text("“You don’t need a new life. Just a better morning.”").font(.inter(15, .semibold)).foregroundStyle(p.text)
                .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16).fill(p.chip))
            PrimaryButton(title: saved ? "Saved" : "Save alarm", icon: saved ? "checkmark" : nil, style: .lime) {
                MorningTips.schedule(at: time)
                withAnimation(.spring(response: 0.35)) { saved = true }
                Haptics.success()
            }
        }
    }
}

struct LockAlarmView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var pulse = false
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            PhotoTile(image: "lock_bedroom", symbol: "bed.double", radius: 0).ignoresSafeArea()
            LinearGradient(colors: [.black.opacity(0.2), .black.opacity(0.75)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day())).font(.inter(18, .semibold)).foregroundStyle(.white)
                    .padding(.top, 40)
                Text("6:45").font(.inter(84, .bold)).foregroundStyle(.white)
                Spacer()
                NotificationBubble(app: "Looks AI · Alarm", title: "Good morning",
                                   text: "“Small things, done daily, beat big plans done once.”", foot: "Up first: 2-min skin routine")
                    .scaleEffect(pulse ? 1.01 : 0.99)
                HStack(spacing: 12) {
                    Button { dismiss() } label: {
                        Text("Snooze 9 min").font(.inter(16, .semibold)).foregroundStyle(.white)
                            .frame(maxWidth: .infinity).frame(height: 54).background(Capsule().fill(.white.opacity(0.18)))
                    }
                    Button { Haptics.success(); dismiss() } label: {
                        Text("Stop").font(.inter(16, .semibold)).foregroundStyle(Color(hex: 0x0C0C0E))
                            .frame(maxWidth: .infinity).frame(height: 54).background(Capsule().fill(Color(hex: 0xCEF668)))
                    }
                }
                .padding(.top, 20)
                Text("Stop opens your plan for today").font(.inter(11)).foregroundStyle(.white.opacity(0.75)).padding(.top, 8)
            }
            .padding(.horizontal, 20).padding(.bottom, 20)
        }
        .preferredColorScheme(.dark)
        .onAppear { withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { pulse = true } }
    }
}

struct NotificationBubble: View {
    let app: String
    let title: String
    let text: String
    var foot: String? = nil
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "sparkle").font(.system(size: 14, weight: .bold)).foregroundStyle(Color(hex: 0xCEF668))
                .frame(width: 30, height: 30).background(RoundedRectangle(cornerRadius: 8).fill(Color(hex: 0x0C0C0E)))
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(app.uppercased()).font(.inter(10, .semibold)).foregroundStyle(.white.opacity(0.7))
                    Spacer()
                    Text("now").font(.inter(10)).foregroundStyle(.white.opacity(0.6))
                }
                Text(title).font(.inter(14, .semibold)).foregroundStyle(.white)
                Text(text).font(.inter(12)).foregroundStyle(.white.opacity(0.9))
                if let foot { Text(foot).font(.inter(11, .semibold)).foregroundStyle(Color(hex: 0xCEF668)).padding(.top, 2) }
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(.ultraThinMaterial))
        .environment(\.colorScheme, .dark)
    }
}

// MARK: - Notification previews (Good morning, Quote and Evening on one screen)

struct NotificationPreviewsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0
    private let pages: [(String, String, String, [(String, String, String)])] = [
        ("Morning", "6:46", "lock_morning", [("Looks AI · Alarm", "Good morning", "You slept 7 h 40 min. Up first: 2-min skin routine.")]),
        ("Midday", "7:02", "lock_plant", [("Looks AI", "Quote of the day", "“Small things, done daily, beat big plans done once.” Tap for your plan."),
                                          ("Looks AI", "Overnight oats are in the fridge", "Breakfast at 7:30 · 380 kcal")]),
        ("Evening", "8:02", "lock_evening", [("Looks AI", "2 quests to go", "Finish 2 more to keep your 3-day streak. Both take under 2 minutes."),
                                            ("Glo", "Nice work today", "Phone down by 10:30?"),
                                            ("Looks AI", "Dinner was at 6:00", "Did you eat the glazed salmon? Tap to tick it.")])
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { i in
                    let pg = pages[i]
                    ZStack {
                        PhotoTile(image: pg.2, symbol: "iphone", radius: 0).ignoresSafeArea()
                        LinearGradient(colors: [.black.opacity(0.15), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                        VStack(spacing: 2) {
                            Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day())).font(.inter(17, .semibold)).foregroundStyle(.white)
                                .padding(.top, 70)
                            Text(pg.1).font(.inter(80, .bold)).foregroundStyle(.white)
                            Spacer()
                            VStack(spacing: 8) {
                                ForEach(pg.3.indices, id: \.self) { j in
                                    NotificationBubble(app: pg.3[j].0, title: pg.3[j].1, text: pg.3[j].2)
                                        .transition(.move(edge: .bottom).combined(with: .opacity))
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 110)
                        }
                    }
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            VStack {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left").foregroundStyle(.white).frame(width: 36, height: 36).background(Circle().fill(.white.opacity(0.18)))
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                Spacer()
                HStack(spacing: 6) {
                    ForEach(pages.indices, id: \.self) { i in
                        Button { withAnimation(.spring(response: 0.4)) { page = i } } label: {
                            Text(pages[i].0).font(.inter(13, .semibold)).foregroundStyle(page == i ? Color(hex: 0x0C0C0E) : .white)
                                .padding(.horizontal, 14).frame(height: 32)
                                .background(Capsule().fill(page == i ? Color(hex: 0xCEF668) : .white.opacity(0.15)))
                        }
                    }
                }
                .padding(.bottom, 30)
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Widgets preview

struct WidgetsPreviewView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppStore.self) private var store
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            PhotoTile(image: "lock_bedroom", symbol: "iphone", radius: 0).ignoresSafeArea().opacity(0.8)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left").foregroundStyle(.white).frame(width: 36, height: 36).background(Circle().fill(.white.opacity(0.18)))
                        }
                        Spacer()
                    }
                    Text("Home Screen").font(.inter(12, .semibold)).foregroundStyle(.white)
                    HStack(spacing: 12) {
                        widget {
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Today", systemImage: "sparkle").font(.inter(11, .semibold)).foregroundStyle(.white)
                                ZStack {
                                    Circle().stroke(.white.opacity(0.15), lineWidth: 6)
                                    Circle().trim(from: 0, to: Double(store.today.quests.count) / 9).stroke(Color(hex: 0xCEF668), style: StrokeStyle(lineWidth: 6, lineCap: .round)).rotationEffect(.degrees(-90))
                                    Text("\(store.today.quests.count)/9").font(.inter(14, .bold)).foregroundStyle(.white)
                                }.frame(width: 60, height: 60)
                                Text("\(9 - store.today.quests.count) quests left").font(.inter(10)).foregroundStyle(.white.opacity(0.7))
                            }
                        }
                        widget {
                            VStack(alignment: .leading) {
                                Image(systemName: "flame.fill").foregroundStyle(.orange)
                                Spacer()
                                Text("\(store.streak)").font(.inter(34, .bold)).foregroundStyle(.white)
                                Text("day streak").font(.inter(10)).foregroundStyle(.white.opacity(0.7))
                            }
                        }
                    }
                    widget {
                        HStack(spacing: 12) {
                            PhotoTile(image: "meal_chicken", symbol: "fork.knife", radius: 14).frame(width: 90, height: 90)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("LUNCH · 12:30").font(.inter(10, .bold)).foregroundStyle(Color(hex: 0xCEF668))
                                Text("Chicken rice bowl").font(.inter(15, .semibold)).foregroundStyle(.white)
                                Text("25 min · 540 kcal").font(.inter(11)).foregroundStyle(.white.opacity(0.7))
                            }
                            Spacer()
                        }
                    }
                    Text("Lock Screen").font(.inter(12, .semibold)).foregroundStyle(.white).padding(.top, 10)
                    HStack(spacing: 14) {
                        lockCircle("checklist", "\(store.today.quests.count)/9")
                        lockCircle("flame", "\(store.streak)")
                        lockCircle("alarm", "6:45")
                    }
                    Text("A preview of the Home Screen and Lock Screen widgets. They arrive in an update.")
                        .font(.inter(11)).foregroundStyle(.white.opacity(0.7)).padding(.top, 10)
                }
                .padding(20)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func widget<C: View>(@ViewBuilder _ c: () -> C) -> some View {
        c().padding(14).frame(maxWidth: .infinity, minHeight: 150, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(hex: 0x111414).opacity(0.92)))
    }

    private func lockCircle(_ icon: String, _ t: String) -> some View {
        VStack(spacing: 1) {
            Image(systemName: icon).font(.system(size: 11))
            Text(t).font(.inter(12, .bold))
        }
        .foregroundStyle(.white)
        .frame(width: 56, height: 56).background(Circle().fill(.ultraThinMaterial))
    }
}

// MARK: - Plan and billing

struct PlanBillingView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var remind = true
    @State private var plan = "Yearly"

    private var trialStart: Date { store.profile.trialStart ?? Date() }
    private func trialDay(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: trialStart) ?? trialStart }
    private var trialDaysIn: Int { max(0, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: trialStart), to: Calendar.current.startOfDay(for: Date())).day ?? 0) }

    var body: some View {
        Screen {
            HStack {
                IconCircleButton(systemName: "chevron.left") { dismiss() }
                Spacer()
                Text("Profile").font(.inter(14)).foregroundStyle(p.secondary)
                Spacer()
                Color.clear.frame(width: 36, height: 36)
            }
            .padding(.top, 6)
            Text("Plan and billing").font(.screenTitle).foregroundStyle(p.text)
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Looks AI Plus").font(.inter(15, .semibold)).foregroundStyle(p.text)
                        Text(store.profile.plan == .none ? "Not started" : "Yearly · free trial").font(.inter(12)).foregroundStyle(p.secondary)
                    }
                    Spacer()
                }
                HStack(spacing: 3) {
                    ForEach(0..<7, id: \.self) { i in Capsule().fill(i <= trialDaysIn ? p.deep : p.track).frame(height: 4) }
                }
                Text("Started \(PlanDates.short(trialDay(0)))").font(.inter(11)).foregroundStyle(p.secondary)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Next charge").font(.inter(11)).foregroundStyle(p.secondary)
                        Text("\(PlanDates.weekday(trialDay(7))), \(PlanDates.short(trialDay(7)))").font(.inter(15, .bold)).foregroundStyle(p.text)
                    }
                    Spacer()
                    Text("$39.99").font(.inter(20, .bold)).foregroundStyle(p.text)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 18).fill(p.chip))

            Card(padding: 0) {
                VStack(spacing: 0) {
                    ToggleRow(icon: "bell", title: "Remind me before I pay", isOn: $remind).padding(12)
                    HairLine()
                    RowItem(icon: "calendar", title: "Reminder date", value: PlanDates.short(trialDay(5))).padding(12)
                }
            }
            Text("Change plan").font(.cardTitle).foregroundStyle(p.text)
            HStack(spacing: 10) {
                planCard("Yearly", "$39.99", "a year")
                planCard("Monthly", "$9.99", "a month")
            }
            Card(padding: 0) {
                VStack(spacing: 0) {
                    NavigationLink(value: Route.restored) { RowItem(icon: "arrow.clockwise", title: "Restore purchases").padding(12) }.buttonStyle(.plain)
                    HairLine()
                    NavigationLink(value: Route.paymentFailed) { RowItem(icon: "doc.text", title: "Payment history").padding(12) }.buttonStyle(.plain)
                }
            }
            NavigationLink(value: Route.cancelTrial) {
                Text("Cancel free trial").font(.inter(15, .semibold)).foregroundStyle(p.text)
                    .frame(maxWidth: .infinity).frame(height: 50).background(Capsule().stroke(p.cardStroke, lineWidth: 1.5))
            }
            Label("Billing runs through your phone's App Store account.", systemImage: "info.circle").font(.inter(11)).foregroundStyle(p.secondary)
        }
    }

    private func planCard(_ t: String, _ price: String, _ per: String) -> some View {
        let on = plan == t
        return Button { withAnimation(.spring(response: 0.3)) { plan = t }; Haptics.tap() } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(t).font(.inter(13, .semibold)).foregroundStyle(p.text)
                    HStack(alignment: .firstTextBaseline, spacing: 3) {
                        Text(price).font(.inter(16, .bold)).foregroundStyle(p.text)
                        Text(per).font(.inter(10)).foregroundStyle(p.secondary)
                    }
                }
                Spacer()
                CheckCircle(done: on, size: 20)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 14).fill(on ? p.chip : p.card))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(on ? p.deep : p.cardStroke, lineWidth: on ? 1.5 : 1))
        }
        .buttonStyle(.plain)
    }
}

struct CancelTrialView: View {
    @Environment(\.palette) private var p
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var reason = ""
    @State private var cancelled = false

    var body: some View {
        Screen {
            HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }.padding(.top, 6)
            Text("Before you go").font(.screenTitle).foregroundStyle(p.text)
            Text("You can keep using Looks AI Plus until \(PlanDates.short(Calendar.current.date(byAdding: .day, value: 7, to: store.profile.trialStart ?? Date()) ?? Date())). After that, you keep your progress on the free plan.")
                .font(.inter(13)).foregroundStyle(p.secondary)
            HStack(spacing: 8) {
                keep("Quests done", "\(store.xp / 10)")
                keep("Lessons", "\(store.lessonsDone.count)")
                keep("Day streak", "\(store.streak)")
            }
            Text("What changes if you cancel?").font(.cardTitle).foregroundStyle(p.text)
            Card(padding: 0) {
                VStack(spacing: 0) {
                    lose("Calorie and water tracking"); HairLine()
                    lose("Lesson videos"); HairLine()
                    lose("Weekly progress video")
                }
            }
            Text("Why are you leaving? (optional)").font(.inter(13, .semibold)).foregroundStyle(p.text)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(["Too expensive", "Not using it", "Too many reminders", "Something else"], id: \.self) { r in
                        Button { reason = r } label: { Chip(text: r, selected: reason == r) }.buttonStyle(.plain)
                    }
                }
            }
            PrimaryButton(title: "Keep my plan", icon: nil, style: .lime) { dismiss() }
            Button {
                store.profile.plan = .none
                withAnimation { cancelled = true }
            } label: {
                Text(cancelled ? "Trial cancelled. Nothing will be charged." : "Cancel trial in App Store")
                    .font(.inter(14, .semibold)).foregroundStyle(cancelled ? p.accentText : Color(hex: 0xE5484D))
                    .frame(maxWidth: .infinity)
            }
            .padding(.top, 4)
        }
    }

    private func keep(_ l: String, _ v: String) -> some View {
        Card(padding: 10, radius: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(v).font(.inter(20, .bold)).foregroundStyle(p.text)
                Text(l).font(.inter(10)).foregroundStyle(p.secondary)
            }
        }
    }

    private func lose(_ t: String) -> some View {
        HStack {
            Image(systemName: "xmark.circle").foregroundStyle(p.secondary)
            Text(t).font(.inter(13)).foregroundStyle(p.text)
            Spacer()
        }
        .padding(12)
    }
}

struct PurchasesRestoredView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var pop = false
    var body: some View {
        ZStack {
            GlowBackground()
            VStack(spacing: 14) {
                HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }
                Spacer()
                Image(systemName: "checkmark.seal.fill").font(.system(size: 80)).foregroundStyle(p.accent)
                    .scaleEffect(pop ? 1 : 0.4).rotationEffect(.degrees(pop ? 0 : -30))
                Text("Purchases restored").font(.inter(26, .bold)).foregroundStyle(p.text)
                Text("Looks AI Plus is active on this phone.").font(.body15).foregroundStyle(p.secondary)
                Card(padding: 0) {
                    VStack(spacing: 0) {
                        RowItem(icon: "crown", title: "Plan", value: "Yearly", chevron: false).padding(12)
                        HairLine()
                        RowItem(icon: "calendar", title: "Renews", value: PlanDates.short(PlanDates.day(365)), chevron: false).padding(12)
                    }
                }
                Spacer()
                PrimaryButton(title: "Done", icon: nil, style: .deep) { dismiss() }.padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.5)) { pop = true }; Haptics.success() }
    }
}

struct PaymentFailedView: View {
    @Environment(\.palette) private var p
    @Environment(\.dismiss) private var dismiss
    @State private var shake = false
    var body: some View {
        ZStack {
            GlowBackground()
            VStack(alignment: .leading, spacing: 14) {
                HStack { IconCircleButton(systemName: "chevron.left") { dismiss() }; Spacer() }
                Spacer()
                Image(systemName: "creditcard.trianglebadge.exclamationmark").font(.system(size: 64)).foregroundStyle(p.text)
                    .offset(x: shake ? -6 : 6)
                    .frame(maxWidth: .infinity)
                Text("Your payment didn't go through").font(.inter(24, .bold)).foregroundStyle(p.text)
                Text("Your card was declined. Update it in the App Store and we'll try again. You keep Plus for 16 more days.")
                    .font(.inter(13)).foregroundStyle(p.secondary)
                Card(padding: 0) {
                    VStack(spacing: 0) {
                        RowItem(icon: "checkmark.circle", title: "Your quests and streak", value: "Safe", chevron: false).padding(12)
                        HairLine()
                        RowItem(icon: "clock", title: "Retry", value: PlanDates.short(PlanDates.day(3)), chevron: false).padding(12)
                    }
                }
                Spacer()
                PrimaryButton(title: "Update payment", icon: nil, style: .deep) {
                    if let u = URL(string: "https://apps.apple.com/account/subscriptions") { UIApplication.shared.open(u) }
                }
                TextLinkButton(title: "Not now") { dismiss() }.frame(maxWidth: .infinity).padding(.bottom, 12)
            }
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.07).repeatCount(6, autoreverses: true)) { shake = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { withAnimation { shake = false } }
        }
    }
}
