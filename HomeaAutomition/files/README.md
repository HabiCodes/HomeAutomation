# HomeConnect – BLE Home Automation App
### Inspired by nRF Connect · Built with SwiftUI + CoreBluetooth

---

## 📁 Project Structure

```
HomeAutoApp/
├── HomeAutoApp.swift              # App entry + TabView navigation
├── Info.plist                     # Bluetooth permissions (required)
├── Models/
│   └── BLEManager.swift           # CoreBluetooth engine + BLEDevice model
└── Views/
    ├── ScannerView.swift           # BLE scanner (nRF-style)
    ├── DeviceViews.swift           # DeviceRow, DeviceDetail, SignalBars
    ├── BondedDevicesView.swift     # Bonded/paired devices management
    └── DashboardAndSettings.swift  # Home dashboard + app settings
```

---

## 🚀 Setup in Xcode

### 1. Create a new SwiftUI project
- Xcode → File → New → Project → iOS App
- Set **Interface: SwiftUI**, **Language: Swift**
- Name it `HomeConnect`

### 2. Add the source files
Copy all `.swift` files into your project, replacing the default `ContentView.swift`.

### 3. Replace Info.plist
Replace your project's `Info.plist` with the provided one (or merge the keys manually).

### 4. Required Xcode Capabilities
- Go to your **Target → Signing & Capabilities**
- Add **Background Modes** → check **Uses Bluetooth LE accessories**

### 5. Build & Run
- Run on a **real iPhone** (Bluetooth does NOT work in Simulator)
- Accept the Bluetooth permission prompt

---

## 📱 Features

### 🔍 Scanner Tab (nRF-style)
- Radar-animated scan button with pulse effects
- Detects ALL nearby BLE devices
- Auto-detects device type (light, lock, thermostat, sensor, switch)
- Live RSSI signal strength bars + dBm value
- Filter bar to search discovered devices
- Bluetooth OFF banner with direct "Enable" → Settings shortcut
- Auto-stops scan after configurable timeout (default 30s)

### 🔗 Bonded Devices Tab
- Lists all bonded/saved devices
- Connect/Disconnect with one tap
- Online/Offline status indicator
- Long-press context menu to remove bond
- Summary chips (total / connected / offline)

### 🏠 Dashboard Tab
- Light controls with brightness sliders per room
- Thermostat temperature control with slider
- Smart lock toggle with status
- Time-aware greeting (Good Morning/Afternoon/Evening)
- Quick stats row at top

### ⚙️ Settings Tab
- Bluetooth status indicator
- Auto-connect toggle
- Scan timeout slider (10–60 seconds)
- Device alert notifications toggle
- Clear all bonds button
- App version info

---

## 🔵 Bluetooth Logic

### Device Type Detection
Automatically classifies devices based on their advertised name:
| Keyword | Type |
|---------|------|
| light, bulb, led | 💡 Light |
| thermo, temp | 🌡 Thermostat |
| lock, door | 🔒 Smart Lock |
| sensor, motion | 📡 Sensor |
| switch, plug | 🔌 Switch |
| *(anything else)* | 📶 Unknown |

### RSSI Signal Strength
| dBm Range | Strength |
|-----------|----------|
| 0 to -50 | Excellent (3 bars) |
| -50 to -70 | Good (2 bars) |
| -70 to -85 | Fair (1 bar) |
| < -85 | Poor (0 bars) |

### Connection Flow
```
User taps Connect
    → BLEManager.connect(peripheral)
    → centralManager.connect()
    → didConnect callback
    → peripheral.discoverServices()
    → UI updates (green badge, CONNECTED label)
```

### Bonding Flow
```
User taps "Bond Device" in detail sheet
    → BLEManager.bondDevice()
    → Saved to bondedDevices array
    → Persisted via UserDefaults (UUIDs)
    → Appears in Bonded tab
```

---

## 🎨 Design System

- **Background**: `#0A0E1A` (deep navy)  
- **Card Background**: `#141C2E`  
- **Accent**: Cyan (`Color.cyan`)  
- **Connected**: Green  
- **Disconnected**: Gray  
- **Warning**: Orange  
- **Theme**: Dark mode enforced

---

## ⚠️ Important Notes

1. **Real device required** – CoreBluetooth does not work in Simulator
2. **iOS 17+ recommended** for all SwiftUI features
3. The Dashboard controls are **local demo state** — wire them to real BLE characteristics for production
4. Background scanning requires the `bluetooth-central` background mode in Info.plist
5. For production, implement **CBPeripheralDelegate** service/characteristic discovery to send commands to devices

---

## 🔧 Extending for Real Devices

To actually control devices over BLE, implement in `BLEManager`:

```swift
func writeValue(_ data: Data, to characteristic: CBCharacteristic, peripheral: CBPeripheral) {
    peripheral.writeValue(data, for: characteristic, type: .withResponse)
}

func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
    // Find the right characteristic UUID for your device
    // e.g., a smart light might use 0x2A57 for on/off control
}
```

Each smart home device brand has its own BLE service/characteristic UUIDs. Check their SDK docs or sniff with nRF Connect app.
