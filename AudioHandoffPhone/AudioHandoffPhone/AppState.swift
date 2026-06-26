//
//  AppState.swift
//  AudioHandoffPhone
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class AppState {
    static var shared: AppState?
    
    var state = DeviceState(device: "iphone")
    var remoteState: DeviceState?
    var connectionCount = 0
    
    private let monitor = AudioRouteMonitor()
    private let decisionEngine = DecisionEngine()
    
    init() {
        AppState.shared = self
        
        NotificationManager.shared.requestPermission()
        
        monitor.onStateChanged = { [weak self] audioActive, usingGalaxyBuds in
            guard let self else { return }
            self.state.audioActive = audioActive
            self.state.usingGalaxyBuds = usingGalaxyBuds
            self.state.timestamp = Date().timeIntervalSinceReferenceDate
            
            self.decisionEngine.evaluate(
                localState: self.state,
                remoteState: self.remoteState
            )
            
            PeerSessionManager.shared.broadcast(self.state)
        }
        
        monitor.startMonitoring()
        
        PeerSessionManager.shared.onRemoteStateReceived = { [weak self] remoteState in
            self?.handleRemoteStateReceived(remoteState)
        }
        
        PeerSessionManager.shared.onConnectionCountChanged = { [weak self] count in
            self?.connectionCount = count
        }
        
        PeerSessionManager.shared.start()
    }
    
    func handleRemoteStateReceived(_ remote: DeviceState) {
        self.remoteState = remote
        self.decisionEngine.evaluate(
            localState: self.state,
            remoteState: remote
        )
    }
}
