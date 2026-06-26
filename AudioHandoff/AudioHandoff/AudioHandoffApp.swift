//
//  AudioHandoffApp.swift
//  AudioHandoff
//
//  Created by Umair Momin on 18/06/26.
//

import SwiftUI

@main
struct AudioHandoffApp: App {

    @StateObject private var appState = AppState()
    
    

    private let monitor = AudioMonitor()
//    private let bluetoothMonitor = BluetoothMonitor()
    private let outputMonitor = OutputDeviceMonitor()
//    private static let testClient = TestClient()
    
    init() {
        
//        testBluetooth()
//        testOutputDevice()
        WebSocketServer.shared.start()
//        DispatchQueue.main.asyncAfter(
//            deadline: .now() + 2
//        ) {
//
//            AudioHandoffApp.testClient.connect()
//        }
        
        NotificationManager.shared
            .requestPermission()
        
//        NotificationManager.shared.showNotification(
//            title: "AudioHandoff",
//            body: "Notifications are working."
//        )
        
        monitor.onAudioStateChanged = { active in

            DispatchQueue.main.async {

                NotificationCenter.default.post(
                    name: .audioStateChanged,
                    object: active
                )
            }
        }
        

        monitor.startMonitoring()
        
        outputMonitor.onOutputChanged = { active in

            DispatchQueue.main.async {

                NotificationCenter.default.post(
                    name: .outputDeviceChanged,
                    object: active
                )
            }
        }
        
        outputMonitor.startMonitoring()
        
//
//        bluetoothMonitor.onConnectionChanged = { connected in
//
//            DispatchQueue.main.async {
//
//                NotificationCenter.default.post(
//                    name: .budsConnectionChanged,
//                    object: connected
//                )
//            }
//        }
//        
//        bluetoothMonitor.startMonitoring()
    }

    var body: some Scene {

        MenuBarExtra {

            VStack(alignment: .leading) {

                Text(
                    appState.state.audioActive
                    ? "🎧 Audio Active"
                    : "🔇 No Audio"
                )

                Divider()

                Text(
                    appState.state.usingGalaxyBuds
                    ? "🟢 Galaxy Buds"
                    : "🔴 Other Output"
                )
            }
            .padding()

        } label: {

            Image(
                systemName:
                    appState.state.audioActive
                    ? "headphones"
                    : "speaker.slash"
            )
        }
    }
}
