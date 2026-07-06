//BLEManager.swit


import Foundation
import CoreBluetooth
import Combine

// MARK: - Device Model
struct BLEDevice: Identifiable, Equatable {
    let id: UUID
    let peripheral: CBPeripheral
    var name: String
    var rssi: Int
    var advertisementData: [String: Any]
    var isConnected: Bool = false
    var isBonded: Bool = false
    var deviceType: DeviceType
    var lastSeen: Date = Date()
    
    static func == (lhs: BLEDevice, rhs: BLEDevice) -> Bool {
        lhs.id == rhs.id
    }
    
    enum DeviceType: String, CaseIterable {
        case light = "Light"
        case thermostat = "Thermostat"
        case lock = "Smart Lock"
        case sensor = "Sensor"
        case switch_ = "Switch"
        case unknown = "Unknown"
        
        var icon: String {
            switch self {
            case .light: return "lightbulb.fill"
            case .thermostat: return "thermometer"
            case .lock: return "lock.fill"
            case .sensor: return "sensor.fill"
            case .switch_: return "switch.2"
            case .unknown: return "antenna.radiowaves.left.and.right"
            }
        }
        
        var color: String {
            switch self {
            case .light: return "yellow"
            case .thermostat: return "orange"
            case .lock: return "blue"
            case .sensor: return "green"
            case .switch_: return "purple"
            case .unknown: return "gray"
            }
        }
    }
    
    var signalStrength: SignalStrength {
        switch rssi {
        case -50...0: return .excellent
        case -70 ..< -50: return .good
        case -85 ..< -70: return .fair
        default: return .poor
        }
    }
    
    enum SignalStrength {
        case excellent, good, fair, poor
        
        var icon: String {
            switch self {
            case .excellent: return "wifi"
            case .good: return "wifi"
            case .fair: return "wifi.exclamationmark"
            case .poor: return "wifi.slash"
            }
        }
        
        var bars: Int {
            switch self {
            case .excellent: return 3
            case .good: return 2
            case .fair: return 1
            case .poor: return 0
            }
        }
    }
}

// MARK: - BLE Manager
class BLEManager: NSObject, ObservableObject {
    static let shared = BLEManager()
    
    @Published var discoveredDevices: [BLEDevice] = []
    @Published var bondedDevices: [BLEDevice] = []
    @Published var isScanning: Bool = false
    @Published var bluetoothState: CBManagerState = .unknown
    @Published var connectedDevice: BLEDevice? = nil
    @Published var connectionStatus: ConnectionStatus = .disconnected
    @Published var errorMessage: String? = nil
    
    private var centralManager: CBCentralManager!
    private var scanTimer: Timer?
    private var peripheralMap: [UUID: CBPeripheral] = [:]
    
    enum ConnectionStatus {
        case disconnected
        case connecting
        case connected
        case failed(String)
    }
    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: .main)
        loadBondedDevices()
    }
    
    // MARK: - Scanning
    func startScan() {
        guard bluetoothState == .poweredOn else {
            errorMessage = "Please turn on Bluetooth to scan for devices."
            return
        }
        discoveredDevices.removeAll()
        isScanning = true
        centralManager.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: true
        ])
        
        // Auto-stop after 30 seconds
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: false) { [weak self] _ in
            self?.stopScan()
        }
    }
    
    func stopScan() {
        centralManager.stopScan()
        isScanning = false
        scanTimer?.invalidate()
    }
    
    // MARK: - Connection
    func connect(to device: BLEDevice) {
        guard let peripheral = peripheralMap[device.id] else { return }
        connectionStatus = .connecting
        centralManager.connect(peripheral, options: nil)
    }
    
    func disconnect(from device: BLEDevice) {
        guard let peripheral = peripheralMap[device.id] else { return }
        centralManager.cancelPeripheralConnection(peripheral)
    }
    
    // MARK: - Bonding
    func bondDevice(_ device: BLEDevice) {
        var updated = device
        updated.isBonded = true
        if !bondedDevices.contains(where: { $0.id == device.id }) {
            bondedDevices.append(updated)
            saveBondedDevices()
        }
    }
    
    func removeBond(_ device: BLEDevice) {
        bondedDevices.removeAll { $0.id == device.id }
        saveBondedDevices()
    }
    
    // MARK: - Persistence
    private func saveBondedDevices() {
        let ids = bondedDevices.map { $0.id.uuidString }
        UserDefaults.standard.set(ids, forKey: "bondedDeviceIDs")
    }
    
    private func loadBondedDevices() {
        // In real app, restore bonded devices from CoreBluetooth cache
    }
    
    // MARK: - Helpers
    private func detectDeviceType(from advertisementData: [String: Any], name: String) -> BLEDevice.DeviceType {
        let lowerName = name.lowercased()
        if lowerName.contains("light") || lowerName.contains("bulb") || lowerName.contains("led") { return .light }
        if lowerName.contains("thermo") || lowerName.contains("temp") { return .thermostat }
        if lowerName.contains("lock") || lowerName.contains("door") { return .lock }
        if lowerName.contains("sensor") || lowerName.contains("motion") { return .sensor }
        if lowerName.contains("switch") || lowerName.contains("plug") { return .switch_ }
        return .unknown
    }
}

// MARK: - CBCentralManagerDelegate
extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        bluetoothState = central.state
        if central.state != .poweredOn && isScanning {
            stopScan()
            errorMessage = "Bluetooth was turned off. Scanning stopped."
        }
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let name = peripheral.name ?? advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? "Unknown Device"
        let rssi = RSSI.intValue
        
        peripheralMap[peripheral.identifier] = peripheral
        
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].rssi = rssi
            discoveredDevices[index].lastSeen = Date()
        } else {
            let deviceType = detectDeviceType(from: advertisementData, name: name)
            let device = BLEDevice(
                id: peripheral.identifier,
                peripheral: peripheral,
                name: name,
                rssi: rssi,
                advertisementData: advertisementData,
                deviceType: deviceType
            )
            discoveredDevices.append(device)
            discoveredDevices.sort { $0.rssi > $1.rssi }
        }
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].isConnected = true
            connectedDevice = discoveredDevices[index]
        }
        connectionStatus = .connected
        peripheral.discoverServices(nil)
    }
    
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        connectionStatus = .failed(error?.localizedDescription ?? "Unknown error")
        errorMessage = "Connection failed: \(error?.localizedDescription ?? "Unknown error")"
    }
    
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].isConnected = false
        }
        if connectedDevice?.id == peripheral.identifier {
            connectedDevice = nil
        }
        connectionStatus = .disconnected
    }
}

// MARK: - CBPeripheralDelegate
extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        // Handle service discovery
    }
}



