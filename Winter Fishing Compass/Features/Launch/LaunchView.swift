import SwiftUI

struct CompassAnimationView: View {
    @State private var rotation: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var snowflakeRotation: Double = 0
    @State private var glowOpacity: Double = 0.3
    @State private var needleAngle: Double = 0
    @State private var ringScale: CGFloat = 0.85
    let size: CGFloat
    let showTitle: Bool
    
    init(size: CGFloat = 160, showTitle: Bool = true) {
        self.size = size
        self.showTitle = showTitle
    }
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("iceTeal").opacity(0.2), Color("deepNavy").opacity(0.01)],
                            center: .center, startRadius: size * 0.2, endRadius: size * 0.7
                        )
                    )
                    .frame(width: size * 1.4, height: size * 1.4)
                    .scaleEffect(pulseScale)
                    .opacity(glowOpacity)
                
                ForEach(0..<6, id: \.self) { i in
                    snowflakeArm
                        .rotationEffect(.degrees(Double(i) * 60 + snowflakeRotation))
                }
                .frame(width: size * 1.1, height: size * 1.1)
                
                Circle()
                    .stroke(Color("steelBlue").opacity(0.3), lineWidth: 2)
                    .frame(width: size, height: size)
                    .scaleEffect(ringScale)
                
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [Color("iceTeal"), Color("goldenAmber"), Color("softLavender"), Color("iceTeal")],
                            center: .center
                        ),
                        lineWidth: 3
                    )
                    .frame(width: size * 0.88, height: size * 0.88)
                    .rotationEffect(.degrees(rotation))
                
                ForEach(0..<12, id: \.self) { i in
                    let isMajor = i % 3 == 0
                    Rectangle()
                        .fill(isMajor ? Color("goldenAmber") : Color("steelBlue").opacity(0.5))
                        .frame(width: isMajor ? 2.5 : 1, height: isMajor ? 12 : 7)
                        .offset(y: -size * 0.38)
                        .rotationEffect(.degrees(Double(i) * 30))
                }
                
                ForEach(0..<4, id: \.self) { i in
                    let dirs = ["N", "E", "S", "W"]
                    Text(dirs[i])
                        .font(.customFont(.customBlack, size: size * 0.07))
                        .foregroundColor(i == 0 ? Color("coralRed") : Color("frostWhite"))
                        .offset(y: -size * 0.30)
                        .rotationEffect(.degrees(Double(i) * 90))
                }
                
                compassNeedle
                    .frame(width: size * 0.6, height: size * 0.6)
                    .rotationEffect(.degrees(needleAngle))
                
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color("goldenAmber"), Color("warmOrange")],
                            center: .center, startRadius: 0, endRadius: size * 0.04
                        )
                    )
                    .frame(width: size * 0.08, height: size * 0.08)
                    .shadow(color: Color("goldenAmber").opacity(0.5), radius: 4)
            }
            .frame(width: size * 1.4, height: size * 1.4)
            
            if showTitle {
                VStack(spacing: 4) {
                    Text("Winter Fishing")
                        .font(.customFont(.customBlack, size: 26))
                        .foregroundColor(Color("frostWhite"))
                    Text("COMPASS")
                        .font(.customFont(.customBold, size: 14))
                        .foregroundColor(Color("iceTeal"))
                        .kerning(6)
                }
            }
        }
        .onAppear { startAnimations() }
    }
    
    private var snowflakeArm: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            Path { path in
                let armLength = geo.size.width * 0.35
                path.move(to: center)
                path.addLine(to: CGPoint(x: center.x, y: center.y - armLength))
                
                let branchY = center.y - armLength * 0.6
                path.move(to: CGPoint(x: center.x, y: branchY))
                path.addLine(to: CGPoint(x: center.x - armLength * 0.15, y: branchY - armLength * 0.12))
                path.move(to: CGPoint(x: center.x, y: branchY))
                path.addLine(to: CGPoint(x: center.x + armLength * 0.15, y: branchY - armLength * 0.12))
                
                let branchY2 = center.y - armLength * 0.35
                path.move(to: CGPoint(x: center.x, y: branchY2))
                path.addLine(to: CGPoint(x: center.x - armLength * 0.1, y: branchY2 - armLength * 0.08))
                path.move(to: CGPoint(x: center.x, y: branchY2))
                path.addLine(to: CGPoint(x: center.x + armLength * 0.1, y: branchY2 - armLength * 0.08))
            }
            .stroke(Color("iceTeal").opacity(0.12), lineWidth: 0.8)
        }
    }
    
    private var compassNeedle: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let length = geo.size.width * 0.42
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: center.x, y: center.y - length))
                    path.addLine(to: CGPoint(x: center.x - 4, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + 4, y: center.y))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(colors: [Color("coralRed"), Color("warmOrange")], startPoint: .top, endPoint: .bottom)
                )
                
                Path { path in
                    path.move(to: CGPoint(x: center.x, y: center.y + length))
                    path.addLine(to: CGPoint(x: center.x - 4, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + 4, y: center.y))
                    path.closeSubpath()
                }
                .fill(
                    LinearGradient(colors: [Color("steelBlue"), Color("paleIce")], startPoint: .bottom, endPoint: .top)
                )
            }
        }
    }
    
    private func startAnimations() {
        withAnimation(.linear(duration: 20).repeatForever(autoreverses: false)) {
            rotation = 360
        }
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            pulseScale = 1.15
        }
        withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
            snowflakeRotation = -360
        }
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            glowOpacity = 0.6
        }
        withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            needleAngle = 15
        }
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            ringScale = 1.0
        }
    }
}

struct LaunchView: View {
    @EnvironmentObject var coordinator: CompassCoordinator
    @State private var appeared = false
    @State private var fadeOut = false
    
    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer()
                CompassAnimationView(size: 140)
                    .scaleEffect(appeared ? 1 : 0.6)
                    .opacity(appeared ? 1 : 0)
                Spacer()
                
                Text("Preparing your tools...")
                    .font(.customFont(.customRegular, size: 13))
                    .foregroundColor(Color("steelBlue"))
                    .padding(.bottom, 50)
                    .opacity(appeared ? 1 : 0)
            }
        }
        .opacity(fadeOut ? 0 : 1)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) { appeared = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
                withAnimation(.easeIn(duration: 0.4)) { fadeOut = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    let dm = DataManager.shared
                    if dm.profile.onboardingCompleted {
                        coordinator.navigate(to: .main)
                    } else {
                        coordinator.navigate(to: .welcome)
                    }
                }
            }
        }
    }
}
