//
//  WebSocketServer.swift
//  AudioHandoff
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation
import Network

@MainActor
final class WebSocketServer {

    static let shared = WebSocketServer()

    private init() {}

    private var listener: NWListener?
    private var browser: NWBrowser?
    private var connections: [NWConnection] = []
    private var outgoingEndpoints: Set<String> = []
    
    private(set) var connectionCount = 0
    private(set) var listenerPort: NWEndpoint.Port?
    
    func start() {
        startListener()
        startBrowser()
    }

    func startListener() {
        do {
            listener = try NWListener(
                using: .tcp
            )

            let localDeviceName = Host.current().localizedName ?? "AudioHandoff-Mac"
            listener?.service = NWListener.Service(
                name: localDeviceName,
                type: "_audiohandoff._tcp"
            )

            listener?.newConnectionHandler = { [weak self] connection in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    print("📱 Incoming Peer Connection Accepted")
                    self.setupConnection(connection)
                }
            }

            listener?.stateUpdateHandler = { [weak self] state in
                Task { @MainActor [weak self] in
                    print("🌐 Server State:", state)
                    if case .ready = state {
                        self?.listenerPort = self?.listener?.port
                        print("🌐 Port:", self?.listenerPort ?? .any)
                    }
                }
            }

            listener?.start(
                queue: .main
            )
            print("✅ WebSocketServer (TCP Listener) Started")
        } catch {
            print("❌ Server Error:", error)
        }
    }

    func startBrowser() {
        browser = NWBrowser(
            for: .bonjour(
                type: "_audiohandoff._tcp",
                domain: nil
            ),
            using: .tcp
        )

        browser?.browseResultsChangedHandler = { [weak self] results, changes in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let localDeviceName = Host.current().localizedName ?? "AudioHandoff-Mac"

                for result in results {
                    let endpoint = result.endpoint
                    
                    // Ignore self
                    if case let .service(name, _, _, _) = endpoint {
                        if name == localDeviceName {
                            continue
                        }
                    }

                    let endpointKey = endpoint.debugDescription
                    guard !self.outgoingEndpoints.contains(endpointKey) else {
                        continue
                    }

                    print("📡 Discovered Remote Peer: \(endpoint)")
                    self.outgoingEndpoints.insert(endpointKey)

                    let connection = NWConnection(to: endpoint, using: .tcp)
                    self.setupConnection(connection)
                }
            }
        }

        browser?.stateUpdateHandler = { state in
            print("📡 Browser State Changed:", state)
        }

        browser?.start(queue: .main)
        print("✅ Bonjour Browser Started")
    }

    private func setupConnection(_ connection: NWConnection) {
        connections.append(connection)
        connectionCount = connections.count
        print("📱 Total Peer Connections: \(connectionCount)")

        connection.stateUpdateHandler = { [weak self, weak connection] state in
            Task { @MainActor [weak self, weak connection] in
                guard let self, let connection else { return }
                print("📱 Connection State:", state)

                switch state {
                case .ready:
                    // Send current local state to this connection immediately
                    if let localState = AppState.shared?.state {
                        self.sendState(localState, to: connection)
                    }
                    self.receive(from: connection)
                case .failed, .cancelled:
                    self.removeConnection(connection)
                default:
                    break
                }
            }
        }

        connection.start(queue: .main)
    }

    private func removeConnection(_ connection: NWConnection) {
        if let index = connections.firstIndex(where: { $0 === connection }) {
            connections.remove(at: index)
            connectionCount = connections.count
            print("📱 Peer disconnected. Remaining connections: \(connectionCount)")
        }

        let endpointKey = connection.endpoint.debugDescription
        outgoingEndpoints.remove(endpointKey)
    }

    func broadcast(_ state: DeviceState) {
        print("📤 Broadcasting local state:", state)
        for connection in connections {
            sendState(state, to: connection)
        }
    }

    private func sendState(_ state: DeviceState, to connection: NWConnection) {
        do {
            let data = try JSONEncoder().encode(state)
            connection.send(
                content: data,
                completion: .contentProcessed { error in
                    if let error {
                        print("❌ Send Error:", error)
                    }
                }
            )
        } catch {
            print("❌ Encode Error:", error)
        }
    }

    private func receive(from connection: NWConnection) {
        connection.receive(
            minimumIncompleteLength: 1,
            maximumLength: 65536
        ) { [weak self, weak connection] data, _, isComplete, error in
            Task { @MainActor [weak self, weak connection] in
                guard let self, let connection else { return }

                if let data, !data.isEmpty {
                    do {
                        let remoteState = try JSONDecoder().decode(DeviceState.self, from: data)
                        print("📥 Received Remote State:", remoteState)
                        
                        if let cmd = remoteState.command {
                            if cmd == "disconnect_device" {
                                print("📥 Received remote command: disconnect_device. Executing local disconnect...")
                                BluetoothController.shared.disconnectBuds()
                            }
                        }
                        
                        AppState.shared?.handleRemoteStateReceived(remoteState)
                    } catch {
                        print("❌ Decode Error on received data:", error)
                    }
                }

                if error == nil && !isComplete {
                    self.receive(from: connection)
                } else if error != nil || isComplete {
                    self.removeConnection(connection)
                }
            }
        }
    }
}
