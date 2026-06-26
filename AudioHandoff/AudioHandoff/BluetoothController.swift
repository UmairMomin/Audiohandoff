//
//  BluetoothController.swift
//  AudioHandoff
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation
import IOBluetooth

@MainActor
final class BluetoothController {
    static let shared = BluetoothController()
    private init() {}
    
    func connectBuds() {
        print("🔵 BluetoothController: Initiating connection search...")
        Task.detached(priority: .userInitiated) {
            guard let devices = IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] else {
                print("❌ BluetoothController: Cast to IOBluetoothDevice failed")
                return
            }
            for device in devices {
                if let name = device.name, name.localizedCaseInsensitiveContains("Galaxy Buds") {
                    print("🔵 BluetoothController: Connecting to \(name)...")
                    let status = device.openConnection()
                    if status == kIOReturnSuccess {
                        print("✅ BluetoothController: Connection successful to \(name)")
                    } else {
                        print("❌ BluetoothController: Connection failed to \(name) with status: \(status)")
                    }
                }
            }
        }
    }
    
    func disconnectBuds() {
        print("🔵 BluetoothController: Initiating disconnection search...")
        Task.detached(priority: .userInitiated) {
            guard let devices = IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] else {
                print("❌ BluetoothController: Cast to IOBluetoothDevice failed")
                return
            }
            for device in devices {
                if let name = device.name, name.localizedCaseInsensitiveContains("Galaxy Buds") {
                    print("🔵 BluetoothController: Disconnecting \(name)...")
                    let status = device.closeConnection()
                    if status == kIOReturnSuccess {
                        print("✅ BluetoothController: Disconnected successfully from \(name)")
                    } else {
                        print("❌ BluetoothController: Disconnect failed for \(name) with status: \(status)")
                    }
                }
            }
        }
    }
}
