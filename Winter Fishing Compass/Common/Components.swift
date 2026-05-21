import SwiftUI

// MARK: - TexturedButton (primary action)

struct TexturedButton: View {
    let title: String
    let icon: String?
    let accent: Color
    let action: () -> Void
    @State private var isPressed = false
    
    init(_ title: String, icon: String? = nil, accent: Color = Color("goldenAmber"), action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.accent = accent; self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let ic = icon {
                    Image(systemName: ic)
                        .font(.system(size: 14, weight: .bold))
                }
                Text(title)
                    .font(.customFont(.customBold, size: 15))
            }
            .foregroundColor(Color("deepNavy"))
            .padding(.horizontal, 22)
            .padding(.vertical, 13)
            .background(buttonBG)
            .shadow(color: accent.opacity(isPressed ? 0.2 : 0.45), radius: isPressed ? 2 : 9, x: 0, y: isPressed ? 1 : 4)
            .scaleEffect(isPressed ? 0.965 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PressStyle(isPressed: $isPressed))
    }
    
    private var buttonBG: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                .fill(accent)
            
            // GRAIN — overlay blend makes it visible on any color
            ButtonTextureOverlay()
                .clipShape(RoundedRectangle(cornerRadius: AppDimensions.buttonCorner))
            
            // Top highlight bevel
            RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                .fill(LinearGradient(
                    stops: [
                        .init(color: .white.opacity(0.38), location: 0),
                        .init(color: .white.opacity(0.14), location: 0.3),
                        .init(color: .clear,               location: 0.55),
                        .init(color: .black.opacity(0.1),  location: 1)
                    ],
                    startPoint: .top, endPoint: .bottom
                ))
            
            // Edge stroke: bright top-left, dark bottom-right
            RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                .strokeBorder(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.5),  location: 0),
                            .init(color: .white.opacity(0.08), location: 0.4),
                            .init(color: .black.opacity(0.3),  location: 1)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        }
    }
}

// MARK: - CompactTexturedButton

struct CompactTexturedButton: View {
    let title: String
    let icon: String?
    let accent: Color
    let action: () -> Void
    @State private var isPressed = false
    
    init(_ title: String, icon: String? = nil, accent: Color = Color("goldenAmber"), action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.accent = accent; self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let ic = icon {
                    Image(systemName: ic).font(.system(size: 11, weight: .bold))
                }
                Text(title).font(.customFont(.customBold, size: 12))
            }
            .foregroundColor(Color("deepNavy"))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                        .fill(accent)
                    ButtonTextureOverlay()
                        .clipShape(RoundedRectangle(cornerRadius: AppDimensions.smallCorner))
                    RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                        .fill(LinearGradient(
                            stops: [
                                .init(color: .white.opacity(0.32), location: 0),
                                .init(color: .clear,               location: 0.5),
                                .init(color: .black.opacity(0.1),  location: 1)
                            ],
                            startPoint: .top, endPoint: .bottom
                        ))
                    RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                        .strokeBorder(
                            LinearGradient(colors: [.white.opacity(0.4), .black.opacity(0.2)],
                                           startPoint: .top, endPoint: .bottom),
                            lineWidth: 0.7
                        )
                }
            )
            .shadow(color: accent.opacity(0.35), radius: 4, y: 2)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PressStyle(isPressed: $isPressed))
    }
}

// MARK: - OutlineButton

struct OutlineButton: View {
    let title: String
    let icon: String?
    let accent: Color
    let action: () -> Void
    @State private var isPressed = false
    
