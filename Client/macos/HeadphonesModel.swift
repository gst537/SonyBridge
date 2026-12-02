//
//  HeadphonesModel.swift
//  Observable view model wrapping the Obj-C++ HeadphonesBridge for SwiftUI.
//

import Foundation
import Combine
import AppKit

private let keepSpeakToChatOffKey = "XM6Hub_KeepSpeakToChatOffOnConnect"

enum ListeningMode: String, CaseIterable, Identifiable {
    case standard = "Standard"
    case bgm = "Background Music"
    case cinema = "Cinema"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .standard: return "Natural stereo playback"
        case .bgm: return "Ambient room acoustics for focus"
        case .cinema: return "360 spatial surround for video"
        }
    }

    var icon: String {
        switch self {
        case .standard: return "waveform"
        case .bgm: return "cup.and.saucer.fill"
        case .cinema: return "film"
        }
    }
}

enum BGMRoomSize: Int, CaseIterable, Identifiable {
    case myRoom = 0
    case livingRoom = 1
    case cafe = 2

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .myRoom: return "My Room"
        case .livingRoom: return "Living Room"
        case .cafe: return "Cafe"
        }
    }
}

struct PairedDeviceInfo: Identifiable, Equatable {
    let name: String
    let address: String
    let slot: Int              // 0 = paired only, 1/2 = connected
    let classOfDevice: Int     // -1 if not reported
    let playback: Bool
    let isThisMac: Bool

    var id: String { address }
    var connected: Bool { slot != 0 }
}

final class HeadphonesModel: ObservableObject {
    // One connection per app: the window and the menu-bar item drive the same model.
    static let shared = HeadphonesModel()

    private let bridge = HeadphonesBridge()

    @Published var connected = false
    @Published var connecting = false
    @Published var deviceName = ""
    @Published var supportsVpt = false
    @Published var vptPreset = 0
    @Published var supportsListeningMode = false
    @Published var hasBgm = false
    @Published var hasCinema = false
    @Published var listeningMode: ListeningMode = .standard
    @Published var bgmRoomSize: BGMRoomSize = .livingRoom
    @Published var maxAmbientLevel = 20

    @Published var mode: SHCAmbientMode = .off
    @Published var ambientLevel = 10
    @Published var focusOnVoice = false
    @Published var focusOnVoiceAvailable = false

    @Published var batteryLevel = -1
    @Published var batteryCharging = false
    @Published var hasDualBattery = false
    @Published var batteryLeft = -1
    @Published var batteryRight = -1
    @Published var batteryCase = -1
    @Published var batteryLeftCharging = false
    @Published var batteryRightCharging = false
    @Published var batteryCaseCharging = false
    @Published var eqPreset = 0
    @Published var supportsEqualizer = false
    @Published var eqBands = [0, 0, 0, 0, 0]
    @Published var tenBandEqualizer = false
    @Published var clearBass = 0
    @Published var supportsDsee = false
    @Published var dsee = false

    @Published var hasAutoPowerOff = false
    @Published var autoPowerOff = 0
    @Published var firmware = ""
    @Published var codec = ""
    @Published var hasSpeakToChat = false
    @Published var speakToChat = false
    // Force Speak-to-Chat off each time we connect (it pauses audio whenever it hears
    // speech, which is hostile to dictation). Flipping this takes effect next connect.
    @Published var keepSpeakToChatOff = UserDefaults.standard.object(forKey: keepSpeakToChatOffKey) as? Bool ?? true {
        didSet { UserDefaults.standard.set(keepSpeakToChatOff, forKey: keepSpeakToChatOffKey) }
    }
    @Published var hasAdaptiveVolume = false
    @Published var adaptiveVolume = false
    @Published var deviceMac = ""
    @Published var protocolVersion = ""

    @Published var hasPairedDevices = false
    @Published var pairedDevices: [PairedDeviceInfo] = []
    @Published var hasPlaybackPinState = false
    @Published var playbackPinned = false
    // Multipoint ("Connect to 2 devices"). Device-persistent - no app-enforced default; the
    // toggle just mirrors the on-device state.
    @Published var hasMultipointSetting = false
    @Published var multipointEnabled = false
    @Published var multipointDiagnostics = ""
    @Published var refreshingMultipoint = false
    @Published var multipointBusy = false

