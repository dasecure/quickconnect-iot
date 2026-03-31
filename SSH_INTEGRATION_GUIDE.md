# SSH Integration Guide for QuickConnect IoT

## Overview

I've created a **native SSH terminal view** for your QuickConnect app! Currently, it uses a mock SSH client for demonstration, but you can easily integrate a real SSH library.

---

## 🎨 What's Included

### 1. **SSHTerminalView.swift**
A beautiful, native iOS terminal interface with:
- ✅ Real-time command execution
- ✅ Terminal output with line numbers
- ✅ Quick command buttons (ls, status, logs, etc.)
- ✅ Credential management
- ✅ Connection status indicator
- ✅ Dark terminal theme
- ✅ Scrollable output
- ✅ Command history
- ✅ Text selection for copy/paste

### 2. **Updated DeviceDetailView.swift**
- SSH button added to quick actions
- Opens full-screen terminal
- Reboot confirmation dialog
- Copy IP functionality

---

## 📱 User Experience

```
Device Detail → Tap "SSH" → Enter Credentials → Connected!

┌────────────────────────────────────────┐
│ SSH - My Pi                            │
├────────────────────────────────────────┤
│ 🟢 Connected to raspberrypi.local      │
├────────────────────────────────────────┤
│                                        │
│ Terminal Output Here                   │
│ $ ls -la                               │
│ total 48                               │
│ drwxr-xr-x 6 pi pi 4096 ...           │
│                                        │
├────────────────────────────────────────┤
│ [ls] [status] [logs] [top] [df]       │
│ ┌────────────────────────────────────┐ │
│ │ > Enter command...            [↑]  │ │
│ └────────────────────────────────────┘ │
└────────────────────────────────────────┘
```

---

## 🔧 Integrating a Real SSH Library

The current implementation uses a **mock SSH client**. To make it functional, integrate one of these libraries:

### Option 1: NMSSH (Recommended) ⭐

**Pros:**
- Pure Objective-C, works with Swift
- Stable and well-tested
- Supports password and key authentication
- Active maintenance

**Installation:**

1. Add to your `Podfile`:
```ruby
pod 'NMSSH', '~> 2.3.0'
```

2. Run:
```bash
pod install
```

3. Create bridging header if needed

4. Replace the mock `SSHClient` class:

```swift
import NMSSH

class SSHClient {
    let host: String
    let username: String
    let password: String
    private var session: NMSSHSession?
    
    init(host: String, username: String, password: String) {
        self.host = host
        self.username = username
        self.password = password
    }
    
    func connect() async throws {
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global().async {
                do {
                    self.session = NMSSHSession.connect(
                        toHost: self.host,
                        withUsername: self.username
                    )
                    
                    guard let session = self.session, session.isConnected else {
                        throw SSHError.connectionFailed
                    }
                    
                    session.authenticate(byPassword: self.password)
                    
                    guard session.isAuthorized else {
                        throw SSHError.authenticationFailed
                    }
                    
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func execute(_ command: String) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global().async {
                guard let session = self.session, session.isConnected else {
                    continuation.resume(throwing: SSHError.connectionFailed)
                    return
                }
                
                do {
                    var error: NSError?
                    let output = session.channel.execute(command, error: &error)
                    
                    if let error = error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume(returning: output ?? "")
                    }
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    func disconnect() {
        session?.disconnect()
    }
}
```

---

### Option 2: Citadel (Pure Swift)

**Pros:**
- 100% Swift
- Modern async/await support
- SwiftNIO based (high performance)
- Better integration with Swift concurrency

**Installation:**

Add to `Package.swift`:
```swift
dependencies: [
    .package(url: "https://github.com/Bouke/Citadel.git", from: "0.6.0")
]
```

**Implementation:**

```swift
import Citadel

class SSHClient {
    let host: String
    let username: String
    let password: String
    private var client: SSHClient?
    
    init(host: String, username: String, password: String) {
        self.host = host
        self.username = username
        self.password = password
    }
    
    func connect() async throws {
        client = try await Citadel.SSHClient.connect(
            host: host,
            authenticationMethod: .passwordBased(username: username, password: password),
            hostKeyValidator: .acceptAnything()  // In production, validate host key!
        )
    }
    
    func execute(_ command: String) async throws -> String {
        guard let client = client else {
            throw SSHError.connectionFailed
        }
        
        let output = try await client.executeCommand(command)
        return output
    }
    
    func disconnect() async throws {
        try await client?.close()
    }
}
```

---

### Option 3: SwiftSH (Swift-based)

**Pros:**
- Swift-first design
- Callback-based (can wrap with async/await)
- Active development

**Installation:**

```ruby
pod 'SwiftSH', '~> 2.3.0'
```

**Implementation:**

```swift
import SwiftSH

class SSHClient {
    // Implementation similar to NMSSH
    // Wrap callbacks with continuations for async/await
}
```

---

## 🚀 Quick Integration Steps

### 1. Choose Your Library

I recommend **Citadel** for:
- New projects
- Pure Swift codebases
- Modern async/await usage

I recommend **NMSSH** for:
- Stability and reliability
- Proven production use
- Simple integration

### 2. Install via SPM or CocoaPods

**Swift Package Manager (Citadel):**
```
Xcode → File → Add Package Dependencies
URL: https://github.com/Bouke/Citadel.git
```

**CocoaPods (NMSSH):**
```bash
pod init  # if no Podfile yet
# Add pod to Podfile
pod install
```

### 3. Replace Mock Client

Find this in `SSHTerminalView.swift`:
```swift
// MARK: - SSH Client (Mock - Replace with actual implementation)
class SSHClient {
    // ... replace this entire class
}
```

### 4. Update Connection Code

