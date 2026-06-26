//
//  AudioObjectID+Audio.swift
//  AudioHandoff
//
//  Created by Umair Momin on 18/06/26.
//

import Foundation
import AudioToolbox

extension AudioObjectID {

    static let system =
        AudioObjectID(kAudioObjectSystemObject)

    static func readProcessList() throws -> [AudioObjectID] {

        try AudioObjectID.system.readProcessList()
    }
    
    func readProcessIsRunningOutput() -> Bool {

        var address = AudioObjectPropertyAddress(
            mSelector: kAudioProcessPropertyIsRunningOutput,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var value: UInt32 = 0
        var size = UInt32(
            MemoryLayout<UInt32>.size
        )

        let err = AudioObjectGetPropertyData(
            self,
            &address,
            0,
            nil,
            &size,
            &value
        )

        guard err == noErr else {
            return false
        }

        return value == 1
    }

    func readPID() -> pid_t? {

        var address = AudioObjectPropertyAddress(
            mSelector: kAudioProcessPropertyPID,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var value: pid_t = 0
        var size = UInt32(
            MemoryLayout<pid_t>.size
        )

        let err = AudioObjectGetPropertyData(
            self,
            &address,
            0,
            nil,
            &size,
            &value
        )

        guard err == noErr else {
            return nil
        }

        return value
    }
    
    func readProcessList() throws -> [AudioObjectID] {

        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyProcessObjectList,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var dataSize: UInt32 = 0

        var err = AudioObjectGetPropertyDataSize(
            self,
            &address,
            0,
            nil,
            &dataSize
        )

        guard err == noErr else {
            throw NSError()
        }

        var value = [AudioObjectID](
            repeating: 0,
            count: Int(dataSize) /
            MemoryLayout<AudioObjectID>.size
        )

        err = AudioObjectGetPropertyData(
            self,
            &address,
            0,
            nil,
            &dataSize,
            &value
        )

        guard err == noErr else {
            throw NSError()
        }

        return value
    }
    
    
    func readProcessIsRunning() -> Bool {

        var address = AudioObjectPropertyAddress(
            mSelector: kAudioProcessPropertyIsRunning,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var value: UInt32 = 0
        var size = UInt32(
            MemoryLayout<UInt32>.size
        )

        let err = AudioObjectGetPropertyData(
            self,
            &address,
            0,
            nil,
            &size,
            &value
        )

        guard err == noErr else {
            return false
        }

        return value == 1
    }
}
