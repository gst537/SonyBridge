//
//  ConnectionHUDController.swift
//  Manages the floating Dynamic Island Connection HUD on macOS.
//

import AppKit
import SwiftUI
import Combine

final class ConnectionHUDController: NSObject {
    static let shared = ConnectionHUDController()

    private var panel: NSPanel?
    private var dismissTimer: Timer?
    private var isHovered = false
    private var cancellables = Set<AnyCancellable>()
    private var wasConnected = false

    private let userDefaultsKey = "XM6Hub_ShowConnectionBanner"

    var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: userDefaultsKey) == nil {
                return true // default enabled
            }
            return UserDefaults.standard.bool(forKey: userDefaultsKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: userDefaultsKey)
        }
    }

    func setup() {
        HeadphonesModel.shared.$connected
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                guard let self = self else { return }
                if !self.wasConnected && connected {
                    if self.isEnabled {
                        // Slight delay to ensure battery and device name are read
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                            if HeadphonesModel.shared.connected {
                                self.showHUD()
                            }
                        }
                    }
                }
                self.wasConnected = connected
            }
            .store(in: &cancellables)
    }

    func preview() {
        showHUD()
    }

    func showHUD() {
        guard let screen = NSScreen.main else { return }

        dismissTimer?.invalidate()
        dismissTimer = nil

        let hudView = ConnectionHUDView(
            onHoverChanged: { [weak self] hovering in
                self?.handleHover(hovering)
            },
            onDismiss: { [weak self] in
                self?.dismissHUD()
            },
            onOpenWindow: {
                MenuBarController.openMainWindow()
            }
        )

        let hostingController = NSHostingController(rootView: hudView)

        if panel == nil {
            let p = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: 340, height: 130),
                styleMask: [.nonactivatingPanel, .borderless],
                backing: .buffered,
                defer: false
            )
            p.isFloatingPanel = true
            p.level = .statusBar
            p.backgroundColor = .clear
            p.isOpaque = false
            p.hasShadow = false
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
            p.isMovableByWindowBackground = false
            panel = p
        }

        guard let p = panel else { return }
        p.contentViewController = hostingController

        // Positioning: Top-center of the screen, just beneath the notch or top menu bar
        let width: CGFloat = 360
        let height: CGFloat = 140

        let screenFrame = screen.frame
        let visibleFrame = screen.visibleFrame
        let x = screenFrame.origin.x + (screenFrame.width - width) / 2.0
        // If visibleFrame.maxY is below screenFrame.maxY (due to menu bar or notch), anchor right below it
        let targetY = visibleFrame.maxY - height - 4.0
        let initialY = screenFrame.maxY + 10.0 // starts just above the screen

        p.setFrame(NSRect(x: x, y: initialY, width: width, height: height), display: true)
        p.alphaValue = 0.0
        p.orderFrontRegardless()

        // Drop-down animation
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.38
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            p.animator().alphaValue = 1.0
            p.animator().setFrame(NSRect(x: x, y: targetY, width: width, height: height), display: true)
        }

        // Schedule auto-dismiss
        scheduleDismiss(after: 4.5)
    }

    private func handleHover(_ hovering: Bool) {
        isHovered = hovering
        dismissTimer?.invalidate()
        dismissTimer = nil

        if hovering {
            // Keep HUD on screen while user interacts
        } else {
            // Resume dismiss timer when mouse leaves
            scheduleDismiss(after: 2.2)
        }
    }

    private func scheduleDismiss(after seconds: TimeInterval) {
        dismissTimer?.invalidate()
        dismissTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in
            guard let self = self, !self.isHovered else { return }
            self.dismissHUD()
        }
    }

    func dismissHUD() {
        dismissTimer?.invalidate()
        dismissTimer = nil
        guard let p = panel, p.isVisible else { return }

        guard let screen = NSScreen.main else {
            p.orderOut(nil)
            return
        }

        let currentFrame = p.frame
        let exitY = screen.frame.maxY + 10.0

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.28
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            p.animator().alphaValue = 0.0
            p.animator().setFrame(NSRect(x: currentFrame.origin.x, y: exitY, width: currentFrame.width, height: currentFrame.height), display: true)
        }, completionHandler: {
            p.orderOut(nil)
        })
    }
}

