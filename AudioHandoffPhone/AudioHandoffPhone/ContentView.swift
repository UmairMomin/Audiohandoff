import SwiftUI

struct ContentView: View {
    @State private var appState = AppState()

    var body: some View {
        ZStack {
            // Elegant background gradient
            LinearGradient(
                colors: [Color(red: 0.1, green: 0.12, blue: 0.16), Color(red: 0.05, green: 0.06, blue: 0.08)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Header
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                    Text("AudioHandoff")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer()
                    // Connection Status Badge
                    HStack(spacing: 6) {
                        Circle()
                            .fill(appState.connectionCount > 0 ? Color.green : Color.orange)
                            .frame(width: 8, height: 8)
                        Text(appState.connectionCount > 0 ? "Connected (\(appState.connectionCount))" : "Searching...")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(20)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Local Device Card
                        DeviceCard(
                            title: "This iPhone",
                            icon: "iphone",
                            state: appState.state,
                            isLocal: true
                        )
                        
                        // Remote Device Card
                        if let remoteState = appState.remoteState {
                            DeviceCard(
                                title: "Remote Mac",
                                icon: "macbook",
                                state: remoteState,
                                isLocal: false
                            )
                        } else {
                            VStack(spacing: 16) {
                                ProgressView()
                                    .tint(.blue)
                                Text("Waiting for macOS Peer state...")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 40)
                            .background(Color.white.opacity(0.04))
                            .cornerRadius(24)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
    }
}

struct DeviceCard: View {
    let title: String
    let icon: String
    let state: DeviceState
    let isLocal: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isLocal ? .blue : .purple)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                Text(state.device.uppercased())
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(isLocal ? Color.blue.opacity(0.2) : Color.purple.opacity(0.2))
                    .foregroundColor(isLocal ? .blue : .purple)
                    .cornerRadius(8)
            }
            
            Divider()
                .background(Color.white.opacity(0.1))
            
            HStack(spacing: 16) {
                // Audio Status Component
                StatusIndicator(
                    active: state.audioActive,
                    activeIcon: "waveform",
                    inactiveIcon: "waveform.slash",
                    activeTitle: "Audio Active",
                    inactiveTitle: "No Audio",
                    activeColor: .green,
                    inactiveColor: .gray
                )
                
                // Buds Status Component
                StatusIndicator(
                    active: state.usingGalaxyBuds,
                    activeIcon: "headphones",
                    inactiveIcon: "headphones.circle",
                    activeTitle: "Galaxy Buds",
                    inactiveTitle: "Other Output",
                    activeColor: .blue,
                    inactiveColor: .gray
                )
            }
            
            if state.timestamp > 0 {
                HStack {
                    Spacer()
                    Text("Updated: " + Date(timeIntervalSinceReferenceDate: state.timestamp).formatted(.dateTime.hour().minute().second()))
                        .font(.system(size: 10, weight: .light, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }
                .padding(.top, 4)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(isLocal ? Color.blue.opacity(0.15) : Color.purple.opacity(0.15), lineWidth: 1.5)
        )
        .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 5)
    }
}

struct StatusIndicator: View {
    let active: Bool
    let activeIcon: String
    let inactiveIcon: String
    let activeTitle: String
    let inactiveTitle: String
    let activeColor: Color
    let inactiveColor: Color
    
    var body: some View {
        HStack {
            Image(systemName: active ? activeIcon : inactiveIcon)
                .font(.body)
                .foregroundColor(active ? activeColor : inactiveColor.opacity(0.7))
            
            Text(active ? activeTitle : inactiveTitle)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(active ? .white : .white.opacity(0.6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(active ? activeColor.opacity(0.12) : Color.white.opacity(0.03))
        )
    }
}

#Preview {
    ContentView()
}

