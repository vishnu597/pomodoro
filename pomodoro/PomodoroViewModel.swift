import Foundation
import Combine
import AppKit

enum TimerMode {
    case work
    case breakMode
}

class PomodoroViewModel: ObservableObject {
    @Published var timeRemaining: Int = 25 * 60
    @Published var isActive: Bool = false
    @Published var mode: TimerMode = .work
    @Published var isLofiPlaying: Bool = false {
        didSet {
            spotifyService.toggleLofi(shouldPlay: isLofiPlaying)
        }
    }
    @Published var isRainPlaying: Bool = false {
        didSet {
            audioService.toggleRain(shouldPlay: isRainPlaying)
        }
    }
    
    @Published var menuBarIcon: NSImage?
    
    // Configuration
    @Published var workDuration: Int {
        didSet { UserDefaults.standard.set(workDuration, forKey: "workDuration") }
    }
    @Published var shortBreakDuration: Int {
        didSet { UserDefaults.standard.set(shortBreakDuration, forKey: "shortBreakDuration") }
    }
    @Published var longBreakDuration: Int {
        didSet { UserDefaults.standard.set(longBreakDuration, forKey: "longBreakDuration") }
    }
    @Published var autoStartWork: Bool {
        didSet { UserDefaults.standard.set(autoStartWork, forKey: "autoStartWork") }
    }
    @Published var autoStartBreak: Bool {
        didSet { UserDefaults.standard.set(autoStartBreak, forKey: "autoStartBreak") }
    }
    @Published var rainVolume: Float {
        didSet {
            UserDefaults.standard.set(rainVolume, forKey: "rainVolume")
            audioService.setVolume(rainVolume)
        }
    }
    @Published var pauseLofiOnBreak: Bool {
        didSet { UserDefaults.standard.set(pauseLofiOnBreak, forKey: "pauseLofiOnBreak") }
    }
    @Published var pauseRainOnBreak: Bool {
        didSet { UserDefaults.standard.set(pauseRainOnBreak, forKey: "pauseRainOnBreak") }
    }
    
    // State
    @Published var completedWorkSessions: Int = 0
    
    // Closure to show window when timer completes
    var showWindowOnCompletion: (() -> Void)?
    
    private var timer: AnyCancellable?
    private let spotifyService = SpotifyService()
    private let audioService = AudioService()
    
    init() {
        // Load settings or use defaults
        let savedWork = UserDefaults.standard.integer(forKey: "workDuration")
        self.workDuration = savedWork > 0 ? savedWork : 25 * 60
        
        let savedShort = UserDefaults.standard.integer(forKey: "shortBreakDuration")
        self.shortBreakDuration = savedShort > 0 ? savedShort : 5 * 60
        
        let savedLong = UserDefaults.standard.integer(forKey: "longBreakDuration")
        self.longBreakDuration = savedLong > 0 ? savedLong : 15 * 60
        
        self.autoStartWork = UserDefaults.standard.bool(forKey: "autoStartWork")
        self.autoStartBreak = UserDefaults.standard.bool(forKey: "autoStartBreak")
        
        let savedVolume = UserDefaults.standard.float(forKey: "rainVolume")
        self.rainVolume = savedVolume > 0 ? savedVolume : 0.5
        
        self.pauseLofiOnBreak = UserDefaults.standard.bool(forKey: "pauseLofiOnBreak")
        self.pauseRainOnBreak = UserDefaults.standard.bool(forKey: "pauseRainOnBreak")
        
        // Initialize currentTotalTime based on saved duration
        self.currentTotalTime = self.workDuration
        self.timeRemaining = self.workDuration
        
        // Initialize audio service with saved volume
        audioService.setVolume(self.rainVolume)
        
        updateMenuBarIcon()
    }
    
    var totalTime: Int {
        switch mode {
        case .work: return workDuration
        case .breakMode:
            // If the next break is a long break (after 4 work sessions), return long break duration
            // Note: This logic depends on when we switch. 
            // If we are IN break mode, we need to know if it's a long or short break.
            // Let's simplify: The mode switch logic determines the duration.
            // But `totalTime` is computed property. We need to store the *current* total time.
            return currentTotalTime
        }
    }
    
