//
//  AudioRouteMonitor.swift
//  AudioHandoffPhone
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation
import AVFoundation

@MainActor
final class AudioRouteMonitor {
    var onStateChanged: ((Bool, Bool) -> Void)? // (audioActive, usingGalaxyBuds)
    
    private var timer: Timer?
    private var lastAudioActive = false
    private var lastUsingGalaxyBuds = false
    
    init() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("❌ iOS AudioRouteMonitor error: \(error)")
        }
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
    }
    
    func startMonitoring() {
        checkState()
        // Poll for audio active status every 0.5s since iOS does not notify when other apps start playing
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.checkState()
            }
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc private func handleRouteChange(notification: Notification) {
        Task { @MainActor in
            checkState()
        }
    }
    
    private func checkState() {
        let session = AVAudioSession.sharedInstance()
        let audioActive = session.isOtherAudioPlaying
        
        let currentRoute = session.currentRoute
        let usingGalaxyBuds = currentRoute.outputs.contains { port in
            port.portName.localizedCaseInsensitiveContains("Galaxy Buds")
        }
        
        if audioActive != lastAudioActive || usingGalaxyBuds != lastUsingGalaxyBuds {
            lastAudioActive = audioActive
            lastUsingGalaxyBuds = usingGalaxyBuds
            print("📱 iOS AudioStateChanged: audioActive=\(audioActive), usingGalaxyBuds=\(usingGalaxyBuds)")
            onStateChanged?(audioActive, usingGalaxyBuds)
        }
    }
}