    init(_ title: String, icon: String? = nil, accent: Color = Color("steelBlue"), action: @escaping () -> Void) {
        self.title = title; self.icon = icon; self.accent = accent; self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let ic = icon {
                    Image(systemName: ic).font(.system(size: 12, weight: .semibold))
                }
                Text(title).font(.customFont(.customMedium, size: 13))
            }
            .foregroundColor(accent)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                        .fill(Color("deepNavy").opacity(0.55))
                    ButtonTextureOverlay()
                        .clipShape(RoundedRectangle(cornerRadius: AppDimensions.buttonCorner))
                        .opacity(0.6)
                    RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                        .fill(accent.opacity(0.06))
                    RoundedRectangle(cornerRadius: AppDimensions.buttonCorner)
                        .strokeBorder(
                            LinearGradient(
                                stops: [
                                    .init(color: accent.opacity(0.65), location: 0),
                                    .init(color: accent.opacity(0.18), location: 1)
                                ],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(PressStyle(isPressed: $isPressed))
    }
}

// MARK: - Press style helper

private struct PressStyle: ButtonStyle {
    @Binding var isPressed: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { v in isPressed = v }
    }
}

// MARK: - BackButton

struct BackButton: View {
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color("iceTeal").opacity(0.14))
                    ButtonTextureOverlay()
                        .clipShape(Circle())
                        .opacity(0.7)
                    Circle()
                        .strokeBorder(Color("iceTeal").opacity(0.35), lineWidth: 0.7)
                    Image(systemName: "chevron.left")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color("iceTeal"))
                }
                .frame(width: 28, height: 28)
                Text("Back")
                    .font(.customFont(.customMedium, size: 15))
                    .foregroundColor(Color("iceTeal"))
            }
        }
    }
}

// MARK: - ScoreGauge

struct ScoreGauge: View {
    let score: Int
    let maxScore: Int
    let accentColor: Color
    let label: String
    
    init(score: Int, max: Int = 100, accent: Color = Color("goldenAmber"), label: String = "Score") {
        self.score = score; self.maxScore = max; self.accentColor = accent; self.label = label
    }
    
    var body: some View {
        ZStack {
            Circle()
                .fill(Color("deepNavy").opacity(0.6))
            ButtonTextureOverlay().clipShape(Circle()).opacity(0.5)
            Circle().strokeBorder(Color("deepNavy").opacity(0.8), lineWidth: 11)
            Circle().strokeBorder(accentColor.opacity(0.1), lineWidth: 11)
            Circle()
                .trim(from: 0, to: CGFloat(score) / CGFloat(maxScore))
                .stroke(
                    AngularGradient(colors: [accentColor.opacity(0.6), accentColor, accentColor],
                                    center: .center),
                    style: StrokeStyle(lineWidth: 11, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: accentColor.opacity(0.5), radius: 5)
            
            VStack(spacing: 1) {
                Text("\(score)")
                    .font(.customFont(.customBlack, size: 30))
                    .foregroundColor(Color("frostWhite"))
                Text(label)
                    .font(.customFont(.customRegular, size: 10))
                    .foregroundColor(Color("paleIce"))
                    .kerning(1)
            }
        }
        .frame(width: 98, height: 98)
    }
}

// MARK: - SectionHeader

struct SectionHeader: View {
    let title: String
    let icon: String?
    
    init(_ title: String, icon: String? = nil) {
        self.title = title; self.icon = icon
    }
    
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Capsule()
                    .fill(LinearGradient(
                        colors: [Color("iceTeal"), Color("iceTeal").opacity(0.15)],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 3, height: 18)
                ButtonTextureOverlay()
                    .clipShape(Capsule())
                    .frame(width: 3, height: 18)
                    .opacity(0.5)
            }
            
            if let ic = icon {
                Image(systemName: ic)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color("iceTeal"))
            }
            Text(title.uppercased())
                .font(.customFont(.customBold, size: 11))
                .foregroundColor(Color("frostWhite"))
                .kerning(1.4)
            Spacer()
        }
        .padding(.top, 8)
    }
}

// MARK: - InfoRow

struct InfoRow: View {
    let label: String
    let value: String
    let accent: Color
    
    init(_ label: String, value: String, accent: Color = Color("paleIce")) {
        self.label = label; self.value = value; self.accent = accent
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.customFont(.customRegular, size: 13))
                .foregroundColor(Color("steelBlue"))
            Spacer()
            Text(value)
                .font(.customFont(.customMedium, size: 13))
                .foregroundColor(accent)
        }
        .padding(.vertical, 2)
        .overlay(
            Rectangle()
                .fill(Color("steelBlue").opacity(0.07))
                .frame(height: 0.5),
            alignment: .bottom
        )
    }
}

