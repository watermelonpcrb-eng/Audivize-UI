//
//  AudivizeTheme.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/22/26.
//

import SwiftUI

// MARK: - Adaptive Color Theme
// Colors automatically switch between light (Stitch palette) and dark mode.
// Light:  Primary #009CFF · Secondary #738CFF · Tertiary #A88BFF · Neutral #F5F7FA
// Dark:   Original Audivize dark palette

extension Color {

    // Backgrounds
    static var bgPrimary:     Color { .adaptive(light: "#F5F7FA", dark: "#0D0D0F") }
    static var bgSurface:     Color { .adaptive(light: "#EBEDF5", dark: "#16161A") }
    static var bgCard:        Color { .adaptive(light: "#FFFFFF",  dark: "#1C1C21") }
    static var bgCardHover:   Color { .adaptive(light: "#F0F2FA", dark: "#222228") }

    // Accent / Brand
    static var accentBlue:     Color { .adaptive(light: "#009CFF", dark: "#4A6CF7") }
    static var accentPurple:   Color { .adaptive(light: "#738CFF", dark: "#738CFF") }
    static var accentTertiary: Color { .adaptive(light: "#A88BFF", dark: "#9B6CF7") }
    static var accentRed:      Color { .adaptive(light: "#E05252", dark: "#E05252") }
    static var accentOrange:   Color { .adaptive(light: "#E07B52", dark: "#E07B52") }

    // Text
    static var textPrimary:   Color { .adaptive(light: "#0D1A2E", dark: "#F0F0F5") }
    static var textSecondary: Color { .adaptive(light: "#4A5578", dark: "#8A8A9A") }
    static var textMuted:     Color { .adaptive(light: "#9BA3BF", dark: "#555566") }

    // Chrome
    static var divider:     Color { .adaptive(light: "#D8DCF0", dark: "#252530") }
    static var badgeGreen:  Color { .adaptive(light: "#1DB97A", dark: "#3ECF8E") }
    static var badgePurple: Color { .adaptive(light: "#738CFF", dark: "#9B6CF7") }

    // MARK: - Adaptive helper
    // Returns a Color backed by UIColor so SwiftUI resolves it fresh on every render pass.
    static func adaptive(light: String, dark: String) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(Color(hex: dark))
                : UIColor(Color(hex: light))
        })
    }

    // MARK: - Hex initializer
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Shared Components

struct AudivizeNavBar: View {
    var title: String
    var trailingIcon: String? = nil
    var trailingAction: (() -> Void)? = nil

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.accentBlue)
                    .frame(width: 18, height: 18)
                    .overlay(
                        Image(systemName: "waveform")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    )
                Text("Audivize")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.textPrimary)
            }
            Spacer()
            if let icon = trailingIcon {
                Button(action: { trailingAction?() }) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.textSecondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

struct AudivizeBadge: View {
    var text: String
    var color: Color = .accentBlue

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .bold))
            .foregroundColor(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}

struct AudivizeTabBar: View {
    @Binding var selected: Int

    let items: [(icon: String, label: String)] = [
        ("mic.fill", "Live"),
        ("clock", "History"),
        ("person.2.fill", "Speakers"),
        ("gearshape.fill", "Settings")
    ]

    var body: some View {
        HStack {
            ForEach(0..<items.count, id: \.self) { i in
                Spacer()
                Button(action: { selected = i }) {
                    VStack(spacing: 4) {
                        Image(systemName: items[i].icon)
                            .font(.system(size: 18))
                        Text(items[i].label)
                            .font(.system(size: 10))
                    }
                    .foregroundColor(selected == i ? .accentBlue : .textMuted)
                }
                Spacer()
            }
        }
        .padding(.vertical, 10)
        .background(Color.bgSurface)
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(Color.divider),
            alignment: .top
        )
    }
}
