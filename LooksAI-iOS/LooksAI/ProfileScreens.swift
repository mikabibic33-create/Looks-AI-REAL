import SwiftUI
import UIKit
import UserNotifications

// Design page, area 9 "Profile and settings": Profile (men and women), Settings, Notifications,
// Alarm settings, Good morning, Morning alarm and Evening notifications.

// MARK: - Profile (U1, U4)

struct ProfileScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var bar = false
    private var kcal: String { app.s.women ? "1,700 kcal" : "2,700 kcal" }
    var body: some View {
        AuroraScreen {
            VStack(spacing: 0) {
                NavHeader(title: "Profile", rightSystem: "gearshape.fill", onRight: { router.go(.settings) })
                Avatar(image: app.s.women ? "avatar_w" : "avatar_m", size: 96).padding(.top, 18).stagger(0)
                Text(app.firstName).font(.system(size: 30, weight: .bold)).foregroundStyle(Palette.text).padding(.top, 18).stagger(1)
                HStack(spacing: 7) {
                    Image(systemName: "rosette").font(.system(size: 13)).foregroundStyle(Palette.accentText)
                    Text("Level \(app.level) · \(app.level < 3 ? "Glow Starter" : "Glow Builder")").font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Palette.text)
                }
                .padding(.horizontal, 14).frame(height: 36)
                .background(Capsule().fill(Palette.isLight ? Palette.card : Color.white.opacity(0.07)))
                .overlay(Capsule().strokeBorder(Palette.isLight ? Palette.outline : Color.white.opacity(0.14)))
                .padding(.top, 10).stagger(1)
                HStack(spacing: 10) {
                    stat("flame.fill", Palette.orange, "Day streak", app.liveStreak)
                    stat("bolt.fill", Palette.accentText, "Total XP", app.s.xp)
                    stat("book.fill", Palette.teal, "Lessons", app.s.lessonsDone.count)
                }
                .padding(.top, 20).stagger(2)
                GlassCard {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Level \(app.level + 1)").font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text)
                            Spacer()
                            Text("\(app.levelXP) of 50 XP").font(.system(size: 14)).foregroundStyle(Palette.text3)
                        }
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.isLight ? Palette.track : Color.white.opacity(0.1))
                                Capsule().fill(Palette.lime).frame(width: bar ? g.size.width * CGFloat(app.levelXP) / 50 : 0)
                            }
                        }
                        .frame(height: 6)
                    }
                    .padding(18)
                }
                .padding(.top, 12).stagger(3)
                GlassCard {
                    VStack(spacing: 0) {
                        ListRow(system: "crown.fill", tint: Palette.orange, title: "Plan and billing", value: app.s.plan == "free" ? "Free" : (app.s.plan == "trial" ? "Free trial" : "Plus")) {
                            router.go(app.s.plan == "free" ? .paywall : .planBilling)
                        }
                        RowDivider()
                        ListRow(system: "bell.fill", tint: Palette.danger, title: "Notifications") { router.go(.notifications) }
                        RowDivider()
                        ListRow(system: "sparkle", tint: Palette.violet, title: "Glo", value: app.s.gloStyle) {
                            let order = ["Gentle", "Balanced", "Direct"]
                            app.s.gloStyle = order[((order.firstIndex(of: app.s.gloStyle) ?? 1) + 1) % 3]
                        }
                        RowDivider()
                        ListRow(system: "calendar", tint: Palette.blue, title: "Your week") { router.go(.yourWeek) }
                    }
                }
                .padding(.top, 14).stagger(4)
                GlassCard {
                    VStack(spacing: 0) {
                        ListRow(system: "fork.knife", tint: Palette.accentText, title: "Food targets", value: kcal) { router.go(.yourBody) }
                        RowDivider()
                        ListRow(system: "camera.fill", tint: Palette.teal, title: "Sunday check-in") { router.go(.checkIn) }
                        RowDivider()
                        ListRow(system: "person.text.rectangle", tint: Palette.text2, title: "Your answers", sub: "About you, goals and looks") { router.go(.aboutYou) }
                        RowDivider()
                        ListRow(system: "alarm.fill", tint: Palette.orange, title: "Morning alarm", value: timeText(app.s.alarmHour, app.s.alarmMinute)) { router.go(.alarmSettings) }
                    }
                }
                .padding(.top, 14).stagger(5)
            }
            .padding(.horizontal, Metrics.side)
        }
        .onAppear { withAnimation(.timingCurve(0.2, 0.8, 0.3, 1, duration: 1).delay(0.4)) { bar = true } }
    }
    private func stat(_ i: String, _ c: Color, _ l: String, _ v: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) { Image(systemName: i).font(.system(size: 13)).foregroundStyle(c); Text(l).font(.system(size: 12.5)).foregroundStyle(Palette.text2).lineLimit(1).minimumScaleFactor(0.8) }
            CountUp(to: v, duration: 0.8, font: .system(size: 28, weight: .bold), color: Palette.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)))
    }
}