// MARK: - ChipSelector

struct ChipSelector<T: Identifiable & Hashable>: View {
    let items: [T]
    @Binding var selected: T
    let label: (T) -> String
    let accent: Color
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(items) { item in
                    let isSel = item.id == selected.id
                    Button { selected = item } label: {
                        HStack(spacing: 4) {
                            if isSel {
                                Circle().fill(Color("deepNavy")).frame(width: 4, height: 4)
                            }
                            Text(label(item))
                                .font(.customFont(isSel ? .customBold : .customRegular, size: 12))
                                .foregroundColor(isSel ? Color("deepNavy") : Color("paleIce").opacity(0.75))
                        }
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .background(chipBG(selected: isSel, accent: accent))
                    }
                }
            }
            .padding(.horizontal, 2).padding(.vertical, 2)
        }
    }
    
    private func chipBG(selected: Bool, accent: Color) -> some View {
        ZStack {
            if selected {
                Capsule().fill(accent)
                ButtonTextureOverlay().clipShape(Capsule())
                Capsule().fill(LinearGradient(
                    stops: [.init(color: .white.opacity(0.35), location: 0),
                            .init(color: .clear, location: 0.55),
                            .init(color: .black.opacity(0.08), location: 1)],
                    startPoint: .top, endPoint: .bottom
                ))
                Capsule().strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.45), .clear], startPoint: .top, endPoint: .bottom),
                    lineWidth: 0.7
                )
            } else {
                Capsule().fill(Color("deepNavy").opacity(0.45))
                ButtonTextureOverlay().clipShape(Capsule()).opacity(0.6)
                Capsule().strokeBorder(accent.opacity(0.28), lineWidth: 0.8)
            }
        }
    }
}

// MARK: - MultiChipSelector

struct MultiChipSelector<T: Identifiable & Hashable>: View {
    let items: [T]
    @Binding var selected: [T]
    let label: (T) -> String
    let accent: Color
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(items) { item in
                    let isSel = selected.contains(where: { $0.id == item.id })
                    Button {
                        if isSel { selected.removeAll { $0.id == item.id } }
                        else { selected.append(item) }
                    } label: {
                        HStack(spacing: 4) {
                            if isSel {
                                Image(systemName: "checkmark").font(.system(size: 8, weight: .black))
                                    .foregroundColor(Color("deepNavy"))
                            }
                            Text(label(item))
                                .font(.customFont(isSel ? .customBold : .customRegular, size: 12))
                                .foregroundColor(isSel ? Color("deepNavy") : Color("paleIce").opacity(0.75))
                        }
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(
                            ZStack {
                                Capsule().fill(isSel ? accent : Color("deepNavy").opacity(0.45))
                                ButtonTextureOverlay().clipShape(Capsule())
                                if isSel {
                                    Capsule().fill(LinearGradient(
                                        stops: [.init(color: .white.opacity(0.3), location: 0), .init(color: .clear, location: 0.5)],
                                        startPoint: .top, endPoint: .bottom
                                    ))
                                }
                                Capsule().strokeBorder(isSel ? Color.white.opacity(0.25) : accent.opacity(0.25), lineWidth: 0.7)
                            }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - StepperRow

struct StepperRow: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String
    let accent: Color
    
    init(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double = 0.5, unit: String = "", accent: Color = Color("goldenAmber")) {
        self.title = title; self._value = value; self.range = range; self.step = step; self.unit = unit; self.accent = accent
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(.customFont(.customRegular, size: 13))
                .foregroundColor(Color("steelBlue"))
            Spacer()
            HStack(spacing: 10) {
                stepBtn(minus: true, active: value > range.lowerBound) {
                    if value - step >= range.lowerBound { value -= step }
                }
                Text("\(String(format: step >= 1 ? "%.0f" : "%.1f", value))\(unit)")
                    .font(.customFont(.customBold, size: 15))
                    .foregroundColor(Color("frostWhite"))
                    .frame(minWidth: 44)
                    .multilineTextAlignment(.center)
                stepBtn(minus: false, active: value < range.upperBound) {
                    if value + step <= range.upperBound { value += step }
                }
            }
        }
    }
    
    private func stepBtn(minus: Bool, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle().fill(active ? accent : Color("deepNavy").opacity(0.5))
                if active { ButtonTextureOverlay().clipShape(Circle()) }
                Circle().fill(LinearGradient(
                    stops: [.init(color: .white.opacity(active ? 0.3 : 0.05), location: 0),
                            .init(color: .clear, location: 0.5),
                            .init(color: .black.opacity(0.15), location: 1)],
                    startPoint: .top, endPoint: .bottom
                ))
                Circle().strokeBorder(
                    active ? Color.white.opacity(0.3) : Color("steelBlue").opacity(0.2),
                    lineWidth: 0.7
                )
                Image(systemName: minus ? "minus" : "plus")
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(active ? Color("deepNavy") : Color("steelBlue").opacity(0.4))
            }
            .frame(width: 30, height: 30)
        }
    }
}

