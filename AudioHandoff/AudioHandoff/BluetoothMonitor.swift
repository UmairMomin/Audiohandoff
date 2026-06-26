//
//  BluetoothMonitor.swift
//  AudioHandoff
//
//  Created by Umair Momin on 20/06/26.
//

import Foundation

@MainActor
final class BluetoothMonitor {

    var onConnectionChanged: ((Bool) -> Void)?

    private var timer: Timer?
    private var lastState = false

    func startMonitoring() {
        
        print("🚀 Bluetooth Monitor Started")

        timer = Timer.scheduledTimer(
            withTimeInterval: 2.0,
            repeats: true
        ) { [weak self] _ in

            self?.checkConnection()
        }
    }

    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }

    private func checkConnection() {

        print("🔍 Checking Bluetooth...")

        let process = Process()

        process.executableURL = URL(
            fileURLWithPath: "/usr/sbin/system_profiler"
        )

        process.arguments = [
            "SPBluetoothDataType"
        ]

        let pipe = Pipe()

        process.standardOutput = pipe

        do {

            try process.run()

            process.waitUntilExit()

            let data =
                pipe.fileHandleForReading
                    .readDataToEndOfFile()

            let output =
                String(
                    data: data,
                    encoding: .utf8
                ) ?? ""

            print("========== BLUETOOTH OUTPUT ==========")
            print(output)
            print("======================================")

        } catch {

            print("Bluetooth Error:", error)
        }
    }
}
