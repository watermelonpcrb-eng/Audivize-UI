//
//  Untitled.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/22/26.
//

import SwiftUI

// MARK: - Models
struct Speaker: Identifiable {
    let id = UUID()
    var name: String
    var role: String
    var roleColor: Color
    var initials: String
    var avatarColor: Color
    var enrolledDaysAgo: Int?
    var isVerified: Bool
    var voiceSamples: Int
    var lastSeen: String?
    var isActive: Bool
}

// MARK: - Speaker Profiles View
struct SpeakerProfilesView: View {

    let speakers: [Speaker] = [
        Speaker(name: "Marcus Chen", role: "LEAD MODERATOR", roleColor: .accentBlue,
                initials: "MC", avatarColor: Color(hex: "#4A6CF7"),
                enrolledDaysAgo: nil, isVerified: true, voiceSamples: 9,
                lastSeen: nil, isActive: true),
        Speaker(name: "Elena Rodriguez", role: "GUEST SPEAKER", roleColor: Color(hex: "#9B6CF7"),
                initials: "ER", avatarColor: Color(hex: "#9B6CF7"),
                enrolledDaysAgo: 2, isVerified: false, voiceSamples: 0,
                lastSeen: "2 days ago", isActive: false),
        Speaker(name: "Dr. Sarah Vogt", role: "MEDICAL EXPERT", roleColor: .textSecondary,
                initials: "SV", avatarColor: Color(hex: "#555566"),
                enrolledDaysAgo: nil, isVerified: true, voiceSamples: 0,
                lastSeen: nil, isActive: false),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                AudivizeNavBar(title: "Speakers", trailingIcon: "magnifyingglass")

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Speakers")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.textPrimary)
                            Text("Manage identified voices and acoustic signatures.")
                                .font(.system(size: 13))
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                        // Enroll Button
                        Button(action: {}) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                    .font(.system(size: 12, weight: .semibold))
                                Text("Enroll New Speaker")
                                    .font(.system(size: 13, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.accentBlue)
                            .clipShape(Capsule())
                        }
                        .padding(.horizontal, 16)

                        // Speaker Cards
                        VStack(spacing: 10) {
                            ForEach(speakers) { speaker in
                                SpeakerCard(speaker: speaker)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Transcription Sensitivity Section
                        TranscriptionSensitivitySection()
                            .padding(.horizontal, 16)
                            .padding(.bottom, 100)
                    }
                }

            }
        }
    }
}

// MARK: - Speaker Card
struct SpeakerCard: View {
    let speaker: Speaker
    @State private var showMenu = false

    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(speaker.avatarColor.opacity(0.25))
                    .frame(width: 44, height: 44)
                Text(speaker.initials)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(speaker.avatarColor)
                if speaker.isActive {
                    Circle()
                        .fill(Color.badgeGreen)
                        .frame(width: 10, height: 10)
                        .offset(x: 16, y: 16)
                }
            }

            // Info
            VStack(alignment: .leading, spacing: 3) {
                Text(speaker.name)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.textPrimary)
                AudivizeBadge(text: speaker.role, color: speaker.roleColor)

                HStack(spacing: 12) {
                    if speaker.isVerified {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.badgeGreen)
                            Text("Voice Signature Verified")
                                .font(.system(size: 11))
                                .foregroundColor(.textSecondary)
                        }
                    } else if let days = speaker.enrolledDaysAgo {
                        HStack(spacing: 3) {
                            Image(systemName: "clock")
                                .font(.system(size: 10))
                                .foregroundColor(.textMuted)
                            Text("Enrolled \(days) days ago")
                                .font(.system(size: 11))
                                .foregroundColor(.textSecondary)
                        }
                    }
                    if speaker.voiceSamples > 0 {
                        HStack(spacing: 3) {
                            Image(systemName: "mic")
                                .font(.system(size: 10))
                                .foregroundColor(.textMuted)
                            Text("\(speaker.voiceSamples)")
                                .font(.system(size: 11))
                                .foregroundColor(.textSecondary)
                        }
                    }
                }
            }

            Spacer()

            // Mic or Menu
            if speaker.isActive {
                Image(systemName: "mic.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.accentBlue)
                    .padding(8)
                    .background(Color.accentBlue.opacity(0.15))
                    .clipShape(Circle())
            } else {
                Button(action: { showMenu.toggle() }) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)
                        .rotationEffect(.degrees(90))
                }
            }
        }
        .padding(14)
        .background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Transcription Sensitivity
struct TranscriptionSensitivitySection: View {
    @State private var acousticSeparation: Double = 0.68
    @State private var ambientSuppression: String = "Balanced"

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Transcription Sensitivity")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.textPrimary)

            // Acoustic Separation Slider
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Acoustic Separation")
                        .font(.system(size: 13))
                        .foregroundColor(.textSecondary)
                    Spacer()
                    Text("\(Int(acousticSeparation * 100))%")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.accentBlue)
                }
                Slider(value: $acousticSeparation, in: 0...1)
                    .tint(.accentBlue)
                HStack {
                    Text("LOW PRECISION")
                        .font(.system(size: 9))
                        .foregroundColor(.textMuted)
                    Spacer()
                    Text("#HIGH ACCURACY")
                        .font(.system(size: 9))
                        .foregroundColor(.textMuted)
                }
            }
            .padding(14)
            .background(Color.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Sensitivity Settings
            VStack(spacing: 0) {
                ForEach(sensitivityItems, id: \.title) { item in
                    SensitivityRow(item: item)
                    if item.title != sensitivityItems.last?.title {
                        Divider().background(Color.divider).padding(.horizontal, 14)
                    }
                }
            }
            .background(Color.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    let sensitivityItems: [SensitivityItem] = [
        SensitivityItem(icon: "slider.horizontal.3", title: "Ambient Suppression", value: "Balanced", color: .accentBlue),
        SensitivityItem(icon: "waveform.circle", title: "Dynamic Gain Control", value: nil, color: .textSecondary),
        SensitivityItem(icon: "person.2.wave.2", title: "Speaker Overlap Detection", value: nil, color: .textSecondary),
    ]
}

struct SensitivityItem {
    let icon: String
    let title: String
    let value: String?
    let color: Color
}

struct SensitivityRow: View {
    let item: SensitivityItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.icon)
                .font(.system(size: 14))
                .foregroundColor(item.color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.textPrimary)
            }
            Spacer()
            if let value = item.value {
                AudivizeBadge(text: value, color: .accentBlue)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

#Preview {
    SpeakerProfilesView()
        .preferredColorScheme(.dark)
}
