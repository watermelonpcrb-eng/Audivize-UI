import SwiftUI

// MARK: - Models
struct TranscriptMessage: Identifiable {
    let id = UUID()
    var speaker: String
    var text: String
    var isUser: Bool
    var isHighlighted: Bool
    var timestamp: String
}

// MARK: - Live Transcription View
struct LiveTranscriptionView: View {
    var onTabChange: (Int) -> Void = { _ in }
    @State private var isCameraOn = false {
        didSet {
            UserDefaults.standard.set(isCameraOn, forKey:"isCameraOn")
        }
    }
    @State private var isPlaying = true
    @State private var elapsedTime = "02:47"

    let messages: [TranscriptMessage] = [
        TranscriptMessage(
            speaker: "Julian Vance",
            text: "The current focus on the quarterly goals remains paramount. We need to evaluate how the new visual identity reflects our 'Resonant Echo' philosophy across all digital touchpoints.",
            isUser: false, isHighlighted: false, timestamp: "02:14"
        ),
        TranscriptMessage(
            speaker: "You",
            text: "I agree. The clarity of the UI should feel sophisticated, not just functional.",
            isUser: true, isHighlighted: false, timestamp: "02:31"
        ),
        TranscriptMessage(
            speaker: "Elena Rodriguez",
            text: "\"The atmospheric clarity we are discussing is...\"",
            isUser: false, isHighlighted: true, timestamp: "02:47"
        ),
    ]

    var body: some View {
        if isCameraOn {
            ZStack {
                CameraView()
                LandscapeLayout(
                    messages: messages,
                    isCameraOn: $isCameraOn,
                    elapsedTime: $elapsedTime,
                    onTabChange: onTabChange
                )
            }
            .ignoresSafeArea()
        } else {
            ZStack {
                PortraitLayout(
                    messages: messages,
                    isCameraOn: $isCameraOn,
                    elapsedTime: $elapsedTime,
                    onTabChange: onTabChange
                )
            }
        }
    }
}
struct PortraitLayout: View {
    let messages: [TranscriptMessage]
    @Binding var isCameraOn: Bool
    @Binding var elapsedTime: String
    var onTabChange: (Int) -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                TranscriptionNavBar()
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 12) {
                        ForEach(messages) { TranscriptBubble(message: $0) }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 10)
                    .padding(.bottom, 160)
                }
                Spacer(minLength: 0)
            }

            VStack(spacing: 0) {
                // Camera toggle button
                HStack {
                    Spacer()
                    Button(action: { isCameraOn.toggle() }) {
                        Circle()
                            .fill(Color.accentBlue)
                            .frame(width: 48, height: 48)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                            )
                    }
                    Spacer()
                }
                .padding(.vertical, 12)
                .background(Color.bgSurface)

                // Tab bar using callback
                HStack {
                    ForEach(0..<4, id: \.self) { i in
                        Spacer()
                        Button(action: { onTabChange(i) }) {
                            VStack(spacing: 4) {
                                Image(systemName: ["mic.fill","clock","person.2.fill","gearshape.fill"][i])
                                    .font(.system(size: 18))
                                Text(["Live","History","Speakers","Settings"][i])
                                    .font(.system(size: 10))
                            }
                            .foregroundColor(i == 0 ? .accentBlue : .textMuted)
                        }
                        Spacer()
                    }
                }
                .padding(.vertical, 10)
                .background(Color.bgSurface)
                .overlay(Rectangle().frame(height: 0.5).foregroundColor(Color.divider), alignment: .top)
            }
        }
    }
}
struct LandscapeLayout: View {
    let messages: [TranscriptMessage]
    @Binding var isCameraOn: Bool
    @Binding var elapsedTime: String
    var onTabChange: (Int) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ZStack(alignment: .trailing) {
                LinearGradient(colors: [.black.opacity(0.3), .clear], startPoint: .leading, endPoint: .trailing).ignoresSafeArea()
                LinearGradient(colors: [.clear, .black.opacity(0.85)], startPoint: .init(x: 0.6, y: 0), endPoint: .trailing).ignoresSafeArea()
                VStack {
                    HStack {
                        TranscriptionNavBar().padding(.top, 8)
                        Spacer()
                    }
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity)

            ZStack(alignment: .bottom) {
                Rectangle().fill(.ultraThinMaterial).ignoresSafeArea()
                HStack {
                    Rectangle().fill(Color.white.opacity(0.12)).frame(width: 0.5)
                    Spacer()
                }
                VStack(spacing: 0) {
                    HStack {
                        Text("Live Transcript")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.25))

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(messages) {
                                TranscriptBubble(message: $0, compact: true)
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.top, 8)
                        .padding(.bottom, 100)
                    }
                    Spacer(minLength: 0)
                }

                VStack(spacing: 0) {
                    LandscapePlaybackBar(isCameraOn: $isCameraOn)
                    LandscapeTabBar(onTabChange: onTabChange)
                }
            }
            .frame(width: 280)
        }
    }
}