// MARK: - Settings (U2) with the Look picker

struct SettingsScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @ObservedObject private var agent = FaceAgent.shared
    @State private var confirm = false
    @State private var confirmFace = false
    @State private var toast: String? = nil
    private let looks: [(String, String, String, Color, Color)] = [
        ("dark", "Aurora Lime", "Dark", Color(hex: 0x0B0F0E), Color(hex: 0xCEF668)),
        ("matcha", "Matcha Light", "Light", Color(hex: 0xF4FAF0), Color(hex: 0x9ED635)),
        ("white", "Clean White", "Light", Color(hex: 0xFFFFFF), Color(hex: 0xCEF668)),
        ("system", "Match my phone", "Light by day, dark at night", Color(hex: 0xF4FAF0), Color(hex: 0xCEF668))]
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Settings")
                SectionLabel(text: "Look").padding(.horizontal, Metrics.side + 4).padding(.top, 14)
                GlassCard {
                    VStack(spacing: 0) {
                        ForEach(Array(looks.enumerated()), id: \.offset) { i, l in
                            Button {
                                Haptic.medium()
                                withAnimation(.easeInOut(duration: 0.35)) { app.s.look = l.0 }
                            } label: {
                                HStack(spacing: 16) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(l.3)
                                        if l.0 == "system" {
                                            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(hex: 0x0B0F0E))
                                                .mask(alignment: .trailing) { Rectangle().frame(width: 25) }
                                        }
                                        RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.15))
                                        Circle().fill(l.4).frame(width: 15, height: 15)
                                    }
                                    .frame(width: 48, height: 48)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(l.1).font(.system(size: 17.5, weight: .semibold)).foregroundStyle(Palette.text)
                                        Text(l.2).font(.system(size: 14)).foregroundStyle(Palette.text3)
                                    }
                                    Spacer()
                                    if app.s.look == l.0 {
                                        Image(systemName: "checkmark").font(.system(size: 19, weight: .medium)).foregroundStyle(Palette.accentText)
                                            .transition(.scale.combined(with: .opacity))
                                    }
                                }
                                .padding(.horizontal, 18).frame(height: 74).contentShape(Rectangle())
                            }
                            .buttonStyle(PressStyle(scale: 0.99))
                            if i < looks.count - 1 { RowDivider() }
                        }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(0)
                SectionLabel(text: "Your day").padding(.horizontal, Metrics.side + 4).padding(.top, 24)
                GlassCard {
                    VStack(spacing: 0) {
                        ListRow(system: "arrow.uturn.backward", tint: Palette.teal, title: "Untick today's quests and meals", chevron: false) {
                            app.untickToday(); toast = "Today is unticked"
                        }
                        RowDivider()
                        ListRow(system: "trash.fill", tint: Palette.danger, title: "Reset all progress", titleColor: Palette.danger, chevron: false) { confirm = true }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(1)
                SectionLabel(text: "Glow-up preview").padding(.horizontal, Metrics.side + 4).padding(.top, 24)
                GlassCard {
                    VStack(spacing: 0) {
                        if FaceAgent.isAdult(app) {
                            ToggleRow(title: "Send my photo for the preview", sub: agent.settings.used ? "You've had your one preview" : "One preview per person. A square crop, not kept by Looks AI",
                                      on: Binding(get: { agent.settings.consent == true }, set: { agent.settings.consent = $0 }))
                            RowDivider()
                            ToggleRow(title: "Light tan", sub: "A subtle sun-kissed warmth", on: $agent.settings.tan)
                            RowDivider()
                            if app.s.women {
                                ToggleRow(title: "Natural makeup", on: $agent.settings.makeup)
                                RowDivider()
                                ToggleRow(title: "Hair colour refresh", sub: "A richer version of your own colour", on: $agent.settings.hairColour)
                            } else {
                                ToggleRow(title: "Clean shave", sub: "Off shapes your beard instead", on: $agent.settings.cleanShave)
                            }
                            RowDivider()
                        }
                        ListRow(system: "trash.fill", tint: Palette.danger, title: "Delete face map and preview", sub: "Deleting doesn't give you another preview", titleColor: Palette.danger, chevron: false) { confirmFace = true }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10)
                SectionLabel(text: "How Looks AI works").padding(.horizontal, Metrics.side + 4).padding(.top, 24)
                GlassCard {
                    VStack(alignment: .leading, spacing: 18) {
                        info("heart.fill", "No face scores or grades, ever.", "Small daily habits for sleep, food, skin, posture and confidence.")
                        info("iphone", "Your progress is saved on this phone only.", "No account, no cloud copy.")
                        info("viewfinder", "The face map runs on your phone.", "Only the glow-up preview sends a photo crop, once, after you say yes. Looks AI doesn't keep it.")
                    }
                    .padding(18)
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(2)
                Text("Looks AI \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") (\(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"))")
                    .font(.system(size: 14)).foregroundStyle(Palette.text3).frame(maxWidth: .infinity).padding(.top, 20)
            }
        }
        .toast($toast)
        .confirmationDialog("Delete your plan, streak, photos and quests from this phone?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Delete and start over", role: .destructive) { PhotoStore.deleteAll(); FaceAgent.shared.deleteAll(); router.home(); app.resetAll() }
        }
        .confirmationDialog("Delete your face map and glow-up preview from this phone?", isPresented: $confirmFace, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { agent.deleteAll(); toast = "Face map and preview deleted" }
        }
    }
    private func info(_ i: String, _ t: String, _ s: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            IconChip(system: i, color: Palette.accentText, size: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(t).font(.system(size: 16.5, weight: .semibold)).foregroundStyle(Palette.text)
                Text(s).font(.system(size: 14)).foregroundStyle(Palette.text3)
            }
        }
    }
}

