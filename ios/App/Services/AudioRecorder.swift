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
    var isPlaying = false
    var recording: Data?
    var levels: [Float] = []
    var duration: TimeInterval = 0

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var meterTask: Task<Void, Never>?
    private let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("answer.m4a")
    private let meterInterval = Duration.milliseconds(100)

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
            recorder?.isMeteringEnabled = true
            recorder?.record()
            recording = nil
            levels = []
            isRecording = true
            startMetering()
            return true
        } catch {
            return false
        }
    }

    func stop() {
        duration = recorder?.currentTime ?? 0
        recorder?.stop()
        recorder = nil
        meterTask?.cancel()
        isRecording = false
        recording = try? Data(contentsOf: fileURL)
    }

    // MARK: - Playback

    func togglePlayback() {
        if isPlaying {
            player?.stop()
            isPlaying = false
            return
        }

        guard let recording, let player = try? AVAudioPlayer(data: recording) else { return }
        self.player = player
        player.play()
        isPlaying = true

        Task {
            try? await Task.sleep(for: .seconds(player.duration))
            isPlaying = false
        }
    }

    // MARK: - Helpers

    private func startMetering() {
        meterTask = Task {
            while !Task.isCancelled, let recorder {
                recorder.updateMeters()
                let power = recorder.averagePower(forChannel: 0)
                levels.append(max(0, min(1, (power + 50) / 50)))
                try? await Task.sleep(for: meterInterval)
            }
        }
    }

}