// MARK: - IntStepperRow

struct IntStepperRow: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    let unit: String
    let accent: Color
    
    init(_ title: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int = 1, unit: String = "", accent: Color = Color("goldenAmber")) {
        self.title = title; self._value = value; self.range = range; self.step = step; self.unit = unit; self.accent = accent
    }
    
    var body: some View {
        HStack {
            Text(title)
                .font(.customFont(.customRegular, size: 13))
                .foregroundColor(Color("steelBlue"))
            Spacer()
            HStack(spacing: 10) {
                istepBtn(minus: true, active: value > range.lowerBound) {
                    if value - step >= range.lowerBound { value -= step }
                }
                Text("\(value)\(unit)")
                    .font(.customFont(.customBold, size: 15))
                    .foregroundColor(Color("frostWhite"))
                    .frame(minWidth: 44)
                    .multilineTextAlignment(.center)
                istepBtn(minus: false, active: value < range.upperBound) {
                    if value + step <= range.upperBound { value += step }
                }
            }
        }
    }
    
    private func istepBtn(minus: Bool, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Circle().fill(active ? accent : Color("deepNavy").opacity(0.5))
                if active { ButtonTextureOverlay().clipShape(Circle()) }
                Circle().fill(LinearGradient(
                    stops: [.init(color: .white.opacity(active ? 0.3 : 0.05), location: 0),
                            .init(color: .clear, location: 0.5),
                            .init(color: .black.opacity(0.15), location: 1)],
                    startPoint: .top, endPoint: .bottom
                ))
                Circle().strokeBorder(
                    active ? Color.white.opacity(0.3) : Color("steelBlue").opacity(0.2),
                    lineWidth: 0.7
                )
                Image(systemName: minus ? "minus" : "plus")
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(active ? Color("deepNavy") : Color("steelBlue").opacity(0.4))
            }
            .frame(width: 30, height: 30)
        }
    }
}

// MARK: - ToggleRow

