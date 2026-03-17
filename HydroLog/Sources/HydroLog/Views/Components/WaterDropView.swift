import SwiftUI

// MARK: - Wave Shape
/// A sine-wave water surface that fills from the bottom.
struct WaterWaveShape: Shape {
    var fillLevel: CGFloat   // 0.0 (empty) → 1.0 (full)
    var phase: Double        // radians, driven by animation
    var amplitude: CGFloat = 7
    var frequency: CGFloat = 1.6

    var animatableData: AnimatablePair<CGFloat, Double> {
        get { AnimatablePair(fillLevel, phase) }
        set { fillLevel = newValue.first; phase = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        // Clamp so wave always fits in the rect
        let level = min(max(fillLevel, 0), 1)
        let waterY = rect.height * (1.0 - level)

        // Reduce amplitude near extremes (looks weird at 0% or 100%)
        let nearEdge = min(level * 6, 1.0) * min((1.0 - level) * 6, 1.0)
        let amp = amplitude * nearEdge

        path.move(to: CGPoint(x: 0, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: waterY))

        let steps: CGFloat = 2  // px per step — performance/quality balance
        var x: CGFloat = 0
        while x <= rect.width {
            let angle = Double(x / rect.width) * Double(frequency) * 2 * .pi + phase
            let y = waterY + CGFloat(sin(angle)) * amp
            path.addLine(to: CGPoint(x: x, y: y))
            x += steps
        }

        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.closeSubpath()
        return path
    }
}

// MARK: - Celebration Particles
private struct CelebrationParticle: View {
    let index: Int
    let animate: Bool

    private var angle: Double { Double(index) * (360.0 / 12.0) }

    var body: some View {
        Circle()
            .fill(index % 3 == 0 ? DS.Colors.cyanLight : DS.Colors.crystalBlue)
            .frame(width: animate ? CGFloat.random(in: 5...10) : 5,
                   height: animate ? CGFloat.random(in: 5...10) : 5)
            .offset(y: animate ? -CGFloat.random(in: 70...110) : 0)
            .rotationEffect(.degrees(angle))
            .opacity(animate ? 0 : 1)
            .animation(
                .spring(response: 0.6, dampingFraction: 0.5)
                    .delay(Double(index) * 0.03),
                value: animate
            )
    }
}

// MARK: - Water Drop View (HERO)
struct WaterDropView: View {
    let progress: Double        // 0.0 → 1.0
    let currentOz: Double
    let goalOz: Double
    let diameter: CGFloat

    @State private var displayLevel: CGFloat = 0
    @State private var wavePhase: Double = 0
    @State private var wavePhase2: Double = .pi
    @State private var goalReached: Bool = false
    @State private var celebrateScale: CGFloat = 1.0
    @State private var celebrateOpacity: Double = 0
    @State private var ripple: Bool = false

    var body: some View {
        ZStack {
            // -- Celebration particles (behind the circle)
            if goalReached {
                ZStack {
                    ForEach(0..<12, id: \.self) { i in
                        CelebrationParticle(index: i, animate: celebrateOpacity > 0)
                    }
                }
                .frame(width: diameter, height: diameter)
            }

            // -- Outer glow ring
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [DS.Colors.crystalBlue.opacity(0.6), DS.Colors.cyanLight.opacity(0.3)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2.5
                )
                .frame(width: diameter, height: diameter)
                .shadow(color: DS.Colors.crystalBlue.opacity(goalReached ? 0.6 : 0.2),
                        radius: goalReached ? 24 : 10, x: 0, y: 0)

            // -- Background circle
            Circle()
                .fill(DS.Colors.cardSurface)
                .frame(width: diameter - 5, height: diameter - 5)

            // -- Wave fill (front layer — lighter, faster)
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                WaterWaveShape(fillLevel: displayLevel, phase: t * 1.8, amplitude: 8, frequency: 1.5)
                    .fill(DS.Colors.waterGradSimple)
                    .clipShape(Circle())
                    .frame(width: diameter - 5, height: diameter - 5)
            }

            // -- Wave fill (back layer — darker, slower, phase offset)
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                WaterWaveShape(fillLevel: displayLevel, phase: t * 1.1 + .pi * 0.7, amplitude: 6, frequency: 1.2)
                    .fill(DS.Colors.crystalBlue.opacity(0.45))
                    .clipShape(Circle())
                    .frame(width: diameter - 5, height: diameter - 5)
            }

            // -- Ripple ring on add
            Circle()
                .strokeBorder(DS.Colors.crystalBlue.opacity(ripple ? 0 : 0.5),
                              lineWidth: ripple ? 1 : 4)
                .frame(width: ripple ? diameter + 40 : diameter)
                .animation(.easeOut(duration: 0.6), value: ripple)

            // -- Text overlay
            VStack(spacing: 4) {
                // Percentage
                Text("\(Int(min(progress * 100, 100)))%")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 6, x: 0, y: 2)
                    .contentTransition(.numericText())

                // oz display
                Text(String(format: "%.0f / %.0f oz", currentOz, goalOz))
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.80))
                    .contentTransition(.numericText())

                if goalReached {
                    Text("Goal hit!")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(DS.Colors.teal)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(celebrateScale)
        }
        .frame(width: diameter + 40, height: diameter + 40)
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.75).delay(0.1)) {
                displayLevel = CGFloat(min(progress, 1.0))
            }
            checkGoal()
        }
        .onChange(of: progress) { oldVal, newVal in
            let wasGoal = oldVal >= 1.0
            let isGoal = newVal >= 1.0

            withAnimation(.spring(response: 0.55, dampingFraction: 0.65)) {
                displayLevel = CGFloat(min(newVal, 1.0))
            }

            // Ripple on any add
            triggerRipple()

            // Celebrate on reaching goal
            if isGoal && !wasGoal {
                triggerCelebration()
            }
            checkGoal()
        }
    }

    private func checkGoal() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            goalReached = progress >= 1.0
        }
    }

    private func triggerRipple() {
        ripple = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            ripple = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                ripple = false
            }
        }
    }

    private func triggerCelebration() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)

        withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
            celebrateScale = 1.08
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                celebrateScale = 1.0
            }
        }

        withAnimation(.easeOut(duration: 0.1)) {
            celebrateOpacity = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(.easeIn(duration: 0.4)) {
                celebrateOpacity = 0
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ZStack {
        DS.Colors.oceanBg.ignoresSafeArea()
        VStack(spacing: 40) {
            WaterDropView(progress: 0.65, currentOz: 42, goalOz: 64, diameter: 230)
            WaterDropView(progress: 1.0, currentOz: 64, goalOz: 64, diameter: 180)
        }
    }
}
