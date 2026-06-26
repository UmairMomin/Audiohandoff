//
//  AppState.swift
//  AudioHandoff
//
//  Created by Umair Momin on 18/06/26.
//

import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {

    static var shared: AppState?

    @Published var state = DeviceState(device: "mac")
    @Published var remoteState: DeviceState?
    
    private let decisionEngine = DecisionEngine()
    
    init() {
        AppState.shared = self

        NotificationCenter.default.addObserver(
            forName: .audioStateChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            
            guard let active = notification.object as? Bool else {
                return
            }

            Task { @MainActor [weak self] in

                guard let self else { return }

                self.state.audioActive = active
                self.state.timestamp = Date().timeIntervalSinceReferenceDate

                self.decisionEngine.evaluate(
                    localState: self.state,
                    remoteState: self.remoteState
                )

                WebSocketServer.shared.broadcast(self.state)
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .outputDeviceChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            
            guard let active = notification.object as? Bool else {
                return
            }

            Task { @MainActor [weak self] in

                guard let self else { return }

                self.state.usingGalaxyBuds = active
                self.state.timestamp = Date().timeIntervalSinceReferenceDate

                self.decisionEngine.evaluate(
                    localState: self.state,
                    remoteState: self.remoteState
                )

                WebSocketServer.shared.broadcast(self.state)
            }
        }
    }

    func handleRemoteStateReceived(_ remote: DeviceState) {
        self.remoteState = remote
        self.decisionEngine.evaluate(
            localState: self.state,
            remoteState: remote
        )
    }
}
