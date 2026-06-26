//
//  DeviceState.swift
//  AudioHandoffPhone
//
//  Created by Umair Momin on 22/06/26.
//

import Foundation

struct DeviceState: Codable, Equatable {
    var device: String = "iphone"
    var audioActive: Bool = false
    var usingGalaxyBuds: Bool = false
    var timestamp: Double = 0.0
    var command: String? = nil
}