    // True from connect until the first multipoint read has finished. Those reads run after the
    // capability probes, so on a v2 headset this can take several seconds.
    var multipointLoading: Bool {
        connected && protocolVersion == "v2" && multipointDiagnostics.isEmpty
    }

    @Published var errorMessage: String?

    private var pollTimer: Timer?
    private var dynamicTimer: Timer?

    // Slider-drag coalescing (mirrors the ImGui in-flight gate in CrossPlatformGUI).
    // While an exchange is in flight, only the latest value is remembered; when the
    // exchange completes, at most one more send fires with that latest value. All
    // state is main-thread-confined (bridge completions arrive on the main queue).
    private var pushInFlight = false
    private var pendingPush: (mode: SHCAmbientMode, level: Int, focusVoice: Bool)?
    private var eqInFlight = false
    private var pendingEq: (bass: Int, bands: [Int])?
    private var listeningModeInFlight = false
    private var pendingListeningMode: (mode: ListeningMode, room: BGMRoomSize)?

    // Armed on each successful connect; consumed once Speak-to-Chat capability is
    // confirmed, so the off-on-connect enforcement fires at most once per connection.
    private var s2cAutoDisablePending = false

    // Window visibility tracking to conserve energy/battery and keep CPU wakeups at ~0%
    var isWindowVisible: Bool = true {
        didSet {
            guard isWindowVisible != oldValue else { return }
            if isWindowVisible {
                if connected {
                    refreshStatus()
                    startDynamicPolling()
                }
            } else {
                stopDynamicPolling()
            }
        }
    }

    private init() {
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("XM6HubAutoConnectTriggered"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self = self, !self.connected, !self.connecting else { return }
            self.connectSilently(fallbackToPicker: false)
        }

        // Window life-cycle observers for ultra-lightweight App Nap operation
        NotificationCenter.default.addObserver(
            forName: NSWindow.didMiniaturizeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isWindowVisible = false
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.didDeminiaturizeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isWindowVisible = true
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isWindowVisible = true
        }
        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isWindowVisible = false
        }
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("XM6HubAppWillTerminate"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.disconnect()
        }

