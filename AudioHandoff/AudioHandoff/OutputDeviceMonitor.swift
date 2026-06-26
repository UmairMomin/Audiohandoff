//
//  OutputDeviceMonitor.swift
//  AudioHandoff
//
//  Created by Umair Momin on 22/06/26.
//
import Foundation
import CoreAudio

@MainActor
final class OutputDeviceMonitor {

    var onOutputChanged: ((Bool) -> Void)?

    private var timer: Timer?
    private var lastState = false

    func startMonitoring() {

        timer = Timer.scheduledTimer(
            withTimeInterval: 1.0,
            repeats: true
        ) { [weak self] _ in

            Task { @MainActor [weak self] in
                self?.checkOutputDevice()
            }
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func checkOutputDevice() {

        var deviceID = AudioDeviceID(0)

        var size = UInt32(
            MemoryLayout<AudioDeviceID>.size
        )

        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &address,
            0,
            nil,
            &size,
            &deviceID
        )

        guard status == noErr else {
            return
        }

        var name: Unmanaged<CFString>? = nil
        var nameSize = UInt32(
            MemoryLayout<Unmanaged<CFString>?>.size
        )

        address.mSelector = kAudioObjectPropertyName

        AudioObjectGetPropertyData(
            deviceID,
            &address,
            0,
            nil,
            &nameSize,
            &name
        )

        let deviceName = name?.takeRetainedValue() as String? ?? ""

        let isUsingGalaxyBuds =
            deviceName.contains("Galaxy Buds")

        guard isUsingGalaxyBuds != lastState else {
            return
        }

        lastState = isUsingGalaxyBuds

        print(
            isUsingGalaxyBuds
            ? "🟢 Galaxy Buds Active Output"
            : "🔴 Galaxy Buds Not Active Output"
        )

        onOutputChanged?(isUsingGalaxyBuds)
    }
}