struct ToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    let icon: String?
    let accent: Color
    
    init(_ title: String, isOn: Binding<Bool>, icon: String? = nil, accent: Color = Color("iceTeal")) {
        self.title = title; self._isOn = isOn; self.icon = icon; self.accent = accent
    }
    
    var body: some View {
        HStack(spacing: 10) {
            if let ic = icon {
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(isOn ? accent : Color("deepNavy").opacity(0.6))
                    if isOn { ButtonTextureOverlay().clipShape(RoundedRectangle(cornerRadius: 7)) }
                    RoundedRectangle(cornerRadius: 7)
                        .strokeBorder(isOn ? Color.white.opacity(0.2) : Color("steelBlue").opacity(0.2), lineWidth: 0.6)
                    Image(systemName: ic)
                        .font(.system(size: 12))
                        .foregroundColor(isOn ? Color("deepNavy") : Color("steelBlue").opacity(0.5))
                }
                .frame(width: 28, height: 28)
            }
            Text(title)
                .font(.customFont(.customRegular, size: 13))
                .foregroundColor(isOn ? Color("frostWhite") : Color("paleIce").opacity(0.65))
            Spacer()
            Button { isOn.toggle() } label: {
                ZStack(alignment: isOn ? .trailing : .leading) {
                    Capsule()
                        .fill(isOn ? accent : Color("deepNavy").opacity(0.7))
                    if isOn { ButtonTextureOverlay().clipShape(Capsule()) }
                    Capsule()
                        .fill(LinearGradient(
                            stops: [.init(color: .white.opacity(isOn ? 0.18 : 0.04), location: 0),
                                    .init(color: .clear, location: 1)],
                            startPoint: .top, endPoint: .bottom
                        ))
                    Capsule().strokeBorder(
                        isOn ? Color.white.opacity(0.2) : Color("steelBlue").opacity(0.3),
                        lineWidth: 0.8
                    )
                    .frame(width: 46, height: 26)
                    
                    Circle()
                        .fill(Color("frostWhite"))
                        .frame(width: 20, height: 20)
                        .overlay(Circle().fill(LinearGradient(
                            colors: [.white, Color("paleIce").opacity(0.8)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )))
                        .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                        .padding(3)
                }
                .frame(width: 46, height: 26)
                .animation(.spring(response: 0.22, dampingFraction: 0.75), value: isOn)
            }
        }
    }
}

// MARK: - EmptyStateView

struct EmptyStateView: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle().fill(Color("deepNavy").opacity(0.6))
                    .frame(width: 72, height: 72)
                ButtonTextureOverlay().clipShape(Circle()).frame(width: 72, height: 72).opacity(0.7)
                Circle().strokeBorder(Color("steelBlue").opacity(0.18), lineWidth: 1)
                    .frame(width: 72, height: 72)
                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(Color("steelBlue").opacity(0.5))
            }
            Text(title)
                .font(.customFont(.customBold, size: 16))
                .foregroundColor(Color("paleIce"))
            Text(subtitle)
                .font(.customFont(.customRegular, size: 13))
                .foregroundColor(Color("steelBlue").opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
        .padding(30)
    }
}

// MARK: - FieldInput

struct FieldInput: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased())
                .font(.customFont(.customBold, size: 10))
                .foregroundColor(Color("steelBlue"))
                .kerning(1.0)
            
            HStack(spacing: 0) {
                ZStack {
                    Capsule()
                        .fill(LinearGradient(
                            colors: [Color("iceTeal"), Color("iceTeal").opacity(0.25)],
                            startPoint: .top, endPoint: .bottom
                        ))
                        .frame(width: 2.5)
                    ButtonTextureOverlay()
                        .clipShape(Capsule())
                        .frame(width: 2.5)
                        .opacity(0.55)
                }
                .padding(.leading, 10)
                
                TextField(placeholder, text: $text)
                    .font(.customFont(.customMedium, size: 14))
                    .foregroundColor(Color("frostWhite"))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 10)
                    .accentColor(Color("iceTeal"))
            }
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                        .fill(Color("deepNavy").opacity(0.6))
                    ButtonTextureOverlay()
                        .clipShape(RoundedRectangle(cornerRadius: AppDimensions.smallCorner))
                        .opacity(0.55)
                    RoundedRectangle(cornerRadius: AppDimensions.smallCorner)
                        .strokeBorder(Color("steelBlue").opacity(0.2), lineWidth: 0.7)
                }
            )
        }
    }
}

// MARK: - FrostGlass (cards / info panels)

struct FrostGlass: ViewModifier {
    var opacity: Double = 0.12
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                        .fill(Color("cardBg").opacity(0.68))
                    TextureOverlay()
                        .clipShape(RoundedRectangle(cornerRadius: AppDimensions.cardCorner))
                    RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                        .fill(Color.white.opacity(opacity))
                    RoundedRectangle(cornerRadius: AppDimensions.cardCorner)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 0.5)
                }
            )
    }
}
