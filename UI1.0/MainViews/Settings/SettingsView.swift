//
//  SettingsViewNew.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/22/26.
//

import SwiftUI
internal import Combine

// MARK: - Settings Hub View
struct SettingsHubView: View {
    @State private var engineLanguage = "English (US)"
    @State private var retentionPolicy = "30 Days"
    @State private var transcriptionAlerts = true
    @State private var accentColor = Color.accentRed
    @State private var micInput = "Built-in Mic"
    @State private var testMicrophone = false
    @State private var audioThresholdEnabled = true
    @State private var sensitivity: Double = UserDefaults.standard.double(forKey: "audioSensitivity")
    @State private var threshold: Double = UserDefaults.standard.double(forKey: "audioThreshold")
    @StateObject private var audio = audioEngine()

    var body: some View {
        
        ZStack(alignment: .bottom) {
            Color.bgPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                AudivizeNavBar(title: "Settings", trailingIcon: "magnifyingglass")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {

                        // Profile Header
                        ProfileHeaderSection()
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)

                        Divider().background(Color.divider).padding(.horizontal, 16)

                        // Visual Preview
                        SettingsGroupHeader(title: "VISUAL PREVIEW")
                        VisualPreviewCard()
                            .padding(.horizontal, 16)
                            .padding(.bottom, 12)

                        Divider().background(Color.divider).padding(.horizontal, 16)

                        

                        // Audio & Input
                        SettingsGroupHeader(title: "AUDIO & INPUT")
                        VStack(spacing: 0) {
                            SettingsPickerRow(
                                icon: "globe",
                                iconColor: .accentBlue,
                                title: "Engine Language",
                                value: $engineLanguage,
                                options: ["English (US)", "English (UK)", "Spanish", "French"]
                            )
                            Divider().background(Color.divider).padding(.horizontal, 14)
                            SettingsToggleRow(
                                icon: "mic.badge.plus",
                                iconColor: .accentBlue,
                                title: "Test Microphone",
                                isOn: $testMicrophone
                            )
                            // Live mic test indicator
                            if testMicrophone {
                                MicTestIndicator(audio: audio)
                                    .padding(.horizontal, 14)
                                    .padding(.bottom, 12)
                                    .transition(.opacity.combined(with: .move(edge: .top)))
                            }
                            Divider().background(Color.divider).padding(.horizontal, 14)
                            AudioThresholdSection(
                                isEnabled: $audioThresholdEnabled, audio: audio,
                            )
                        }
                        .background(Color.bgCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                        .animation(.easeInOut(duration: 0.2), value: testMicrophone)

                        Divider().background(Color.divider).padding(.horizontal, 16)

                        // Data & Privacy
                        SettingsGroupHeader(title: "DATA & PRIVACY")
                        VStack(spacing: 0) {
                            SettingsPickerRow(
                                icon: "lock.shield.fill",
                                iconColor: .accentBlue,
                                title: "Retention Policy",
                                value: $retentionPolicy,
                                options: ["7 Days", "30 Days", "90 Days", "Forever"]
                            )
                            Divider().background(Color.divider).padding(.horizontal, 14)
                            SettingsToggleRow(
                                icon: "bell.badge.fill",
                                iconColor: .accentBlue,
                                title: "Transcription Alerts",
                                isOn: $transcriptionAlerts
                            )
                        }
                        .background(Color.bgCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)

                        Divider().background(Color.divider).padding(.horizontal, 16)

                        // Appearance
                        SettingsGroupHeader(title: "APPEARANCE")
                        VStack(spacing: 0) {
                            AccentColorRow()
                            Divider().background(Color.divider).padding(.horizontal, 14)
                            SettingsDisclosureRow(
                                icon: "textformat",
                                iconColor: .accentBlue,
                                title: "Text & Display"
                            )
                        }
                        .background(Color.bgCard)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)

                        // Sign Out
                        Button(action: {}) {
                            Text("Sign Out")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.accentRed)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)
                        .padding(.bottom, 14)

                        // Footer
                        VStack(spacing: 4) {
                            Text("AUDIVIZE v2.1 PRO")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.textMuted)
                            Text("UPGRADE TO CLAUDE PRO")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(.accentBlue)
                        }
                        .padding(.bottom, 100)
                    }
                }

            }
        }
    }
}

// MARK: - Profile Header
struct ProfileHeaderSection: View {
    @State private var selectedImage: UIImage? = nil
    @AppStorage("userName") var userName: String = "John Doe"

    var body: some View {
        HStack(spacing: 14) {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    VStack {
                        Text("Click to Edit")
                            .font(.system(size: 11))
                            .foregroundColor(.textMuted)
                        CircleImage()
                    }
                }
                Circle()
                    .fill(Color.badgeGreen)
                    .frame(width: 14, height: 14)
                    .overlay(Circle().stroke(Color.bgPrimary, lineWidth: 2))
            }

            VStack(alignment: .leading, spacing: 3) {
                TextField("Username", text: $userName)
                    .font(.system(size: 17, weight: .bold))
                    .fixedSize()
                    .foregroundColor(.textPrimary)
                    .onSubmit {
                        UserDefaults.standard.set(userName, forKey: "userName")
                    }
                AudivizeBadge(text: "PRO MEMBER", color: .accentBlue)
            }
        }
    }
}