    @Published var currentTotalTime: Int = 25 * 60
    
    var progress: Double {
        return 1.0 - (Double(timeRemaining) / Double(currentTotalTime))
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func toggleTimer() {
        if isActive {
            stopTimer()
        } else {
            startTimer()
        }
    }
    
    func startTimer() {
        isActive = true
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            self?.tick()
        }
    }
    
    func stopTimer() {
        isActive = false
        timer?.cancel()
    }
    
    func resetTimer() {
        stopTimer()
        // Always reset to the start of the first Work interval
        mode = .work
        completedWorkSessions = 0
        currentTotalTime = workDuration
        timeRemaining = currentTotalTime
        updateMenuBarIcon()
    }
    
    // Manually switch to the next logical state
    func skipToNext() {
        stopTimer()
        handleTimerCompletion()
    }
    
    private func tick() {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            stopTimer()
            handleTimerCompletion()
        }
        updateMenuBarIcon()
    }
    
    private func handleTimerCompletion() {
        // Play notification sound
        audioService.playNotification()
        
        // Show window if hidden
        showWindowOnCompletion?()
        
        if mode == .work {
            completedWorkSessions += 1
            mode = .breakMode
            
            // Pause audio if settings enabled
            if pauseLofiOnBreak && isLofiPlaying {
                isLofiPlaying = false
            }
            if pauseRainOnBreak && isRainPlaying {
                isRainPlaying = false
            }
            
            // Check for Long Break (every 4th work session)
            if completedWorkSessions % 4 == 0 {
                currentTotalTime = longBreakDuration
            } else {
                currentTotalTime = shortBreakDuration
            }
            
            timeRemaining = currentTotalTime
            
            if autoStartBreak {
                startTimer()
            }
        } else {
            // Break is done, back to work
            mode = .work
            currentTotalTime = workDuration
            timeRemaining = currentTotalTime
            
            if autoStartWork {
                startTimer()
            }
        }
        updateMenuBarIcon()
    }
    
    // Called when settings change to update current timer if needed
    func updateDurations() {
        if mode == .work {
            // Only update if we haven't started? Or just update the total?
            // For simplicity, if the user changes settings, we update the *next* timer, 
            // unless we are currently reset.
            if !isActive && timeRemaining == currentTotalTime {
                currentTotalTime = workDuration
                timeRemaining = workDuration
                updateMenuBarIcon()
            }
        }
    }
    
    private func updateMenuBarIcon() {
        let text = timeString
        let font = NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium)
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.white
        ]
        let attributedString = NSAttributedString(string: text, attributes: attributes)
        let textSize = attributedString.size()
        
        let paddingX: CGFloat = 6
        let paddingY: CGFloat = 1.5
        let width = textSize.width + (paddingX * 2)
        let height = textSize.height + (paddingY * 2)
        let size = NSSize(width: width, height: height)
        
        let image = NSImage(size: size)
        image.lockFocus()
        
        // Draw Capsule Border
        // Inset rect by half line width to prevent clipping
        let lineWidth: CGFloat = 1.0
        let rect = NSRect(x: lineWidth/2, y: lineWidth/2, width: width - lineWidth, height: height - lineWidth)
        let path = NSBezierPath(roundedRect: rect, xRadius: 5.0, yRadius: 5.0)
        path.lineWidth = lineWidth
        NSColor.black.setStroke()
        path.stroke()
        
        // Draw Text
        let textRect = NSRect(
            x: (width - textSize.width) / 2,
            y: (height - textSize.height) / 2 + 0.5, // Subtle vertical centering adjustment
            width: textSize.width,
            height: textSize.height
        )
        
        let templateAttributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor.black
        ]
        text.draw(in: textRect, withAttributes: templateAttributes)
        
        image.unlockFocus()
        image.isTemplate = true
        
        menuBarIcon = image
    }
}