// MARK: - Notifications (U3)

struct NotificationsScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var quiet = true
    private func bind(_ k: String) -> Binding<Bool> {
        if k == "alarm" {
            return Binding(get: { app.s.alarmOn }, set: { v in app.s.alarmOn = v; Alarm.schedule(app) })
        }
        return Binding(get: { app.s.notify[k] ?? false }, set: { v in
            app.s.notify[k] = v
            if v { UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in } }
            if k == "morning" { app.setTip(on: v, hour: app.s.tipHour, minute: app.s.tipMinute) }
        })
    }
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Notifications")
                SectionLabel(text: "Your day").padding(.horizontal, Metrics.side + 4).padding(.top, 14)
                GlassCard {
                    VStack(spacing: 0) {
                        row("alarm.fill", Palette.orange, "Wake-up alarm", timeText(app.s.alarmHour, app.s.alarmMinute), bind("alarm"))
                        RowDivider()
                        row("fork.knife", Palette.accentText, "Meal reminders", "3 a day", bind("meals"))
                        RowDivider()
                        row("book.fill", Palette.teal, "Lesson nudge", "Noon", bind("quests"))
                        RowDivider()
                        row("flame.fill", Palette.orange, "Streak saver", "8:00 PM", bind("streak"))
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(0)
                SectionLabel(text: "Your week").padding(.horizontal, Metrics.side + 4).padding(.top, 22)
                GlassCard {
                    VStack(spacing: 0) {
                        row("camera.fill", Palette.blue, "Sunday check-in", "9:00 AM", bind("sunday"))
                        RowDivider()
                        row("chart.bar.fill", Palette.violet, "Weekly report", "Sunday", bind("evening"))
                        RowDivider()
                        row("sparkle", Palette.violet, "Messages from Glo", nil, bind("glo"))
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(1)
                SectionLabel(text: "Quiet hours").padding(.horizontal, Metrics.side + 4).padding(.top, 22)
                GlassCard {
                    VStack(spacing: 0) {
                        row("moon.fill", Palette.blue, "Quiet hours", nil, $quiet)
                        RowDivider()
                        kv("From", "10:00 PM"); RowDivider(); kv("To", "7:00 AM")
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(2)
                HStack(spacing: 6) { Image(systemName: "info.circle"); Text("Your alarm still rings in quiet hours.") }
                    .font(.system(size: 13.5)).foregroundStyle(Palette.text3).frame(maxWidth: .infinity).padding(.top, 12)
                GhostButton(title: "Preview evening notifications") { router.go(.eveningNotifications) }
                    .padding(.horizontal, Metrics.side).padding(.top, 16)
            }
        }
    }
    private func row(_ i: String, _ c: Color, _ t: String, _ v: String?, _ b: Binding<Bool>) -> some View {
        HStack(spacing: 14) {
            IconChip(system: i, color: c)
            Text(t).font(.system(size: 16.5, weight: .medium)).foregroundStyle(Palette.text)
                .lineLimit(1).minimumScaleFactor(0.85).layoutPriority(1)
            Spacer(minLength: 4)
            if let v { Text(v).font(.system(size: 14.5)).foregroundStyle(Palette.text3).lineLimit(1) }
            Toggle("", isOn: b).labelsHidden().tint(Palette.lime)
        }
        .padding(.horizontal, 18).frame(height: 64)
    }
    private func kv(_ k: String, _ v: String) -> some View {
        HStack { Text(k).font(.system(size: 17)).foregroundStyle(Palette.text); Spacer(); Text(v).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.text) }
            .padding(.horizontal, 18).frame(height: 54)
    }
}

// MARK: - Morning alarm settings (Q1)

enum Alarm {
    /// Schedules the wake-up as a repeating local notification on each picked weekday (1 = Monday).
    static func schedule(_ app: AppState) {
        let c = UNUserNotificationCenter.current()
        let ids = (1...7).map { "alarm-\($0)" }
        c.removePendingNotificationRequests(withIdentifiers: ids)
        guard app.s.alarmOn else { return }
        let days = app.s.alarmDays, h = app.s.alarmHour, m = app.s.alarmMinute
        c.requestAuthorization(options: [.alert, .sound]) { ok, _ in
            guard ok else { return }
            for d in days {
                let content = UNMutableNotificationContent()
                content.title = "Good morning"
                content.body = "“Small things, done daily, beat big plans done once.” Up first: 2-min skin routine."
                content.sound = .default
                var dc = DateComponents()
                dc.weekday = d % 7 + 1   // Calendar weekday: 1 = Sunday
                dc.hour = h; dc.minute = m
                c.add(UNNotificationRequest(identifier: "alarm-\(d)", content: content,
                                            trigger: UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)))
            }
        }
    }
}

