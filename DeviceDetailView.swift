import SwiftUI

struct DeviceDetailView: View {
    let device: IoTDevice
    @Environment(\.dismiss) private var dismiss
    
    @State private var showTerminal = false
    @State private var showRebootConfirmation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "0f0c29"), Color(hex: "302b63"), Color(hex: "24243e")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Device Header
                        deviceHeader
                        
                        // Quick Actions
                        quickActions
                        
                        // Device Info
                        deviceInfo
                        
                        Spacer(minLength: 100)
                    }
                    .padding(20)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.cyan)
                }
            }
            .sheet(isPresented: $showTerminal) {
                SSHTerminalView(device: device)
            }
            .alert("Reboot Device?", isPresented: $showRebootConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Reboot", role: .destructive) {
                    // TODO: Implement reboot via SSH
                }
            } message: {
                Text("This will restart \(device.name). Any unsaved work will be lost.")
            }
        }
    }
    
    // MARK: - Device Header
    
    private var deviceHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(0.2)
                    .frame(width: 100, height: 100)
                
                Image(systemName: device.icon)
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            Text(device.name)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            Text(device.deviceType.displayName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.cyan)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.cyan.opacity(0.2))
                .clipShape(Capsule())
        }
        .padding(.vertical, 20)
    }
    
    // MARK: - Quick Actions
    
    private var quickActions: some View {
        VStack(spacing: 12) {
            Text("Quick Actions")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                QuickActionButton(
                    icon: "terminal.fill",
                    label: "SSH",
                    color: .green
                ) {
                    showTerminal = true
                }
                
                QuickActionButton(
                    icon: "doc.on.doc",
                    label: "Copy IP",
                    color: .blue
                ) {
                    UIPasteboard.general.string = device.ipAddress
                }
                
                QuickActionButton(
                    icon: "arrow.clockwise",
                    label: "Reboot",
                    color: .orange
                ) {
                    showRebootConfirmation = true
                }
            }
        }
    }
    
    // MARK: - Device Info
    
    private var deviceInfo: some View {
        VStack(spacing: 0) {
            Text("Device Info")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 12)
            
            VStack(spacing: 0) {
                InfoRow(label: "Hostname", value: device.hostname)
                Divider().background(Color.white.opacity(0.1))
                InfoRow(label: "IP Address", value: device.ipAddress.isEmpty ? "Unknown" : device.ipAddress)
                Divider().background(Color.white.opacity(0.1))
                InfoRow(label: "SSH Command", value: device.sshCommand)
                Divider().background(Color.white.opacity(0.1))
                InfoRow(label: "Added", value: device.addedAt.formatted(date: .abbreviated, time: .shortened))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
            )
        }
    }
    
    // MARK: - Actions
}

// MARK: - Quick Action Button

struct QuickActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24, weight: .medium))
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Info Row

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.5))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .padding(.vertical, 12)
    }
}

#Preview {
    DeviceDetailView(device: IoTDevice(
        name: "Living Room Pi",
        hostname: "livingroom-pi.local",
        ipAddress: "192.168.1.100",
        deviceType: .raspberryPi
    ))
}
