import SwiftUI
import AuthenticationServices
import UIKit

// MARK: - 06 Your first quest: Drink a glass of water

struct FirstQuestScreen: View {
    @EnvironmentObject var app: AppState
    let next: () -> Void
    let later: () -> Void
    @State private var drunk = false
    @State private var bob = false
    @State private var showXP = false

    var body: some View {
        ScreenFrame {
            VStack(spacing: 0) {
                Text("Your first quest · free")
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundStyle(Palette.lime)
                    .padding(.top, 44)
                    .fadeUp()
                TitleText(text: "Drink a glass of water", size: 29, align: .center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .padding(.top, 13)
                    .fadeUp(0.1)
                Text("30 seconds, and your streak starts.")
                    .font(.lxSub)
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 9)
                    .fadeUp(0.2)
                Image("glass")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 209, height: 262)
                    .offset(y: bob ? -4 : 3)
                    .scaleEffect(drunk ? 0.94 : 1)
                    .opacity(drunk ? 0.55 : 1)
                    .padding(.top, 29)
                    .overlay(alignment: .top) {
                        if showXP {
                            XPPill()
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                .offset(y: 40)
                        }
                    }
                XPPill()
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            VStack(spacing: 10) {
                PrimaryButton(title: drunk ? "Nice. +10 XP" : "I drank it", action: drink)
                TextLinkButton(title: "Do it later", action: later)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { bob = true }
        }
    }

    private func drink() {
        guard !drunk else { return }
        Haptic.success()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { drunk = true; showXP = true }
        app.complete("water")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { next() }
    }
}

// MARK: - 07 1 day streak!

struct StreakScreen: View {
    @EnvironmentObject var app: AppState
    let next: () -> Void
    @State private var burst = false
    @State private var flicker = false
    @State private var number = false

    private var days: [String] {
        let f = DateFormatter(); f.dateFormat = "EEE"
        return (0..<7).map { f.string(from: Calendar.current.date(byAdding: .day, value: $0, to: Date()) ?? Date()) }
    }

    var body: some View {
        ScreenFrame {
            VStack(spacing: 0) {
                Image("flame")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 353, height: 252)
                    .scaleEffect(burst ? (flicker ? 1.015 : 1) : 0.3, anchor: .bottom)
                    .opacity(burst ? 1 : 0)
                    .padding(.top, -3)
                Text("\(max(1, app.liveStreak)) day streak!")
                    .font(.system(size: 39, weight: .bold))
                    .tracking(-1.3)
                    .foregroundStyle(.white)
                    .scaleEffect(number ? 1 : 0.4)
                    .opacity(number ? 1 : 0)
                    .padding(.top, -6)
                Text("First quest done before paying a cent.")
                    .font(.lxSub)
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 11)
                XPPill()
                    .padding(.top, 15)
                weekCard
                    .padding(.top, 17)
                freezeCard
                    .padding(.top, 12)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            PrimaryButton(title: "Keep it going", action: next)
        }
        .onAppear {
            Haptic.success()
            withAnimation(.spring(response: 0.55, dampingFraction: 0.55)) { burst = true }
            withAnimation(.spring(response: 0.45, dampingFraction: 0.5).delay(0.35)) { number = true }
            withAnimation(.easeInOut(duration: 0.45).repeatForever(autoreverses: true).delay(0.6)) { flicker = true }
        }
    }

    private var weekCard: some View {
        HStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, d in
                VStack(spacing: 15) {
                    Text(d)
                        .font(.system(size: 13.5, weight: i == 0 ? .bold : .regular))
                        .foregroundStyle(i == 0 ? Palette.lime : Palette.text2)
                    if i == 0 {
                        CheckBadge(size: 30)
                    } else {
                        Circle()
                            .stroke(Palette.radio, style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
                            .frame(width: 30, height: 30)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 10)
        .frame(height: 85)
        .background(CardBackground())
    }

    private var freezeCard: some View {
        HStack(spacing: 0) {
            LXIcon(kind: .snowflake, size: 26, color: Palette.teal, weight: 2)
                .padding(.leading, 23)
            VStack(alignment: .leading, spacing: 3) {
                Text("1 streak freeze a week.")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                Text("Miss a day, keep your streak.")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.text2)
            }
            .padding(.leading, 15)
            Spacer()
        }
        .frame(height: 64)
        .background(CardBackground())
    }
}

// MARK: - 07b Want one tip each morning?

struct MorningTipScreen: View {
    @EnvironmentObject var app: AppState
    let next: () -> Void
    @State private var sunUp = false
    @State private var picking = false
    @State private var time = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: Date()) ?? Date()

