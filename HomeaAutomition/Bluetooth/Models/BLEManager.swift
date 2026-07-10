// BLEManager.swift

import Foundation
import CoreBluetooth
import Combine
import os.log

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
    // MARK: - Singleton
    static let shared = BLEManager()

    // MARK: - Published State
    @Published var discoveredDevices: [BLEDevice] = []
    @Published var bondedDevices: [BLEDevice] = []
    @Published var isScanning: Bool = false
    @Published var bluetoothState: CBManagerState = .unknown
    @Published var connectedDevice: BLEDevice? = nil
    @Published var connectionStatus: ConnectionStatus = .disconnected
    @Published var errorMessage: String? = nil

    // MARK: - Private Properties
    private var centralManager: CBCentralManager!
    private var scanTimer: Timer?
    private var peripheralMap: [UUID: CBPeripheral] = [:]
    private let logger = Logger(subsystem: "com.homeconnect.ble", category: "BLEManager")
    private let scanTimeout: TimeInterval = 30.0
    private let bondStorageKey = "bondedDevices"

    // MARK: - Initialization
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: .main)
        loadBondedDevices()
    }

    // MARK: - Scanning
    func startScan() {
        guard bluetoothState == .poweredOn else {
            errorMessage = "Bluetooth is not available. Please enable it in Settings."
            return
        }

        // Clear previous results
        discoveredDevices.removeAll()
        isScanning = true

        // Start scanning with service UUIDs if we have any (nil means all)
        centralManager.scanForPeripherals(withServices: nil, options: [
            CBCentralManagerScanOptionAllowDuplicatesKey: true
        ])

        logger.info("Scanning started")

        // Auto-stop after timeout
        scanTimer?.invalidate()
        scanTimer = Timer.scheduledTimer(withTimeInterval: scanTimeout, repeats: false) { [weak self] _ in
            self?.stopScan()
            self?.logger.info("Scanning stopped automatically after timeout")
        }
    }

    func stopScan() {
        guard isScanning else { return }
        centralManager.stopScan()
        isScanning = false
        scanTimer?.invalidate()
        scanTimer = nil
        logger.info("Scanning stopped")
    }

    // MARK: - Connection Management
    func connect(to device: BLEDevice) {
        guard let peripheral = peripheralMap[device.id] else {
            errorMessage = "Device not found"
            return
        }
        connectionStatus = .connecting
        centralManager.connect(peripheral, options: nil)
        logger.info("Connecting to device: \(device.name)")
    }

    func disconnect(from device: BLEDevice) {
        guard let peripheral = peripheralMap[device.id] else { return }
        centralManager.cancelPeripheralConnection(peripheral)
        logger.info("Disconnected from device: \(device.name)")
    }

    // MARK: - Bonding
    func bondDevice(_ device: BLEDevice) {
        var updated = device
        updated.isBonded = true
        if !bondedDevices.contains(where: { $0.id == device.id }) {
            bondedDevices.append(updated)
            saveBondedDevices()
            logger.info("Device bonded: \(device.name)")
        }
    }

    func removeBond(_ device: BLEDevice) {
        bondedDevices.removeAll { $0.id == device.id }
        saveBondedDevices()
        logger.info("Device unbonded: \(device.name)")
    }

    // MARK: - Persistence
    private func saveBondedDevices() {
        let data = bondedDevices.map { device -> [String: Any] in
            return [
                "id": device.id.uuidString,
                "name": device.name,
                "deviceType": device.deviceType.rawValue
            ]
        }
        UserDefaults.standard.set(data, forKey: bondStorageKey)
    }

    private func loadBondedDevices() {
        guard let data = UserDefaults.standard.array(forKey: bondStorageKey) as? [[String: Any]] else { return }
        // In a real app, we would restore from CoreBluetooth cache and re-establish bonding
        // For now, we just store the list; devices will be re-detected on scan
    }

    // MARK: - Device Type Detection (Enhanced)
    private func detectDeviceType(from advertisementData: [String: Any], name: String) -> BLEDevice.DeviceType {
        // Check service UUIDs for more accurate detection
        if let serviceUUIDs = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] {
            let uuidStrings = serviceUUIDs.map { $0.uuidString }
            // Common HomeKit service UUID
            if uuidStrings.contains(where: { $0.hasPrefix("0000") }) {
                // Further classification could be done but we keep it simple
            }
        }

        let lowerName = name.lowercased()
        if lowerName.contains("light") || lowerName.contains("bulb") || lowerName.contains("led") { return .light }
        if lowerName.contains("thermo") || lowerName.contains("temp") || lowerName.contains("climate") { return .thermostat }
        if lowerName.contains("lock") || lowerName.contains("door") || lowerName.contains("deadbolt") { return .lock }
        if lowerName.contains("sensor") || lowerName.contains("motion") || lowerName.contains("contact") { return .sensor }
        if lowerName.contains("switch") || lowerName.contains("plug") || lowerName.contains("outlet") { return .switch_ }
        return .unknown
    }

    // MARK: - Error Handling
    func clearError() {
        errorMessage = nil
    }
}

// MARK: - CBCentralManagerDelegate
extension BLEManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let oldState = bluetoothState
        bluetoothState = central.state
        logger.info("Bluetooth state changed from \(oldState.rawValue) to \(central.state.rawValue)")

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
            // Update existing device
            discoveredDevices[index].rssi = rssi
            discoveredDevices[index].lastSeen = Date()
            // Update advertisement data (may change over time)
            discoveredDevices[index].advertisementData = advertisementData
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
            // Sort by signal strength (strongest first)
            discoveredDevices.sort { $0.rssi > $1.rssi }
            logger.debug("Discovered device: \(name) (RSSI: \(rssi))")
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].isConnected = true
            connectedDevice = discoveredDevices[index]
        }
        connectionStatus = .connected
        peripheral.delegate = self
        peripheral.discoverServices(nil)
        logger.info("Connected to device: \(peripheral.name ?? "Unknown")")
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        let errorDescription = error?.localizedDescription ?? "Unknown error"
        connectionStatus = .failed(errorDescription)
        errorMessage = "Connection failed: \(errorDescription)"
        logger.error("Failed to connect: \(errorDescription)")
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        if let index = discoveredDevices.firstIndex(where: { $0.id == peripheral.identifier }) {
            discoveredDevices[index].isConnected = false
        }
        if connectedDevice?.id == peripheral.identifier {
            connectedDevice = nil
        }
        connectionStatus = .disconnected
        if let error = error {
            logger.warning("Disconnected with error: \(error.localizedDescription)")
        } else {
            logger.info("Disconnected from device: \(peripheral.name ?? "Unknown")")
        }
    }
}

// MARK: - CBPeripheralDelegate
extension BLEManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let error = error {
            logger.error("Service discovery error: \(error.localizedDescription)")
            return
        }
        guard let services = peripheral.services else { return }
        logger.debug("Discovered \(services.count) services for \(peripheral.name ?? "Unknown")")
        // You can add further handling here (discover characteristics, etc.)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        // Placeholder for characteristic discovery
    }
}

// MARK: - Connection Status Enum
extension BLEManager {
    enum ConnectionStatus: Equatable {
        case disconnected
        case connecting
        case connected
        case failed(String)

        static func == (lhs: ConnectionStatus, rhs: ConnectionStatus) -> Bool {
            switch (lhs, rhs) {
            case (.disconnected, .disconnected): return true
            case (.connecting, .connecting): return true
            case (.connected, .connected): return true
            case (.failed(let a), .failed(let b)): return a == b
            default: return false
            }
        }
    }
}