// MARK: - Settings Group Header
struct SettingsGroupHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundColor(.textMuted)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Visual Preview Card
struct VisualPreviewCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Live Transcript You")
                .font(.system(size: 10))
                .foregroundColor(.textMuted)
            Text("The clarity of resonance.")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.textPrimary)
            Text("Custom Event Loop")
                .font(.system(size: 11))
                .foregroundColor(.textMuted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Highlight Tone Row
struct HighlightToneRow: View {
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.accentOrange)
                .frame(width: 28, height: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text("Terracotta")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textPrimary)
                Text("Warm Active Palette")
                    .font(.system(size: 12))
                    .foregroundColor(.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.textMuted)
        }
        .padding(14)
        .background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Settings Picker Row
struct SettingsPickerRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    @Binding var value: String
    let options: [String]

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(iconColor)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.textPrimary)
            Spacer()
            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) { value = option }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(value)
                        .font(.system(size: 13))
                        .foregroundColor(.textSecondary)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(.textMuted)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }
}

// MARK: - Settings Toggle Row
struct SettingsToggleRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(iconColor)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.textPrimary)
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(.accentBlue)
                .labelsHidden()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }
}

// MARK: - Settings Disclosure Row
struct SettingsDisclosureRow: View {
    let icon: String
    let iconColor: Color
    let title: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(iconColor)
                .frame(width: 24)
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.textPrimary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundColor(.textMuted)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }
}

// MARK: - Accent Color Row
struct AccentColorRow: View {
    let colors: [Color] = [.accentRed, .accentBlue, .accentOrange, .badgeGreen, .badgePurple]
    @State private var selected: Color = .accentRed

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "paintpalette.fill")
                .font(.system(size: 14))
                .foregroundColor(.accentBlue)
                .frame(width: 24)
            Text("Accent Color")
                .font(.system(size: 14))
                .foregroundColor(.textPrimary)
            Spacer()
            HStack(spacing: 8) {
                ForEach(0..<colors.count, id: \.self) { i in
                    Circle()
                        .fill(colors[i])
                        .frame(width: 18, height: 18)
                        .overlay(
                            Circle()
                                .stroke(Color.white, lineWidth: selected == colors[i] ? 2 : 0)
                                .padding(2)
                        )
                        .onTapGesture { selected = colors[i] }
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
    }
}

// MARK: - Mic Test Indicator
struct MicTestIndicator: View {
    @ObservedObject var audio: audioEngine

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.2))
                    Capsule()
                        .fill(audio.isAboveThreshold ? Color.green : Color.accentBlue)
                        .frame(width: geo.size.width * CGFloat(min(audio.currentVol * Float(UserDefaults.standard.double(forKey: "audioSensitivity") * 10), 1.0)))
                        .animation(.linear(duration: 0.05), value: audio.currentVol)
                }
            }
            .frame(height: 12)
            .onAppear { audio.start() }
            .onDisappear { audio.stop() }

            Text("Speak to test your microphone input level")
                .font(.system(size: 11))
                .foregroundColor(.textMuted)
        }
        .padding(12)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct AudioThresholdSection: View {
    @Binding var isEnabled: Bool
    @ObservedObject var audio: audioEngine
 
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "waveform.badge.magnifyingglass")
                    .font(.system(size: 14))
                    .foregroundColor(.accentBlue)
                    .frame(width: 24)
                Text("Audio Threshold & Sensitivity")
                    .font(.system(size: 14))
                    .foregroundColor(.textPrimary)
                Spacer()
                Toggle("", isOn: $isEnabled)
                    .tint(.accentBlue)
                    .labelsHidden()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
 
            if isEnabled {
                VStack(spacing: 14) {
                    // Sensitivity
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Sensitivity")
                                .font(.system(size: 12))
                                .foregroundColor(.textSecondary)
                            Spacer()
                            Text(String(format: "%.2f", audio.audioSensitivity))
                                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                                .foregroundColor(.accentBlue)
                        }
                        Slider(value: audio.$audioSensitivity, in: 0...1, step: 0.01) { editing in
                            if !editing {
                                audio.updateSensitivity(audio.audioSensitivity)
                            }
                        }
                        .tint(.accentBlue)
                    }
 
                    // Threshold
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Threshold")
                                .font(.system(size: 12))
                                .foregroundColor(.textSecondary)
                            Spacer()
                            Text(String(format: "%.2f", audio.noiseThreshold))
                                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                                .foregroundColor(.accentBlue)
                        }
                        Slider(value: audio.$noiseThreshold, in: 0...1, step: 0.01)
                            .tint(.accentBlue)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
    }
}
struct AudioSliderRow: View {
    let label: String
    @Binding var value: Double
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.system(size: 12))
                    .foregroundColor(.textSecondary)
                Spacer()
                Text(String(format: "%.2f", value))
                    .font(.system(size: 12, weight: .semibold).monospacedDigit())
                    .foregroundColor(color)
            }
            Slider(value: $value, in: 0...1)
                .tint(color)
        }
    }
}

#Preview {
    SettingsHubView()
        .preferredColorScheme(.dark)
}

