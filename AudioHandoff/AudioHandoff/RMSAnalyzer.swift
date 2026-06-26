//
//  RMSAnalyzer.swift
//  AudioHandoff
//
//  Created by Umair Momin on 18/06/26.
//

import Foundation
import AVFoundation

enum RMSAnalyzer {

    static func rms(from buffer: AVAudioPCMBuffer) -> Float {

        guard let channelData = buffer.floatChannelData else {
            return 0
        }

        let channel = channelData[0]
        let frameCount = Int(buffer.frameLength)

        guard frameCount > 0 else {
            return 0
        }

        var sum: Float = 0

        for i in 0..<frameCount {
            let sample = channel[i]
            sum += sample * sample
        }

        return sqrt(sum / Float(frameCount))
    }
}