        // Auto-connect quietly on launch without popping up modal picker
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, !self.connected, !self.connecting else { return }
            self.connectSilently(fallbackToPicker: false)
        }
    }

    private func formatErrorMessage(_ error: String) -> String {
        if error.contains("RFCOMM") {
            return "Control channel busy. Sony headphones only allow one companion app at a time. If your iPhone/phone is connected with the Sony app, please close the app on your phone (or turn off phone Bluetooth) and try again."
        }
        return error
    }

    func connectSilently(fallbackToPicker: Bool = false) {
        connecting = true
        errorMessage = nil
        bridge.connectSilently { ok, error in
            self.connecting = false
            if ok {
                self.s2cAutoDisablePending = true
                self.syncFromBridge()
                self.startWatchingConnection()
                self.refreshStatus()
                self.startDynamicPolling()
            } else if fallbackToPicker {
                self.connect()
            } else if let error = error {
                self.errorMessage = self.formatErrorMessage(error)
            }
        }
    }

    func connect() {
        connecting = true
        errorMessage = nil
        // Defer so SwiftUI can render the "Connecting…" state before the modal picker blocks the main thread.
        DispatchQueue.main.async {
            self.bridge.scanAndConnect { ok, error in
                self.connecting = false
                if ok {
                    self.s2cAutoDisablePending = true
                    self.syncFromBridge()
                    self.startWatchingConnection()
                    self.refreshStatus()
                    self.startDynamicPolling()
                } else if let error = error {
                    self.errorMessage = self.formatErrorMessage(error)
                }
            }
        }
    }

    func refreshStatus() {
        bridge.refreshStatus {
            self.syncBatteryFromBridge()
            self.eqPreset = self.bridge.eqPreset
            self.vptPreset = self.bridge.vptPreset
            self.supportsEqualizer = self.bridge.supportsEqualizer
            self.clearBass = self.bridge.clearBass
            self.supportsDsee = self.bridge.supportsDsee
            self.dsee = self.bridge.dsee
            self.tenBandEqualizer = self.bridge.tenBandEqualizer
            self.eqBands = self.readEqBands()
            self.hasAutoPowerOff = self.bridge.hasAutoPowerOff
            self.autoPowerOff = self.bridge.autoPowerOff
            self.firmware = self.bridge.firmware ?? ""
            self.codec = self.bridge.codec ?? ""
            self.hasSpeakToChat = self.bridge.hasSpeakToChat
            self.speakToChat = self.bridge.speakToChat
            self.hasAdaptiveVolume = self.bridge.hasAdaptiveVolume
            self.adaptiveVolume = self.bridge.adaptiveVolume
            self.syncListeningModeFromBridge()
            self.syncMultipointFromBridge()
            // Speak-to-Chat capability is only confirmed by the probeCapabilities pass
            // (the second completion), so this stays armed until then and fires at most
            // once per connect. The device stays untouched unless it reports S2C on.
            if self.s2cAutoDisablePending && self.hasSpeakToChat {
                self.s2cAutoDisablePending = false
                if self.keepSpeakToChatOff && self.speakToChat {
                    self.setSpeakToChat(false)
                }
            }
        }
    }

    func refreshMultipoint() {
        refreshingMultipoint = true
        bridge.refreshMultipoint {
            self.refreshingMultipoint = false
            self.syncMultipointFromBridge()
        }
    }

    func switchPlayback(to device: PairedDeviceInfo, fix: Bool) {
        multipointBusy = true
        errorMessage = nil
        bridge.switchPlayback(toAddress: device.address, fix: fix) { ok, error in
            self.multipointBusy = false
            if !ok, let error = error { self.errorMessage = error }
            self.syncMultipointFromBridge()
        }
    }

    func setPlaybackPinned(_ pinned: Bool) {
        multipointBusy = true
        errorMessage = nil
        bridge.setPlaybackPinned(pinned) { ok, error in
            self.multipointBusy = false
            if !ok, let error = error { self.errorMessage = error }
            self.syncMultipointFromBridge()
        }
    }

    private func syncMultipointFromBridge() {
        hasPairedDevices = bridge.hasPairedDevices
        pairedDevices = bridge.pairedDevices.map {
            PairedDeviceInfo(name: $0.name, address: $0.address, slot: $0.slot,
                             classOfDevice: $0.classOfDevice, playback: $0.playback, isThisMac: $0.isThisMac)
        }
        hasPlaybackPinState = bridge.hasPlaybackPinState
        playbackPinned = bridge.playbackPinned
        hasMultipointSetting = bridge.hasMultipointSetting
        multipointEnabled = bridge.multipointEnabled
        multipointDiagnostics = bridge.multipointDiagnostics
    }

    private func readEqBands() -> [Int] {
        (0..<bridge.equalizerBandCount).map { bridge.equalizerBand(at: $0) }
    }

    private func syncBatteryFromBridge() {
        assignIfChanged(\.batteryLevel, bridge.batteryLevel)
        assignIfChanged(\.batteryCharging, bridge.batteryCharging)
        assignIfChanged(\.hasDualBattery, bridge.hasDualBattery)
        assignIfChanged(\.batteryLeft, bridge.batteryLeft)
        assignIfChanged(\.batteryRight, bridge.batteryRight)
        assignIfChanged(\.batteryCase, bridge.batteryCase)
        assignIfChanged(\.batteryLeftCharging, bridge.batteryLeftCharging)
        assignIfChanged(\.batteryRightCharging, bridge.batteryRightCharging)
        assignIfChanged(\.batteryCaseCharging, bridge.batteryCaseCharging)
    }

    func setAutoPowerOff(_ index: Int) {
        autoPowerOff = index
        errorMessage = nil
        bridge.setAutoPowerOff(index) { ok, error in if !ok, let e = error { self.errorMessage = e } }
    }

    func setSpeakToChat(_ on: Bool) {
        speakToChat = on
        errorMessage = nil
        bridge.setSpeakToChat(on) { ok, error in if !ok, let e = error { self.errorMessage = e } }
    }

    func setAdaptiveVolume(_ on: Bool) {
        adaptiveVolume = on
        errorMessage = nil
        bridge.setAdaptiveVolume(on) { ok, error in if !ok, let e = error { self.errorMessage = e } }
    }

    func setMultipoint(_ on: Bool) {
        multipointEnabled = on
        errorMessage = nil
        bridge.setMultipoint(on) { ok, error in if !ok, let e = error { self.errorMessage = e } }
    }

    // Every @Published setter fires objectWillChange — and a full ContentView body
    // re-evaluation — even when the value is unchanged. The 2s poll mostly re-reads
    // cached bridge values, so gate writes to real changes.
    private func assignIfChanged<T: Equatable>(_ keyPath: ReferenceWritableKeyPath<HeadphonesModel, T>, _ newValue: T) {
        if self[keyPath: keyPath] != newValue {
            self[keyPath: keyPath] = newValue
        }
    }

    // Poll the button-changeable state so the app stays in sync when you use the headphone's own controls.
    private func startDynamicPolling() {
        stopDynamicPolling()
        guard isWindowVisible else { return }
        var tick = 0
        dynamicTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self = self, self.connected, self.isWindowVisible else { return }
            // Every 5th tick (10 s), also re-read which device has playback, so the menu-bar icon follows
            // changes made from the phone. Skipped while a multipoint write or refresh is in flight.
            tick += 1
            if tick % 5 == 0 {
                if self.hasPairedDevices && !self.multipointBusy && !self.refreshingMultipoint {
                    self.bridge.refreshMultipoint { self.syncMultipointFromBridge() }
                }
                if self.supportsListeningMode && !self.listeningModeInFlight {
                    self.bridge.refreshListeningMode { self.syncListeningModeFromBridge() }
                }
            }
            self.bridge.refreshDynamic {
                // Only publish what refreshDynamic actually re-read: ambient/NC state and the battery.
                // EQ and DSEE aren't re-read on this path - they'd come straight back from the C++ cache,
                // so a failed write would snap back two seconds later and an EQ drag would fight the timer.
                self.assignIfChanged(\.mode, self.bridge.mode)
                let level = self.bridge.ambientLevel
                if level > 0 { self.assignIfChanged(\.ambientLevel, level) }
                self.syncBatteryFromBridge()
            }
        }
    }

    private func stopDynamicPolling() {
        dynamicTimer?.invalidate()
        dynamicTimer = nil
    }

    // The controls below update optimistically and are corrected here if the write failed, rather than
    // being silently overwritten by the next poll tick.
    func setEqualizer(_ preset: Int) {
        if preset == 0xA0 {
            applyCustomEq()
            return
        }
        eqPreset = preset
        errorMessage = nil
        bridge.setEqualizerPreset(preset) { ok, error in
            if !ok {
                self.eqPreset = self.bridge.eqPreset
                if let error = error { self.errorMessage = error }
                return
            }
            // The bridge re-reads the EQ after the write, so this picks up the band values that belong to
            // the preset just selected - in particular the custom curve the device restores for Manual,
            // which is what the sliders below the chips show.
            self.eqPreset = self.bridge.eqPreset
            self.clearBass = self.bridge.clearBass
            self.eqBands = self.readEqBands()
        }
    }

    // For 10-band XM6, effective hardware bands sent to the DSP incorporate the Clear Bass sub-bass layer:
    // 31Hz: offset = round(clearBass * 0.6)
    // 63Hz: offset = round(clearBass * 0.4)
    var effectiveEqBands: [Int] {
        guard tenBandEqualizer && eqBands.count == 10 else { return eqBands }
        var result = eqBands
        let subBassOffset = Int((Double(clearBass) * 0.6).rounded())
        let midBassOffset = Int((Double(clearBass) * 0.4).rounded())
        result[0] = min(max(result[0] + subBassOffset, 0), 12)
        result[1] = min(max(result[1] + midBassOffset, 0), 12)
        return result
    }

    private var eqDebounceTimer: Timer?

    // Manual EQ (preset byte 0xA0 = 160). Called as the user drags a band or clear-bass slider.
    func applyCustomEq(debounce: Bool = false) {
        eqPreset = 0xA0
        errorMessage = nil
        if tenBandEqualizer && eqBands.count != 10 {
            let read = readEqBands()
            eqBands = read.count == 10 ? read : Array(repeating: 6, count: 10)
        } else if !tenBandEqualizer && eqBands.count != 5 {
            let read = readEqBands()
            eqBands = read.count == 5 ? read : Array(repeating: 0, count: 5)
        }
        let bandsToSend = tenBandEqualizer ? effectiveEqBands : eqBands
        if debounce {
            eqDebounceTimer?.invalidate()
            eqDebounceTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                let currentBandsToSend = self.tenBandEqualizer ? self.effectiveEqBands : self.eqBands
                if self.eqInFlight {
                    self.pendingEq = (self.clearBass, currentBandsToSend)
                    return
                }
                self.sendCustomEq((self.clearBass, currentBandsToSend))
            }
            return
        }
        eqDebounceTimer?.invalidate()
        if eqInFlight {
            pendingEq = (clearBass, bandsToSend)
            return
        }
        sendCustomEq((clearBass, bandsToSend))
    }

    private func sendCustomEq(_ sent: (bass: Int, bands: [Int])) {
        eqInFlight = true
        bridge.setCustomEqualizerBass(sent.bass, bands: sent.bands.map { NSNumber(value: $0) }) { ok, error in
            self.eqInFlight = false
            if let pending = self.pendingEq {
                self.pendingEq = nil
                if pending != sent {
                    self.sendCustomEq(pending)
                    return
                }
            }
            if !ok, let error = error { self.errorMessage = error }
        }
    }

    func setDsee(_ on: Bool) {
        dsee = on
        errorMessage = nil
        bridge.setDsee(on) { ok, error in
            if !ok {
                self.dsee = self.bridge.dsee
                if let error = error { self.errorMessage = error }
            }
        }
    }

    @objc func disconnect() {
        stopWatchingConnection()
        stopDynamicPolling()
        eqDebounceTimer?.invalidate()
        eqDebounceTimer = nil
        pendingPush = nil
        pendingEq = nil
        pendingListeningMode = nil
        s2cAutoDisablePending = false
        bridge.disconnect()
        connected = false
        deviceName = ""
        errorMessage = nil
        syncListeningModeFromBridge()
        syncMultipointFromBridge()
    }

    // The headset can drop the RFCOMM link on its own (idle power-save or iPhone Sound Connect preemption).
    // Poll so the UI reflects reality without fighting the mobile app for the exclusive channel.
    private func startWatchingConnection() {
        stopWatchingConnection()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.connected && !self.bridge.connected {
                self.handleUnexpectedDisconnect()
            }
        }
    }

    private func handleUnexpectedDisconnect() {
        self.connected = false
        self.pendingListeningMode = nil
        self.stopWatchingConnection()
        self.stopDynamicPolling()
        self.bridge.disconnect()
        self.syncListeningModeFromBridge()
        self.syncMultipointFromBridge()

        if self.bridge.isSystemBluetoothConnected {
            // Audio is still connected to macOS, which means the Sony companion channel was pre-empted
            // by the iPhone Sound Connect app. We politely release the channel so the phone can connect smoothly.
            self.errorMessage = "Control active on iPhone (Sony Sound Connect). Sony headphones allow one control app at a time. Click Reconnect when done."
        } else {
            self.deviceName = ""
            self.errorMessage = "Headphones disconnected."
        }
    }

    private func stopWatchingConnection() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    func setMode(_ newMode: SHCAmbientMode) {
        mode = newMode
        pushState()
    }

    func setLevel(_ level: Int) {
        ambientLevel = level
        if mode == .ambientSound { pushState() }
    }

    func setFocusOnVoice(_ on: Bool) {
        focusOnVoice = on
        pushState()
    }

    private func pushState() {
        errorMessage = nil
        if pushInFlight {
            pendingPush = (mode, ambientLevel, focusOnVoice)
            return
        }
        sendPush((mode, ambientLevel, focusOnVoice))
    }

    private func sendPush(_ sent: (mode: SHCAmbientMode, level: Int, focusVoice: Bool)) {
        pushInFlight = true
        bridge.applyMode(sent.mode, level: sent.level, focusVoice: sent.focusVoice) { ok, error in
            self.pushInFlight = false
            if let pending = self.pendingPush {
                self.pendingPush = nil
                if pending != sent {
                    self.sendPush(pending)
                    return
                }
            }
            // Sync either way: on failure the bridge has rolled the pending change back, so this shows
            // what the headphones are actually set to instead of leaving the UI lying.
            self.syncFromBridge()
            if !ok, let error = error { self.errorMessage = error }
        }
    }

    private func syncFromBridge() {
        assignIfChanged(\.connected, bridge.connected)
        assignIfChanged(\.deviceName, bridge.deviceName ?? "")
        assignIfChanged(\.deviceMac, bridge.deviceMac ?? "")
        assignIfChanged(\.protocolVersion, bridge.protocolVersionString ?? "")
        assignIfChanged(\.supportsVpt, bridge.supportsVpt)
        assignIfChanged(\.vptPreset, bridge.vptPreset)
        assignIfChanged(\.supportsEqualizer, bridge.supportsEqualizer)
        assignIfChanged(\.supportsDsee, bridge.supportsDsee)
        assignIfChanged(\.maxAmbientLevel, bridge.maxAmbientLevel)
        assignIfChanged(\.mode, bridge.mode)
        let level = bridge.ambientLevel
        if level > 0 { assignIfChanged(\.ambientLevel, level) }
        assignIfChanged(\.focusOnVoice, bridge.focusOnVoice)
        assignIfChanged(\.focusOnVoiceAvailable, bridge.focusOnVoiceAvailable)
        syncListeningModeFromBridge()
    }

    var availableListeningModes: [ListeningMode] {
        var modes: [ListeningMode] = [.standard]
        if hasBgm { modes.append(.bgm) }
        if hasCinema { modes.append(.cinema) }
        return modes
    }

    private func syncListeningModeFromBridge() {
        assignIfChanged(\.hasBgm, bridge.hasBgm)
        assignIfChanged(\.hasCinema, bridge.hasCinema)
        assignIfChanged(\.supportsListeningMode, bridge.supportsListeningMode)
        guard !listeningModeInFlight else { return }
        if let room = BGMRoomSize(rawValue: bridge.bgmRoomSize) {
            assignIfChanged(\.bgmRoomSize, room)
        }
        let resolved: ListeningMode = bridge.bgmEnabled ? .bgm : (bridge.cinemaEnabled ? .cinema : .standard)
        assignIfChanged(\.listeningMode, resolved)
    }

    func setListeningMode(_ mode: ListeningMode) {
        listeningMode = mode
        pushListeningMode(mode, room: bgmRoomSize)
    }

    func setBgmRoomSize(_ room: BGMRoomSize) {
        bgmRoomSize = room
        listeningMode = .bgm
        pushListeningMode(.bgm, room: room)
    }

    private func pushListeningMode(_ mode: ListeningMode, room: BGMRoomSize) {
        errorMessage = nil
        if listeningModeInFlight {
            pendingListeningMode = (mode, room)
            return
        }
        sendListeningMode((mode, room))
    }

    private func sendListeningMode(_ sent: (mode: ListeningMode, room: BGMRoomSize)) {
        listeningModeInFlight = true
        let bgmOn = sent.mode == .bgm
        let cinemaOn = sent.mode == .cinema
        bridge.setListeningModeBgm(bgmOn, cinema: cinemaOn, roomSize: sent.room.rawValue) { ok, error in
            self.listeningModeInFlight = false
            if let pending = self.pendingListeningMode {
                self.pendingListeningMode = nil
                if pending != sent {
                    self.sendListeningMode(pending)
                    return
                }
            }
            self.syncListeningModeFromBridge()
            if !ok, let error = error { self.errorMessage = error }
        }
    }
}

// Playback-pin shortcuts shared by the menu-bar menu and the quick-controls panel.
extension HeadphonesModel {
    var thisMac: PairedDeviceInfo? {
        pairedDevices.first { $0.isThisMac && $0.connected }
    }

    var playbackPinnedToThisMac: Bool {
        playbackPinned && thisMac?.playback == true
    }

    var playbackDevice: PairedDeviceInfo? {
        connected ? pairedDevices.first { $0.playback } : nil
    }

    func pinPlaybackToThisMac() {
        if let thisMac = thisMac { switchPlayback(to: thisMac, fix: true) }
    }
}