The `SSHSession` class is already set up to use the `SSHClient`. Just ensure your implementation matches the interface:

```swift
class SSHClient {
    func connect() async throws
    func execute(_ command: String) async throws -> String
    func disconnect()
}
```

### 5. Test!

```swift
// Test connection
let client = SSHClient(
    host: "raspberrypi.local",
    username: "pi",
    password: "your_password"
)

try await client.connect()
let output = try await client.execute("ls -la")
print(output)
```

---

## 🔒 Security Considerations

### 1. **SSH Key Authentication**

Instead of passwords, use SSH keys:

```swift
// In SSHClient
func connectWithKey(privateKey: String) async throws {
    // Implementation depends on library
    // Citadel example:
    let privateKey = try SSHPrivateKey(pemString: privateKey)
    client = try await Citadel.SSHClient.connect(
        host: host,
        authenticationMethod: .privateKey(
            username: username,
            privateKey: privateKey
        )
    )
}
```

### 2. **Store Credentials Securely**

Use Keychain:

```swift
import Security

class KeychainHelper {
    static func save(password: String, for account: String) {
        let data = password.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecValueData as String: data
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    static func retrieve(for account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        
        guard let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

// Usage
KeychainHelper.save(password: "secret", for: "pi@raspberrypi.local")
let password = KeychainHelper.retrieve(for: "pi@raspberrypi.local")
```

### 3. **Validate Host Keys**

```swift
// Don't use .acceptAnything() in production!
// Instead, validate the host key:

let knownHostKey = "ssh-rsa AAAAB3NzaC1yc2EAAAA..." // Store this securely

client = try await Citadel.SSHClient.connect(
    host: host,
    authenticationMethod: auth,
    hostKeyValidator: .trustedKeys([knownHostKey])
)
```

---

## 📊 Feature Comparison

| Feature | NMSSH | Citadel | SwiftSH |
|---------|-------|---------|---------|
| **Language** | Obj-C | Swift | Swift |
| **Async/Await** | ❌ (wrap) | ✅ Native | ❌ (wrap) |
| **Maturity** | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ | ⭐⭐⭐ |
| **Performance** | Good | Excellent | Good |
| **Documentation** | ⭐⭐⭐⭐ | ⭐⭐⭐ | ⭐⭐⭐ |
| **Installation** | CocoaPods | SPM | CocoaPods |
| **Swift 6** | ⚠️ | ✅ | ⚠️ |

**Recommendation**: Use **Citadel** for new projects, **NMSSH** for stability.

---

## 🎨 UI Customization

### Change Terminal Colors

In `SSHTerminalView.swift`:

```swift
// Change background
.background(Color.black)  // → Change to your color

// Change text color
.foregroundColor(.white)  // → Change for output text
.foregroundColor(.green)  // → Change for commands

// Change prompt color
Image(systemName: "chevron.right")
    .foregroundStyle(.green)  // → Change prompt color
```

### Add More Quick Commands

In `commandInputArea`:

```swift
QuickCommandButton(title: "restart", icon: "arrow.clockwise") {
    sendQuickCommand("sudo systemctl restart quickconnect")
}

QuickCommandButton(title: "wifi", icon: "wifi") {
    sendQuickCommand("iwconfig")
}

QuickCommandButton(title: "temp", icon: "thermometer") {
    sendQuickCommand("vcgencmd measure_temp")
}
```

### Customize Connection Flow

In `credentialsSheet`, add:

```swift
// Add connection profiles
Section {
    Picker("Profile", selection: $selectedProfile) {
        Text("Default (pi)").tag("default")
        Text("Root").tag("root")
        Text("Custom").tag("custom")
    }
}

// Remember credentials
Section {
    Toggle("Remember Credentials", isOn: $rememberCredentials)
}
```

---

## 🐛 Troubleshooting

### "Module not found"

**Solution**: 
- For SPM: Make sure package is added to target
- For CocoaPods: Run `pod install`, open `.xcworkspace`

### "Connection timeout"

**Solution**:
```swift
// Add timeout handling
func connect() async throws {
    try await withTimeout(30) {  // 30 second timeout
        // connection code
    }
}
```

### "Permission denied"

**Solution**:
- Verify SSH is enabled on Pi: `sudo systemctl status ssh`
- Check firewall: `sudo ufw status`
- Try from another SSH client first

### "Host key verification failed"

**Solution**:
- Clear known hosts on iOS app
- Manually add host key
- Use `.acceptAnything()` for testing only

---

## 📚 Additional Resources

- **NMSSH**: https://github.com/NMSSH/NMSSH
- **Citadel**: https://github.com/Bouke/Citadel
- **SwiftSH**: https://github.com/Frugghi/SwiftSH
- **SSH Protocol**: https://datatracker.ietf.org/doc/html/rfc4253

---

## 🎯 Next Steps

1. **Choose your SSH library** (I recommend Citadel)
2. **Install via SPM or CocoaPods**
3. **Replace the mock SSHClient** with real implementation
4. **Test with your Raspberry Pi**
5. **Add SSH key support** for better security
6. **Store credentials in Keychain**
7. **Add host key validation**

---

## 💡 Pro Tips

1. **Cache connections**: Keep SSH session alive between commands
2. **Add command history**: Let users scroll through previous commands
3. **Auto-complete**: Suggest commands based on history
4. **Split view**: Show terminal alongside device info
5. **Multiple sessions**: Support multiple SSH connections
6. **File transfer**: Add SFTP support for file uploads/downloads
7. **Port forwarding**: Add tunneling support

---

**Your SSH terminal is ready to go!** Just integrate a real SSH library and you'll have a fully functional, native iOS SSH client built right into your QuickConnect app. 🚀

Let me know which library you'd like to use and I can provide more detailed integration code!