struct AlarmSettingsScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var picker = false
    @State private var quote = true
    @State private var sunrise = true
    @State private var plan = true
    @State private var lightsOut = false
    private var time: Date {
        Calendar.current.date(bySettingHour: app.s.alarmHour, minute: app.s.alarmMinute, second: 0, of: Date()) ?? Date()
    }
    var body: some View {
        AuroraScreen {
            VStack(alignment: .leading, spacing: 0) {
                NavHeader(title: "Morning alarm")
                Button { Haptic.tap(); picker = true } label: {
                    ZStack(alignment: .bottomLeading) {
                        FillImage(name: "gm_bg", height: 252)
                        LinearGradient(colors: [.clear, .black.opacity(0.7)], startPoint: .center, endPoint: .bottom)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(alignment: .lastTextBaseline, spacing: 6) {
                                Text(timeText(app.s.alarmHour, app.s.alarmMinute).components(separatedBy: " ").first ?? "")
                                    .font(.system(size: 58, weight: .bold)).foregroundStyle(.white).contentTransition(.numericText())
                                Text(app.s.alarmHour < 12 ? "AM" : "PM").font(.system(size: 20, weight: .semibold)).foregroundStyle(.white)
                            }
                            Text("\(app.s.alarmDays.count == 5 ? "Weekdays" : "\(app.s.alarmDays.count) days") · 8 h 15 min after lights out")
                                .font(.system(size: 15)).foregroundStyle(.white.opacity(0.85))
                        }
                        .padding(20)
                    }
                    .overlay(alignment: .topLeading) {
                        HStack(spacing: 5) { Image(systemName: "alarm.fill").font(.system(size: 11)); Text("WAKE WITH GLO").font(.system(size: 12, weight: .heavy)) }
                            .foregroundStyle(Color(hex: 0x0A1205)).padding(.horizontal, 10).frame(height: 28)
                            .background(Capsule().fill(Color(hex: 0xCEF668))).padding(16)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                }
                .buttonStyle(PressStyle())
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(0)
                SectionLabel(text: "Repeat").padding(.horizontal, Metrics.side + 4).padding(.top, 22)
                HStack(spacing: 0) {
                    ForEach(Array(["M", "T", "W", "T", "F", "S", "S"].enumerated()), id: \.offset) { i, d in
                        let on = app.s.alarmDays.contains(i + 1)
                        Button {
                            Haptic.tap()
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                if on { app.s.alarmDays.removeAll { $0 == i + 1 } } else { app.s.alarmDays.append(i + 1) }
                            }
                            Alarm.schedule(app)
                        } label: {
                            Text(d).font(.system(size: 16, weight: .semibold)).foregroundStyle(on ? Palette.limeText : Palette.text2)
                                .frame(width: 44, height: 44)
                                .background(Circle().fill(on ? Palette.lime : (Palette.isLight ? Palette.card : Color.white.opacity(0.06))))
                                .overlay(Circle().strokeBorder(on ? .clear : (Palette.isLight ? Palette.outline : Color.white.opacity(0.12))))
                                .scaleEffect(on ? 1 : 0.94)
                        }
                        .buttonStyle(.plain)
                        if i < 6 { Spacer(minLength: 0) }
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 10).stagger(1)
                GlassCard {
                    VStack(spacing: 0) {
                        ToggleRow(title: "Quote on wake-up", sub: "A short line from Glo with your alarm", on: $quote)
                        RowDivider()
                        ToggleRow(title: "Gentle sunrise sound", sub: "Gets louder over 60 seconds", on: $sunrise)
                        RowDivider()
                        ToggleRow(title: "Good-morning plan", sub: "Today's 3 wins after you stop the alarm", on: $plan)
                        RowDivider()
                        ToggleRow(title: "Lights-out reminder", sub: "10:30 PM, so you get 8 hours", on: $lightsOut)
                    }
                }
                .padding(.horizontal, Metrics.side).padding(.top, 16).stagger(2)
                SectionLabel(text: "Sample quote").padding(.horizontal, Metrics.side + 4).padding(.top, 22)
                Text("“You don’t need a new life. Just a better morning.”")
                    .font(.system(size: 19, weight: .medium)).foregroundStyle(Palette.text)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(20)
                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.limeDim.opacity(Palette.isLight ? 0.6 : 0.25)))
                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.selBorder.opacity(0.5)))
                    .padding(.horizontal, Metrics.side).padding(.top, 10)
                GhostButton(title: "Preview the alarm") { router.go(.morningAlarm) }
                    .padding(.horizontal, Metrics.side).padding(.top, 16)
            }
        }
        .sheet(isPresented: $picker) {
            VStack(spacing: 10) {
                Text("Wake-up time").font(.system(size: 18, weight: .semibold)).foregroundStyle(Palette.text).padding(.top, 22)
                DatePicker("", selection: Binding(get: { time }, set: { d in
                    let c = Calendar.current.dateComponents([.hour, .minute], from: d)
                    app.s.alarmHour = c.hour ?? 6; app.s.alarmMinute = c.minute ?? 30
                }), displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel).labelsHidden()
                PrimaryButton(title: "Save") { picker = false; Alarm.schedule(app) }.padding(.horizontal, Metrics.side)
            }
            .presentationDetents([.height(380)])
            .background(Palette.bg)
        }
    }
}

