//
//  AudioManager.swift
//  CashflowGame
//
//  Created by Minh on 2025-09-09
//

import Foundation
import AVFoundation

final class AudioManager: NSObject, AVAudioPlayerDelegate {
    static let shared = AudioManager()

    private var musicPlayer: AVAudioPlayer?
    private var sfxPlayers: [AVAudioPlayer] = []

    private override init() {
        super.init()
    }

    // MARK: - Background Music
    func playMusic(fileName: String, fileExtension: String = "mp3") {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
            print("❌ Could not find music file \(fileName).\(fileExtension)")
            return
        }

        do {
            musicPlayer = try AVAudioPlayer(contentsOf: url)
            musicPlayer?.numberOfLoops = -1 // loop forever
            musicPlayer?.volume = 0.5
            musicPlayer?.play()
        } catch {
            print("❌ Error playing music: \(error.localizedDescription)")
        }
    }

    func stopMusic() {
        musicPlayer?.stop()
        musicPlayer = nil
    }

    // MARK: - Sound Effects
    func playSoundEffect(fileName: String, fileExtension: String = "wav") {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
            print("❌ Could not find sound effect file \(fileName).\(fileExtension)")
            return
        }

        do {
            let sfxPlayer = try AVAudioPlayer(contentsOf: url)
            sfxPlayer.delegate = self
            sfxPlayer.prepareToPlay()
            sfxPlayer.play()
            sfxPlayers.append(sfxPlayer)
        } catch {
            print("❌ Error playing sound effect: \(error.localizedDescription)")
        }
    }

    // MARK: - AVAudioPlayerDelegate
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        sfxPlayers.removeAll { $0 == player }
    }
}

