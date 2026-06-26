//
//  AudioProcessMonitor.swift
//  AudioHandoff
//

import Foundation
import AudioToolbox
import AppKit

@MainActor
final class AudioProcessMonitor {

    var onAudioStateChanged: ((Bool) -> Void)?

    private var timer: Timer?

    // Current stable state
    private var lastState = false

    // Debounce counters
    private var activeCount = 0
    private var inactiveCount = 0

    func startMonitoring() {

        timer = Timer.scheduledTimer(
            withTimeInterval: 0.25,
            repeats: true
        ) { [weak self] _ in

            Task { @MainActor [weak self] in
                self?.checkAudioProcesses()
            }
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func checkAudioProcesses() {

        do {

            let processes = try AudioObjectID.readProcessList()

            let activeProcesses = processes.filter {
                $0.readProcessIsRunningOutput()
            }

            let rawAudioState = !activeProcesses.isEmpty

            if rawAudioState {

                activeCount += 1
                inactiveCount = 0

            } else {

                inactiveCount += 1
                activeCount = 0
            }

            var stableState = lastState

            // 0.25 sec × 3 = 0.75 sec confirmation
            if activeCount >= 3 {
                stableState = true
            }

            if inactiveCount >= 3 {
                stableState = false
            }

            guard stableState != lastState else {
                return
            }

            if stableState {

//                let processNames = activeProcesses.compactMap { process in
//
//                    guard let pid = process.readPID() else {
//                        return nil
//                    }
//
//                    return NSRunningApplication(
//                        p		675rocessIdentifier: pid
//                    )?.localizedName ?? "Unknown"
//                }

                print("🎧 AUDIO STARTED")
//                print("Processes:", processNames)

            } else {

                print("🔇 AUDIO STOPPED")
            }

            lastState = stableState
            
//            if stableState {
//
//                NotificationManager.shared
//                    .showNotification(
//                        title: "🎧 Audio Started",
//                        body: "Media playback detected."
//                    )
//            }

            onAudioStateChanged?(stableState)

        } catch {

            print("ERROR:", error)
        }
    }
}
