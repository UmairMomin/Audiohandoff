//
//  DecisionEngine.swift
//  AudioHandoffPhone
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation

@MainActor
final class DecisionEngine {
    private var previousAudioActive = false

    func evaluate(
        localState: DeviceState,
        remoteState: DeviceState?
    ) {
        let audioStarted = localState.audioActive && !previousAudioActive
        previousAudioActive = localState.audioActive

        guard audioStarted else {
            return
        }

        handleAudioStarted(
            localState: localState,
            remoteState: remoteState
        )
    }

    private func handleAudioStarted(
        localState: DeviceState,
        remoteState: DeviceState?
    ) {
        // Core Rule: local device starts audio, but remote device is currently using Galaxy Buds
        if let remote = remoteState, remote.usingGalaxyBuds {
            NotificationManager.shared.showNotification(
                title: "Switch Galaxy Buds?",
                body: "Audio started on iPhone. Switch Galaxy Buds to iPhone?"
            )
        } else if localState.usingGalaxyBuds {
            NotificationManager.shared.showNotification(
                title: "🎧 Audio Started",
                body: "Playing through Galaxy Buds on iPhone."
            )
        } else {
            NotificationManager.shared.showNotification(
                title: "🔊 Audio Started",
                body: "Playing through iPhone speakers."
            )
        }
    }
}