struct LandscapePlaybackBar: View {
    @Binding var isCameraOn: Bool
    @State private var progress: Double = 0.35

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.white.opacity(0.15)).frame(height: 2)
                    Rectangle().fill(Color.accentBlue).frame(width: geo.size.width * progress, height: 2)
                }
            }
            .frame(height: 2)

            HStack(spacing: 12) {
                Spacer()
                Button(action: { isCameraOn.toggle() }) {
                    Circle()
                        .fill(isCameraOn ? Color.white.opacity(0.15) : Color.accentBlue)
                        .frame(width: 38, height: 38)
                        .overlay(
                            Image(systemName: isCameraOn ? "camera.fill" : "camera")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                        )
                }
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .background(Color.black.opacity(0.4))
    }
}

// MARK: - Transcription Nav Bar
struct TranscriptionNavBar: View {
    var body: some View {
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
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Live Pill
struct LivePill: View {
    let isPlaying: Bool
    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(isPlaying ? Color.accentRed : Color.white.opacity(0.4))
                .frame(width: 6, height: 6)
            Text(isPlaying ? "LIVE" : "PAUSED")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
    }
}



// MARK: - Landscape Tab Bar
struct LandscapeTabBar: View {
    var onTabChange: (Int) -> Void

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
                Button(action: { onTabChange(i) }) {
                    VStack(spacing: 3) {
                        Image(systemName: items[i].icon)
                            .font(.system(size: 15))
                        Text(items[i].label)
                            .font(.system(size: 9))
                    }
                    .foregroundColor(i == 0 ? .accentBlue : .white.opacity(0.4))
                }
                Spacer()
            }
        }
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.5))
    }
}

// MARK: - Transcript Bubble
struct TranscriptBubble: View {
    let message: TranscriptMessage
    var compact: Bool = false

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            if message.isUser { Spacer(minLength: compact ? 20 : 40) }

            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 3) {
                if !message.isUser {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color.accentBlue.opacity(0.5))
                            .frame(width: compact ? 18 : 22, height: compact ? 18 : 22)
                            .overlay(
                                Text(String(message.speaker.prefix(1)))
                                    .font(.system(size: compact ? 8 : 10, weight: .bold))
                                    .foregroundColor(.white)
                            )
                        Text(message.speaker)
                            .font(.system(size: compact ? 10 : 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.85))
                        Text(message.timestamp)
                            .font(.system(size: 9))
                            .foregroundColor(.white.opacity(0.5))
                    }
                }

                if message.isHighlighted {
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        VStack(alignment: .leading, spacing: 0) {
                            if !compact {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.black.opacity(0.25))
                                        .frame(height: 60)
                                    Image(systemName: "person.2.fill")
                                        .font(.system(size: 22))
                                        .foregroundColor(.white.opacity(0.4))
                                }
                                .padding([.top, .horizontal], 8)
                            }
                            Text(message.text)
                                .font(.system(size: compact ? 12 : 14, weight: .medium))
                                .foregroundColor(.white)
                                .italic()
                                .padding(compact ? 8 : 12)
                        }
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    Text(message.text)
                        .font(.system(size: compact ? 12 : 14))
                        .foregroundColor(.white)
                        .padding(compact ? 8 : 12)
                        .background(
                            message.isUser
                                ? Color.accentBlue.opacity(0.85)
                                : Color.black.opacity(0.45)
                        )
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: compact ? 12 : 16))
                        .frame(maxWidth: .infinity, alignment: message.isUser ? .trailing : .leading)
                }

                if message.isUser {
                    Text(message.timestamp)
                        .font(.system(size: 9))
                        .foregroundColor(.white.opacity(0.5))
                }
            }

            if !message.isUser { Spacer(minLength: compact ? 20 : 40) }
        }
    }
}

// MARK: - Playback Control Bar (portrait fallback)
struct PlaybackControlBar: View {
    @Binding var isPlaying: Bool
    @Binding var elapsedTime: String
    @State private var progress: Double = 0.35

    var body: some View {
        VStack(spacing: 0) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(Color.white.opacity(0.15)).frame(height: 2)
                    Rectangle().fill(Color.accentBlue).frame(width: geo.size.width * progress, height: 2)
                }
            }
            .frame(height: 2)

            HStack(spacing: 0) {
                HStack(spacing: 16) {
                    ControlButton(icon: "gobackward.10", label: "10s") {}
                    ControlButton(icon: "goforward.10", label: "10s") {}
                }
                .padding(.leading, 16)
                Spacer()
                Button(action: { isPlaying.toggle() }) {
                    Circle()
                        .fill(Color.accentBlue)
                        .frame(width: 48, height: 48)
                        .overlay(
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                        )
                }
                Spacer()
                HStack(spacing: 16) {
                    ControlButton(icon: "person.2.fill", label: "Speakers") {}
                    ControlButton(icon: "gearshape.fill", label: "Settings") {}
                }
                .padding(.trailing, 16)
            }
            .padding(.vertical, 12)
        }
        .background(.ultraThinMaterial)
    }
}

struct ControlButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                Text(label)
                    .font(.system(size: 9))
                    .foregroundColor(.white.opacity(0.5))
            }
        }
    }
}

#Preview {
    LiveTranscriptionView()
        .preferredColorScheme(.dark)
}
