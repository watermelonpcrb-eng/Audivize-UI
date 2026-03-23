
//
//  ConversationHistory.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/22/26.
//

import SwiftUI

// MARK: - Models
struct Transcription: Identifiable {
    let id = UUID()
    var title: String
    var subtitle: String
    var preview: String
    var duration: String
    var speakerCount: Int
    var date: String
    var isLive: Bool
    var timeAgo: String
    var avatarInitials: [String]
    var isStarred: Bool
    var thumbnailIcon: String
}

// MARK: - Conversation History View
struct ConversationHistoryView: View {
    @State private var searchText = ""

    let recentTranscriptions: [Transcription] = [
        Transcription(
            title: "Product Strategy Sync: Q4 Roadmap",
            subtitle: "",
            preview: "\"...the main objective for the next sprint is integrating the LLM transcription core with the existing...\"",
            duration: "42m 52s", speakerCount: 4, date: "",
            isLive: true, timeAgo: "12 minutes ago",
            avatarInitials: ["MC", "ER"], isStarred: false,
            thumbnailIcon: "chart.line.uptrend.xyaxis"
        ),
        Transcription(
            title: "Client Briefing: Aurelius Brand",
            subtitle: "",
            preview: "\"Quick. We need the resolution to feel warm and 'atmospheric' without becoming too intrusive...\"",
            duration: "41m 52s", speakerCount: 2, date: "Today, 10:41 AM",
            isLive: false, timeAgo: "",
            avatarInitials: ["AB"], isStarred: false,
            thumbnailIcon: "briefcase"
        ),
    ]

    let pastTranscriptions: [Transcription] = [
        Transcription(
            title: "Engineering Sync: Au...",
            subtitle: "Alex, James, Anita • Oct 29, 2...",
            preview: "\"...privacy issues must remain...",
            duration: "", speakerCount: 0, date: "",
            isLive: false, timeAgo: "",
            avatarInitials: [], isStarred: true,
            thumbnailIcon: "terminal"
        ),
        Transcription(
            title: "Podcast Interview: Fu...",
            subtitle: "Host, Guest • Oct 22, 2023",
            preview: "\"...designing for the 'real first-t...\"",
            duration: "", speakerCount: 0, date: "",
            isLive: false, timeAgo: "",
            avatarInitials: [], isStarred: false,
            thumbnailIcon: "mic"
        ),
        Transcription(
            title: "Board Meeting: Annua...",
            subtitle: "Management Team • Oct 18, 2...",
            preview: "\"...annual report review and strateg...\"",
            duration: "", speakerCount: 0, date: "",
            isLive: false, timeAgo: "",
            avatarInitials: [], isStarred: false,
            thumbnailIcon: "building.2"
        ),
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                AudivizeNavBar(title: "History", trailingIcon: "line.3.horizontal")

                // Search Bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14))
                        .foregroundColor(.textMuted)
                    TextField("", text: $searchText)
                        .font(.system(size: 14))
                        .foregroundColor(.textPrimary)
                        .placeholder(when: searchText.isEmpty) {
                            Text("Search transcriptions, speakers...")
                                .font(.system(size: 14))
                                .foregroundColor(.textMuted)
                        }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.bgCard)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        // Recent Section
                        SectionHeader(title: "Recent", subtitle: "From the last 24 hours", action: "View all →")
                            .padding(.horizontal, 16)
                            .padding(.top, 8)
                            .padding(.bottom, 10)

                        VStack(spacing: 10) {
                            ForEach(recentTranscriptions) { t in
                                RecentTranscriptionCard(transcription: t)
                            }
                        }
                        .padding(.horizontal, 16)

                        // Past Transcriptions Section
                        HStack {
                            SectionHeader(title: "Past Transcriptions", subtitle: nil, action: nil)
                            Spacer()
                            HStack(spacing: 8) {
                                Image(systemName: "square.grid.2x2")
                                    .font(.system(size: 14))
                                    .foregroundColor(.accentBlue)
                                Image(systemName: "line.3.horizontal")
                                    .font(.system(size: 14))
                                    .foregroundColor(.textMuted)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 20)
                        .padding(.bottom, 10)

                        VStack(spacing: 8) {
                            ForEach(pastTranscriptions) { t in
                                PastTranscriptionRow(transcription: t)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 100)
                    }
                }

            }
        }
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    let subtitle: String?
    let action: String?

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.textPrimary)
                if let sub = subtitle {
                    Text(sub)
                        .font(.system(size: 12))
                        .foregroundColor(.textMuted)
                }
            }
            Spacer()
            if let act = action {
                Text(act)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.accentBlue)
            }
        }
    }
}

// MARK: - Recent Transcription Card
struct RecentTranscriptionCard: View {
    let transcription: Transcription

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Top row
            HStack {
                if transcription.isLive {
                    AudivizeBadge(text: "LIVE NOW", color: .accentRed)
                }
                Text(transcription.timeAgo.isEmpty ? transcription.date : transcription.timeAgo)
                    .font(.system(size: 11))
                    .foregroundColor(.textMuted)
                Spacer()
                Image(systemName: "ellipsis")
                    .font(.system(size: 13))
                    .foregroundColor(.textMuted)
                    .rotationEffect(.degrees(90))
            }

            // Title
            Text(transcription.title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.textPrimary)

            // Preview text
            Text(transcription.preview)
                .font(.system(size: 13))
                .foregroundColor(.textSecondary)
                .lineLimit(2)

            // Footer
            HStack(spacing: 12) {
                if !transcription.avatarInitials.isEmpty {
                    HStack(spacing: -6) {
                        ForEach(transcription.avatarInitials, id: \.self) { initials in
                            Text(initials)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 22, height: 22)
                                .background(Color.accentBlue)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.bgCard, lineWidth: 1.5))
                        }
                    }
                }

                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                        .foregroundColor(.textMuted)
                    Text(transcription.duration)
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                }

                HStack(spacing: 4) {
                    Image(systemName: "person.2")
                        .font(.system(size: 10))
                        .foregroundColor(.textMuted)
                    Text("\(transcription.speakerCount) Speakers")
                        .font(.system(size: 12))
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                if transcription.isLive {
                    Button(action: {}) {
                        Text("Join")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(Color.accentBlue)
                            .clipShape(Capsule())
                    }
                }
            }
        }
        .padding(14)
        .background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Past Transcription Row
struct PastTranscriptionRow: View {
    let transcription: Transcription

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.bgSurface)
                .frame(width: 42, height: 42)
                .overlay(
                    Image(systemName: transcription.thumbnailIcon)
                        .font(.system(size: 16))
                        .foregroundColor(.textSecondary)
                )

            // Text
            VStack(alignment: .leading, spacing: 3) {
                Text(transcription.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textPrimary)
                Text(transcription.subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.textMuted)
                Text(transcription.preview)
                    .font(.system(size: 12))
                    .foregroundColor(.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            // Actions
            VStack(spacing: 10) {
                Button(action: {}) {
                    Image(systemName: transcription.isStarred ? "star.fill" : "star")
                        .font(.system(size: 14))
                        .foregroundColor(transcription.isStarred ? .accentOrange : .textMuted)
                }
                Button(action: {}) {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(.textMuted)
                }
            }
        }
        .padding(12)
        .background(Color.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Placeholder helper
extension View {
    func placeholder<Content: View>(when shouldShow: Bool, @ViewBuilder placeholder: () -> Content) -> some View {
        ZStack(alignment: .leading) {
            if shouldShow { placeholder() }
            self
        }
    }
}

#Preview {
    ConversationHistoryView()
        .preferredColorScheme(.dark)
}