    private var hm: (Int, Int) {
        let c = Calendar.current.dateComponents([.hour, .minute], from: time)
        return (c.hour ?? 8, c.minute ?? 0)
    }

    var body: some View {
        ScreenFrame {
            VStack(spacing: 0) {
                Image("sunrise")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 116)
                    .offset(y: sunUp ? 0 : 26)
                    .opacity(sunUp ? 1 : 0)
                    .padding(.top, 51)
                TitleText(text: "Want one tip\neach morning?", size: 34, align: .center)
                    .padding(.top, 34)
                    .fadeUp(0.35)
                Text("One short tip and today's quests.\nNothing else.")
                    .font(.system(size: 15.5))
                    .foregroundStyle(Palette.text2)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.top, 12)
                    .fadeUp(0.45)
                HStack(spacing: 0) {
                    LXIcon(kind: .clock, size: 19, color: Color(hex: 0x9DA8A7), weight: 1.8)
                        .padding(.leading, 19)
                    Text("Reminder time")
                        .font(.system(size: 15.5, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.leading, 12)
                    Spacer()
                    Button {
                        Haptic.tap(); picking = true
                    } label: {
                        HStack(spacing: 9) {
                            Text(timeText(hm.0, hm.1))
                                .font(.system(size: 17.5, weight: .bold))
                                .foregroundStyle(Palette.lime)
                                .monospacedDigit()
                            LXIcon(kind: .chevronsUpDown, size: 15, color: Palette.text2, weight: 2)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 40)
                        .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Color(hex: 0x1E2423)))
                    }
                    .buttonStyle(PressStyle())
                    .padding(.trailing, 15)
                    .accessibilityLabel("Reminder time, \(timeText(hm.0, hm.1))")
                }
                .frame(height: 72)
                .background(CardBackground())
                .padding(.top, 28)
                .fadeUp(0.55)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            VStack(spacing: 10) {
                PrimaryButton(title: "Yes, remind me") {
                    app.setTip(on: true, hour: hm.0, minute: hm.1); next()
                }
                TextLinkButton(title: "Not now") {
                    app.setTip(on: false, hour: hm.0, minute: hm.1); next()
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.9, dampingFraction: 0.8)) { sunUp = true }
        }
        .sheet(isPresented: $picking) {
            VStack(spacing: 8) {
                Text("Reminder time")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.top, 18)
                DatePicker("", selection: $time, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                PrimaryButton(title: "Done") { picking = false }
                    .padding(.horizontal, Metrics.side)
            }
            .presentationDetents([.height(340)])
            .presentationBackground(Palette.card)
            .preferredColorScheme(.dark)
        }
    }
}

// MARK: - 08 Save your plan

struct SavePlanScreen: View {
    let next: () -> Void
    @StateObject private var apple = AppleSignIn()

    private let rows: [(IconKind, String, String)] = [
        (.bottle, "Skin", "2 quests a day"),
        (.posture, "Posture", "2 resets a day"),
        (.waves, "Hair", "3 times a week"),
        (.drop, "Water", "2 litres a day"),
    ]