// MARK: - Morning alarm, lock screen (AppAlarm)

struct MorningAlarmScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var slide = false
    @State private var now = Date()
    var body: some View {
        GeometryReader { g in
            ZStack {
                FullBleed(image: Image("bedroom_dawn"))
                Color.black.opacity(0.25).ignoresSafeArea()
                VStack(spacing: 0) {
                    Text(dayLabel(0, "EEEE, MMMM d")).font(.system(size: 21, weight: .semibold)).foregroundStyle(.white).padding(.top, 30)
                    Text(timeText(app.s.alarmHour, app.s.alarmMinute).components(separatedBy: " ").first ?? "6:45")
                        .font(.system(size: 96, weight: .bold)).foregroundStyle(.white)
                    Spacer()
                    LockNotification(title: "Good morning", app: "LOOKS AI · ALARM",
                                     text: "“Small things, done daily,\nbeat big plans done once.”", extra: "Up first: 2-min skin routine")
                        .offset(y: slide ? 0 : -260).opacity(slide ? 1 : 0)
                    Spacer()
                    HStack(spacing: 12) {
                        Button { Haptic.tap(); router.back() } label: {
                            Text("Snooze 9 min").font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
                                .frame(maxWidth: .infinity).frame(height: 64)
                                .background(Capsule().fill(.ultraThinMaterial)).environment(\.colorScheme, .dark)
                        }
                        Button { Haptic.success(); router.replace(.goodMorning) } label: {
                            Text("Stop").font(.system(size: 20, weight: .bold)).foregroundStyle(Color(hex: 0x0A1205))
                                .frame(maxWidth: .infinity).frame(height: 64).background(Capsule().fill(Color(hex: 0xCEF668)))
                        }
                    }
                    .padding(.horizontal, Metrics.side)
                    Text("Stop opens your plan for today").font(.system(size: 14.5)).foregroundStyle(.white.opacity(0.8)).padding(.top, 14).padding(.bottom, 14)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { withAnimation(.spring(response: 0.6, dampingFraction: 0.75).delay(0.5)) { slide = true }; Haptic.medium() }
    }
}

/// An iOS-style notification card on the lock screen.
struct LockNotification: View {
    let title: String
    var app: String? = nil
    let text: String
    var extra: String? = nil
    var time = "now"
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous).fill(Color(hex: 0x111615))
                Image(systemName: "sparkle").font(.system(size: 17, weight: .bold)).foregroundStyle(Color(hex: 0xCEF668))
            }
            .frame(width: 40, height: 40)
            VStack(alignment: .leading, spacing: 3) {
                if let app {
                    HStack { Text(app).font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.7)); Spacer(); Text(time).font(.system(size: 13)).foregroundStyle(.white.opacity(0.6)) }
                }
                Text(title).font(.system(size: app == nil ? 16.5 : 21, weight: .semibold)).foregroundStyle(.white)
                Text(text).font(.system(size: app == nil ? 15 : 18)).foregroundStyle(.white.opacity(0.88))
                if let extra { Text(extra).font(.system(size: 15, weight: .semibold)).foregroundStyle(Color(hex: 0xCEF668)).padding(.top, 2) }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(.ultraThinMaterial))
        .environment(\.colorScheme, .dark)
        .padding(.horizontal, 18)
    }
}

