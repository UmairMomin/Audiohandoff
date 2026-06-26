//
//  BluetoothTest.swift
//  AudioHandoff
//
//  Created by Umair Momin on 20/06/26.
//

import IOBluetooth

func testBluetooth() {

    print("🔥 testBluetooth called")

    let rawDevices = IOBluetoothDevice.pairedDevices()

    print("Raw devices:", rawDevices ?? "nil")

    guard let devices = rawDevices as? [IOBluetoothDevice] else {

        print("❌ Cast failed")

        if let rawDevices {
            print("Type:", type(of: rawDevices))
        }

        return
    }

    print("✅ Device Count:", devices.count)

    for device in devices {

        print("Name:", device.name ?? "Unknown")
        print("Address:", device.addressString ?? "Unknown")
        print("Connected:", device.isConnected())
        print("--------------")
    }
}