    var body: some View {
        ScreenFrame {
            VStack(spacing: 0) {
                Image("logo")
                    .resizable()
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.top, 21)
                    .fadeUp()
                TitleText(text: "Save your plan", size: 31, align: .center)
                    .padding(.top, 18)
                    .fadeUp(0.08)
                Text("Keep your streak and quests safe.")
                    .font(.lxSub)
                    .foregroundStyle(Palette.text2)
                    .padding(.top, 10)
                    .fadeUp(0.14)
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.offset) { i, r in
                        HStack(spacing: 0) {
                            LXIcon(kind: r.0, size: 20, color: Palette.teal, weight: 1.8)
                                .frame(width: 22)
                            Text(r.1)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.leading, 11)
                            Spacer()
                            Text(r.2)
                                .font(.system(size: 14.5))
                                .foregroundStyle(Palette.text2)
                        }
                        .frame(height: 49.5)
                        if i < rows.count - 1 {
                            Rectangle().fill(Palette.divider).frame(height: 1)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 2)
                .background(CardBackground())
                .padding(.top, 24)
                .fadeUp(0.2)
            }
            .frame(maxWidth: .infinity)
        } footer: {
            VStack(spacing: 11) {
                Button {
                    Haptic.tap()
                    apple.start { next() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 19, weight: .semibold))
                        Text("Sign in with Apple")
                            .font(.system(size: 16.5, weight: .semibold))
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: Metrics.buttonHeight)
                    .background(Capsule().fill(Color.white))
                }
                .buttonStyle(PressStyle())
                Button {
                    Haptic.tap(); next()
                } label: {
                    HStack(spacing: 10) {
                        LXIcon(kind: .mail, size: 20, color: .white, weight: 1.8)
                        Text("Use email instead")
                            .font(.system(size: 16.5, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: Metrics.buttonHeight)
                    .overlay(Capsule().strokeBorder(Palette.outline, lineWidth: 1.2))
                }
                .buttonStyle(PressStyle())
                Text("Takes 2 seconds. No name needed.")
                    .font(.lxSmall)
                    .foregroundStyle(Palette.text3)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
            }
        }
    }
}

/// Asks Apple for a sign-in. Until the app has the Sign in with Apple capability and a backend,
/// any answer (or an error) simply moves on, and the plan stays saved on this phone.
final class AppleSignIn: NSObject, ObservableObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    private var done: (() -> Void)?

    func start(_ then: @escaping () -> Void) {
        done = then
        let req = ASAuthorizationAppleIDProvider().createRequest()
        req.requestedScopes = []
        let c = ASAuthorizationController(authorizationRequests: [req])
        c.delegate = self
        c.presentationContextProvider = self
        c.performRequests()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        finish()
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        finish()
    }

    private func finish() {
        DispatchQueue.main.async { [weak self] in
            self?.done?()
            self?.done = nil
        }
    }

    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return scenes.flatMap { $0.windows }.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}

// MARK: - 09 Paywall: Become the after

struct PaywallScreen: View {
    @EnvironmentObject var app: AppState
    let close: () -> Void
    let start: () -> Void
    @State private var restoreNote = false

