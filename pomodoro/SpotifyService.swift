import Foundation

class SpotifyService: ObservableObject {
    // Lofi Beats playlist URI
    private let lofiPlaylistURI = "spotify:playlist:37i9dQZF1DWWQRwui0ExPn"
    
    func toggleLofi(shouldPlay: Bool) {
        if shouldPlay {
            playLofi()
        } else {
            pause()
        }
    }
    
    private func playLofi() {
        let script = """
        tell application "Spotify"
            if not running then
                activate
                delay 2
            end if
            set shuffling to true
            play track "\(lofiPlaylistURI)"
        end tell
        """
        runAppleScript(script)
    }
    
    func pause() {
        let script = """
        if application "Spotify" is running then
            tell application "Spotify"
                pause
            end tell
        end if
        """
        runAppleScript(script)
    }
    
    private func runAppleScript(_ source: String) {
        var error: NSDictionary?
        if let scriptObject = NSAppleScript(source: source) {
            scriptObject.executeAndReturnError(&error)
            if let error = error {
                print("Spotify AppleScript Error: \(error)")
            }
        }
    }
}
