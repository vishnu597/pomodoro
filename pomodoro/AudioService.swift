import Foundation
import AVFoundation

class AudioService: ObservableObject {
    private var player: AVAudioPlayer?
    private var notificationPlayer: AVAudioPlayer?
    private var volume: Float = 0.5
    
    func toggleRain(shouldPlay: Bool) {
        if shouldPlay {
            playRain()
        } else {
            stopRain()
        }
    }
    
    func setVolume(_ volume: Float) {
        self.volume = volume
        player?.volume = volume
    }
    
    private func playRain() {
        if player == nil {
            guard let url = Bundle.main.url(forResource: "rain", withExtension: "mp3") else {
                print("Could not find rain.mp3 in bundle")
                return
            }
            
            do {
                player = try AVAudioPlayer(contentsOf: url)
                player?.numberOfLoops = -1 // Loop indefinitely
                player?.volume = volume
                player?.prepareToPlay()
            } catch {
                print("Error loading audio file: \(error)")
            }
        }
        player?.play()
    }
    
    private func stopRain() {
        player?.pause()
    }
    
    func playNotification() {
        guard let url = Bundle.main.url(forResource: "timer", withExtension: "mp3") else {
            print("Could not find timer.mp3 in bundle")
            return
        }
        
        do {
            notificationPlayer = try AVAudioPlayer(contentsOf: url)
            notificationPlayer?.volume = 1.0
            notificationPlayer?.play()
        } catch {
            print("Error loading notification sound: \(error)")
        }
    }
}
