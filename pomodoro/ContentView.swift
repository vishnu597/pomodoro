import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: PomodoroViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            Text(viewModel.mode == .work ? "Focus Time" : "Break Time")
                .font(.headline)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            // Timer Circle
            ZStack {
                Circle()
                    .stroke(lineWidth: 15)
                    .opacity(0.3)
                    .foregroundColor(Color.gray)
                
                Circle()
                    .trim(from: 0.0, to: CGFloat(1.0 - viewModel.progress))
                    .stroke(style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round))
                    .foregroundColor(viewModel.mode == .work ? Color.blue : Color.green)
                    .rotationEffect(Angle(degrees: 270.0))
                    .animation(.linear, value: viewModel.progress)
                
                Text(viewModel.timeString)
                    .font(.system(size: 40, weight: .bold, design: .monospaced))
            }
            .frame(width: 200, height: 200)
            .padding()
            
            // Controls
            StartButton(viewModel: viewModel)
            
            Divider()
            
            // Toggles
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "music.note")
                        .frame(width: 24)
                    Text("Lofi Beats")
                    Spacer()
                    Toggle("", isOn: $viewModel.isLofiPlaying)
                        .toggleStyle(ColoredToggleStyle())
                        .labelsHidden()
                }
                
                HStack {
                    Image(systemName: "cloud.rain")
                        .frame(width: 24)
                    Text("Rain Sounds")
                    Spacer()
                    Toggle("", isOn: $viewModel.isRainPlaying)
                        .toggleStyle(ColoredToggleStyle())
                        .labelsHidden()
                }
                
                if viewModel.isRainPlaying {
                    HStack {
                        Image(systemName: "speaker.wave.1.fill")
                            .foregroundColor(.secondary)
                            .font(.caption)
                        Slider(value: $viewModel.rainVolume, in: 0...1)
                            .tint(.blue)
                        Image(systemName: "speaker.wave.3.fill")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .padding(.horizontal, 4)
                }
            }
            .animation(.easeInOut, value: viewModel.isRainPlaying)
            .padding(.horizontal)
        }
        .padding()
        .frame(width: 300)
        .background(VisualEffectView(material: .hudWindow, blendingMode: .behindWindow))
        .cornerRadius(12)
        .overlay(alignment: .topLeading) {
            CloseButton()
                .padding(12)
        }
        .overlay(alignment: .topTrailing) {
            HStack(spacing: 8) {
                ResetButton(viewModel: viewModel)
                
                Menu {
                // Work Duration
                Menu("Work Duration") {
                    Picker("Work Duration", selection: Binding(
                        get: { viewModel.workDuration / 60 },
                        set: { minutes in
                            viewModel.workDuration = minutes * 60
                            viewModel.updateDurations()
                        }
                    )) {
                        ForEach([1, 15, 20, 25, 30, 45, 60, 90], id: \.self) { minutes in
                            Text("\(minutes) min").tag(minutes)
                        }
                    }
                    .pickerStyle(.inline)
                }
                
                // Break Duration
                Menu("Break Duration") {
                    Picker("Short Break", selection: Binding(
                        get: { viewModel.shortBreakDuration / 60 },
                        set: { viewModel.shortBreakDuration = $0 * 60 }
                    )) {
                        Text("1 min").tag(1)
                        Text("5 min").tag(5)
                        Text("10 min").tag(10)
                    }
                    .pickerStyle(.inline)
                    
                    Divider()
                    
                    Picker("Long Break", selection: Binding(
                        get: { viewModel.longBreakDuration / 60 },
                        set: { viewModel.longBreakDuration = $0 * 60 }
                    )) {
                        Text("1 min").tag(1)
                        Text("10 min").tag(10)
                        Text("15 min").tag(15)
                        Text("20 min").tag(20)
                        Text("30 min").tag(30)
                    }
                    .pickerStyle(.inline)
                }
                
                // Auto Start
                Menu("Auto Start") {
                    Toggle("Auto Start Work Timer", isOn: $viewModel.autoStartWork)
                    Toggle("Auto Start Break Timer", isOn: $viewModel.autoStartBreak)
                }
                
                // Audio
                Menu("Audio") {
                    Toggle("Pause Lofi Beats on Break", isOn: $viewModel.pauseLofiOnBreak)
                    Toggle("Pause Rain Sounds on Break", isOn: $viewModel.pauseRainOnBreak)
                }
                
                Divider()
                
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            } label: {
                SettingsButton()
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            }
            .padding(12)
        }
    }
}

struct CloseButton: View {
    @State private var isHovering = false
    
    var body: some View {
        Button(action: {
            NSApp.keyWindow?.orderOut(nil)
        }) {
            Image(systemName: "xmark")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(isHovering ? .primary : .secondary)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(isHovering ? Color.secondary.opacity(0.4) : Color.secondary.opacity(0.2))
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovering = hovering
            }
        }
    }
}

struct ResetButton: View {
    @ObservedObject var viewModel: PomodoroViewModel
    @State private var isHovering = false
    
    var body: some View {
        Button(action: viewModel.resetTimer) {
            Image(systemName: "arrow.counterclockwise")
                .foregroundColor(isHovering ? .primary : .secondary)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(isHovering ? Color.secondary.opacity(0.2) : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovering = hovering
            }
        }
    }
}

struct StartButton: View {
    @ObservedObject var viewModel: PomodoroViewModel
    @State private var isHovering = false
    
    var body: some View {
        Button(action: viewModel.toggleTimer) {
            Image(systemName: viewModel.isActive ? "pause.circle.fill" : "play.circle.fill")
                .resizable()
                .frame(width: 50, height: 50)
                .foregroundColor(.primary)
                .scaleEffect(isHovering ? 1.1 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.1)) {
                isHovering = hovering
            }
        }
    }
}

struct SettingsButton: View {
    @State private var isHovering = false
    
    var body: some View {
        Image(systemName: "gearshape.fill")
            .foregroundColor(isHovering ? .primary : .secondary)
            .frame(width: 24, height: 24)
            .background(
                Circle()
                    .fill(isHovering ? Color.secondary.opacity(0.2) : Color.clear)
            )
            .onHover { hovering in
                withAnimation(.easeInOut(duration: 0.1)) {
                    isHovering = hovering
                }
            }
    }
}

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let visualEffectView = NSVisualEffectView()
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
        visualEffectView.state = .active
        return visualEffectView
    }
    
    func updateNSView(_ visualEffectView: NSVisualEffectView, context: Context) {
        visualEffectView.material = material
        visualEffectView.blendingMode = blendingMode
    }
}

struct ColoredToggleStyle: ToggleStyle {
    var onColor: Color = .blue
    var offColor: Color = .gray.opacity(0.5)
    var thumbColor: Color = .white
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            RoundedRectangle(cornerRadius: 16)
                .fill(configuration.isOn ? onColor : offColor)
                .frame(width: 32, height: 18)
                .overlay(
                    Circle()
                        .fill(thumbColor)
                        .padding(2)
                        .offset(x: configuration.isOn ? 7 : -7)
                )
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        configuration.isOn.toggle()
                    }
                }
        }
    }
}

#Preview {
    ContentView(viewModel: PomodoroViewModel())
}