// MARK: - Good morning (Q3)

struct GoodMorningScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    private let wins: [(String, String, String, String, String)] = [
        ("7:00", "2-min skin routine", "Video · 0:25", "rp_skin", "skinam"),
        ("7:30", "Overnight oats", "Already made last night", "oats_jar_chia", "water"),
        ("8:15", "Neck reset", "4 moves · 2 min", "reps_bg", "neck")]
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .top) {
                Palette.bg.ignoresSafeArea()
                VStack {
                    Image("gm_bg").resizable().scaledToFill().frame(width: g.size.width, height: 330 + g.safeAreaInsets.top).clipped()
                    Spacer()
                }
                .ignoresSafeArea(edges: .top)
                LinearGradient(colors: [.clear, Palette.bg], startPoint: UnitPoint(x: 0.5, y: 0.15), endPoint: UnitPoint(x: 0.5, y: 0.42)).ignoresSafeArea()
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 5) {
                            Image(systemName: "alarm.fill").font(.system(size: 11))
                            Text("ALARM STOPPED · \(shortDate("h:mm"))").font(.system(size: 12, weight: .heavy))
                        }
                        .foregroundStyle(Color(hex: 0x0A1205)).padding(.horizontal, 10).frame(height: 28)
                        .background(Capsule().fill(Color(hex: 0xCEF668)))
                        Eyebrow(text: "From Glo").padding(.top, 170).stagger(0)
                        TitleText(text: "Good morning", size: 36).padding(.top, 6).stagger(1)
                        Text("You slept 7 h 40 min. Here are your 3 wins.").font(.system(size: 16.5)).foregroundStyle(Palette.text2).padding(.top, 6).stagger(2)
                        VStack(spacing: 12) {
                            ForEach(Array(wins.enumerated()), id: \.offset) { i, w in
                                let done = app.isDone(w.4)
                                Button { Haptic.success(); withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { app.toggle(w.4) } } label: {
                                    HStack(spacing: 14) {
                                        Image(w.3).resizable().scaledToFill().frame(width: 70, height: 70)
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(w.0).font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.accentText)
                                            Text(w.1).font(.system(size: 18.5, weight: .semibold)).foregroundStyle(Palette.text).strikethrough(done)
                                            Text(w.2).font(.system(size: 14)).foregroundStyle(Palette.text3)
                                        }
                                        Spacer()
                                        RadioDot(on: done, size: 26)
                                    }
                                    .padding(12)
                                    .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.isLight ? Palette.card : Color.white.opacity(0.055)))
                                    .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.isLight ? Palette.outline.opacity(0.6) : Color.white.opacity(0.09)))
                                }
                                .buttonStyle(PressStyle(scale: 0.985))
                                .stagger(3 + i)
                            }
                        }
                        .padding(.top, 16)
                        Text("“Small things, done daily,\nbeat big plans done once.”").font(.system(size: 18, weight: .medium)).foregroundStyle(Palette.text)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(18)
                            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.limeDim.opacity(Palette.isLight ? 0.6 : 0.25)))
                            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.selBorder.opacity(0.45)))
                            .padding(.top, 12).stagger(6)
                        PrimaryButton(title: "Start my morning") { router.home() }.padding(.top, 16).padding(.bottom, 20)
                    }
                    .padding(.horizontal, Metrics.side)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