    var body: some View {
        GeometryReader { geo in
            let photoH = max(280, geo.size.height + geo.safeAreaInsets.top - 330)
            ZStack(alignment: .top) {
                Palette.bg.ignoresSafeArea()
                FaceSlider(height: photoH)
                    .frame(height: photoH)
                    .ignoresSafeArea(edges: .top)
                VStack(spacing: 0) {
                    HStack {
                        Spacer()
                        Button {
                            Haptic.tap(); close()
                        } label: {
                            ZStack {
                                Circle().fill(Color(hex: 0x1A1E1D, opacity: 0.85))
                                LXIcon(kind: .xmark, size: 15, color: .white, weight: 2.2)
                            }
                            .frame(width: 30, height: 30)
                        }
                        .buttonStyle(PressStyle(scale: 0.9))
                        .accessibilityLabel("Close")
                    }
                    .padding(.top, 2)
                    Spacer()
                    bottom
                }
                .padding(.horizontal, Metrics.side)
            }
        }
        .alert("Nothing to restore yet", isPresented: $restoreNote) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Purchases arrive when the App Store version is set up.")
        }
    }

    private var bottom: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Image("l_mark").resizable().scaledToFit().frame(width: 17, height: 16)
                Text("Looks AI Plus")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.lime)
            }
            TitleText(text: "Become the after", size: 33, align: .center)
                .padding(.top, 9)
            VStack(spacing: 8) {
                plan(id: "yearly", title: "Yearly", sub: "$0.77 a week", price: "$39.99", badge: "Best value", height: 69)
                plan(id: "monthly", title: "Monthly", sub: nil, price: "$9.99", badge: nil, height: 56.5)
            }
            .padding(.top, 18)
            PrimaryButton(title: "Start my glow-up", action: start)
                .padding(.top, 17)
            Text("Cancel in 2 taps. No hidden fees.")
                .font(.lxSmall)
                .foregroundStyle(Palette.text3)
                .padding(.top, 15)
            HStack(spacing: 10) {
                Button("Restore") { restoreNote = true }
                Text("·")
                Text("Terms")
                Text("·")
                Text("Privacy")
            }
            .font(.system(size: 13.5))
            .foregroundStyle(Color(hex: 0xBDC3C3))
            .buttonStyle(.plain)
            .padding(.top, 14)
            .padding(.bottom, 8)
        }
    }

    private func plan(id: String, title: String, sub: String?, price: String, badge: String?, height: CGFloat) -> some View {
        let on = app.s.planPick == id
        return Button {
            Haptic.tap(); app.s.planPick = id
        } label: {
            HStack(spacing: 0) {
                RadioDot(on: on, size: 22)
                    .padding(.leading, 17)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.white)
                    if let sub {
                        Text(sub)
                            .font(.system(size: 12.5))
                            .foregroundStyle(Palette.text2)
                    }
                }
                .padding(.leading, 13)
                if let badge {
                    Text(badge)
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundStyle(Palette.limeText)
                        .padding(.horizontal, 9)
                        .frame(height: 22)
                        .background(Capsule().fill(Palette.lime))
                        .padding(.leading, 13)
                        .offset(y: -3)
                }
                Spacer()
                Text(price)
                    .font(.system(size: 17.5, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.trailing, 17)
            }
            .frame(height: height)
            .background(CardBackground(selected: on))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel("\(title), \(price)")
    }
}

/// Day 1 and Week 8 photos with a line you can drag. It starts in the middle, like the Figma.
struct FaceSlider: View {
    var height: CGFloat
    @State private var split: CGFloat = 0.5
    @State private var demoDone = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                Image("face_day1")
                    .resizable().scaledToFill()
                    .frame(width: w, height: height).clipped()
                Image("face_week8")
                    .resizable().scaledToFill()
                    .frame(width: w, height: height).clipped()
                    .mask(alignment: .leading) {
                        Rectangle().frame(width: w * (1 - split)).offset(x: w * split)
                    }
                Rectangle()
                    .fill(Color.white.opacity(0.55))
                    .frame(width: 1, height: height)
                    .offset(x: w * split)
                LinearGradient(colors: [Palette.bg.opacity(0), Palette.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 110)
                    .offset(y: height - 110)
                HStack {
                    tag("Day 1", color: .white, border: Color(hex: 0x5A6160))
                    Spacer()
                    tag("Week 8", color: Palette.lime, border: Color(hex: 0x3B4A1E))
                }
                .padding(.horizontal, Metrics.side)
                .offset(y: height - 71)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                split = min(0.98, max(0.02, v.location.x / w))
            })
        }
        .frame(height: height)
        .clipped()
        .accessibilityElement()
        .accessibilityLabel("Day 1 and Week 8 photos. Drag to compare.")
        .onAppear {
            guard !demoDone else { return }
            demoDone = true
            withAnimation(.easeInOut(duration: 1.0).delay(0.5)) { split = 0.2 }
            withAnimation(.easeInOut(duration: 1.3).delay(1.6)) { split = 0.8 }
            withAnimation(.easeInOut(duration: 0.9).delay(3.0)) { split = 0.5 }
        }
    }

    private func tag(_ t: String, color: Color, border: Color) -> some View {
        Text(t)
            .font(.system(size: 13.5, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(Capsule().fill(Color.black.opacity(0.25)))
            .overlay(Capsule().strokeBorder(border, lineWidth: 1))
    }
}
