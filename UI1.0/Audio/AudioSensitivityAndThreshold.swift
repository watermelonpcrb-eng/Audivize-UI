//
//  AudioSensitivityThreshold.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/18/26.
//

import SwiftUI
import AVFoundation
internal import Combine

class audioEngine: ObservableObject {
    private let engine = AVAudioEngine()
    
    // Audio Threshold - Audio below this level is ignored
    @AppStorage("noiseThreshold") var noiseThreshold: Double = 0.0
    
    // Audio Sensitivity - Audio boost from user
    @AppStorage("audioSensitivity") var audioSensitivity: Double = 0.8 {
        didSet {
            engine.inputNode.volume = Float(audioSensitivity)
        }
    }
    // Checks to see if mic audio is above threshold
    @Published var isAboveThreshold = false
    // Real time audio level
    @Published var currentVol: Float = 0.0
    // Checks to see if running
    @Published var isRunning: Bool = false
    
    func start() {
        // Checks to see if program is already running
        guard !isRunning else { return }
        
        // Microphone inputNode
        let inputNode = engine.inputNode
        
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .record,
                mode: .voiceChat,
                options: .duckOthers
            )
            try AVAudioSession.sharedInstance().setActive(true)
            
        } catch {
            print("Audio Engine failed to start: \(error)")
            inputNode.removeTap(onBus: 0)
        }
        
        inputNode.volume = Float(audioSensitivity)
        
        inputNode.removeTap(onBus: 0)
        
        // Input format for the inputNode on bus 0
        let format = inputNode.inputFormat(forBus: 0)

        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            let level = self.measureLevel(buffer: buffer)
            
            DispatchQueue.main.async {
                self.currentVol = level
                self.isAboveThreshold = level > Float(self.noiseThreshold)
            }
            
            if level > Float(self.noiseThreshold){
                // Send Audivize Transcription here
            }
        }
        do {
            try engine.start()
            DispatchQueue.main.async {
                self.isRunning = true
            }
        } catch {
            print("Audio Engine failed to start: \(error)")
            inputNode.removeTap(onBus: 0)
        }
        
        
    }
    func stop() {
        guard isRunning else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            print("Audio Session failed to stop: \(error)")
        }
        
        DispatchQueue.main.async {
            self.isRunning = false
            self.currentVol = 0.0
            self.isAboveThreshold = false
        }
    }
    func updateSensitivity(_ value: Double) {
           audioSensitivity = value
           engine.inputNode.volume = Float(value)
       }
    private func measureLevel(buffer: AVAudioPCMBuffer) -> Float {
        // Pointer to channel of arrays grabs left/mono channel
        guard let channelData = buffer.floatChannelData?[0] else { return 0 }
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return 0 }
        
        // RMS Caculation
        let sum = (0..<frameCount).reduce(Float(0)) { $0 + channelData[$1] * channelData[$1] }
        return sqrt(sum / Float(frameCount))

    }
}
