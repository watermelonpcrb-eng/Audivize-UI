//
//  Content.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/22/26.
//
import SwiftUI
struct ContentView: View {
    @State private var selectedTab = 0
    @State private var isCameraOn = UserDefaults.standard.bool(forKey: "isCameraOn")
    var body: some View {
        VStack(spacing: 0) {
            // Main content fills remaining space
            ZStack {
                Color.bgPrimary.ignoresSafeArea()

                if selectedTab == 0 {
                    LiveTranscriptionView(onTabChange: { selectedTab = $0 })
                        .ignoresSafeArea()
                        .onAppear {
                            if isCameraOn {
                                AppDelegate.orientationLock = .landscape
                                UIDevice.current.setValue(UIInterfaceOrientation.landscapeRight.rawValue, forKey: "orientation")
                                UIViewController.attemptRotationToDeviceOrientation()
                            } else {
                                AppDelegate.orientationLock = .portrait
                                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                                UIViewController.attemptRotationToDeviceOrientation()
                            }
                        }
                } else if selectedTab == 1 {
                    ConversationHistoryView()
                } else if selectedTab == 2 {
                    SpeakerProfilesView()
                } else if selectedTab == 3 {
                    SettingsHubView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Tab bar always at bottom, hidden on live view
            if selectedTab != 0 {
                AudivizeTabBar(selected: $selectedTab)
            }
        }
        .onChange(of: selectedTab) { newTab in
            if newTab != 0 {
                AppDelegate.orientationLock = .all
                UIDevice.current.setValue(UIInterfaceOrientation.portrait.rawValue, forKey: "orientation")
                UIViewController.attemptRotationToDeviceOrientation()
            }
        }
        .preferredColorScheme(.light)
        .ignoresSafeArea(.keyboard)
    }
}