// MARK: - Evening notifications, lock screen (N1)

struct EveningNotificationsScreen: View {
    @EnvironmentObject var app: AppState
    @EnvironmentObject var router: Router
    @State private var shown = 0
    private var left: Int { Catalog.quests.count - Catalog.quests.filter { app.isDone($0.id) }.count }
    var body: some View {
        GeometryReader { g in
            ZStack {
                PhotoBackdrop(name: "lock_bg2", fraction: 0.9, fade: Color(hex: 0x1F2A16))
                Color.black.opacity(0.15).ignoresSafeArea()
                VStack(spacing: 0) {
                    Text(dayLabel(0, "EEEE, MMMM d")).font(.system(size: 21, weight: .semibold)).foregroundStyle(.white).padding(.top, 30)
                    Text("8:02").font(.system(size: 96, weight: .bold)).foregroundStyle(.white)
                    Spacer()
                    VStack(spacing: 10) {
                        if shown > 0 { LockNotification(title: "\(max(1, min(left, 2))) quests to go", text: "Finish \(max(1, min(left, 2))) more to keep your \(app.liveStreak)-day streak. Both take under 2 minutes.").transition(.move(edge: .top).combined(with: .opacity)) }
                        if shown > 1 { LockNotification(title: "Glo", text: "Nice work today, \(app.firstName). Phone down by 10:30?").transition(.move(edge: .top).combined(with: .opacity)) }
                        if shown > 2 { LockNotification(title: "Dinner was at 6:00", text: "Did you eat the glazed salmon? Tap to tick it.").transition(.move(edge: .top).combined(with: .opacity)) }
                    }
                    .padding(.bottom, 40)
                    Button { router.back() } label: {
                        Capsule().fill(.white).frame(width: 140, height: 5)
                    }
                    .padding(.bottom, 10)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onTapGesture { router.back() }
        .onAppear {
            for k in 1...3 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4 * Double(k)) {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { shown = k }
                    Haptic.tap()
                }
            }
        }
    }
}
