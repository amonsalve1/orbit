//
//  AudioRecorder.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import AVFoundation
import Observation

@Observable
final class AudioRecorder {

    // MARK: - Properties

    var isRecording = false
    var recording: Data?

    private var recorder: AVAudioRecorder?
    private let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("answer.m4a")

    // MARK: - Recording

    func start() async -> Bool {
        guard await AVAudioApplication.requestRecordPermission() else { return false }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
            try session.setActive(true)

            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1
            ]
            recorder = try AVAudioRecorder(url: fileURL, settings: settings)
            recorder?.record()
            recording = nil
            isRecording = true
            return true
        } catch {
            return false
        }
    }

    func stop() {
        recorder?.stop()
        recorder = nil
        isRecording = false
        recording = try? Data(contentsOf: fileURL)
    }

}
