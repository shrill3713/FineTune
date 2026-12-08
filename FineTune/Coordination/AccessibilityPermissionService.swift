// FineTune/Audio/Keys/AccessibilityPermissionService.swift
import AppKit
import ApplicationServices
import os

@MainActor
protocol AccessibilityTrustProviding: AnyObject {
    /// Authoritative, non-cached read.
    var isTrusted: Bool { get }
    /// Syncs cached state against the authoritative read.
    func refresh()
}

/// Tracks AX trust on activation and by polling, as well as distributed notifications.
/// macOS does not reliably deliver its distributed AX notification after a grant.
@Observable
@MainActor
final class AccessibilityPermissionService: AccessibilityTrustProviding {
    private(set) var isTrustedCached: Bool

    /// Invoked on the main actor whenever `isTrustedCached` flips. Global path —
    /// `.onChange` in a view is insufficient because the popup may not be mounted.
    var onTrustChanged: ((Bool) -> Void)?

    private let trustProvider: () -> Bool

    private var trustObserver: NSObjectProtocol?
    private var activationObserver: NSObjectProtocol?
    private var trustTimer: Timer?
    private var debounceTask: Task<Void, Never>?

    private let logger = Logger(subsystem: "com.finetuneapp.FineTune", category: "AccessibilityPermissionService")

    var refreshDidFinish: (() -> Void)?

    init(trustProvider: @escaping () -> Bool = { AXIsProcessTrusted() }) {
        self.trustProvider = trustProvider
        self.isTrustedCached = trustProvider()
    }

    var isTrusted: Bool {
        trustProvider()
    }

    func refresh() {
        let current = trustProvider()
        guard current != isTrustedCached else {
            refreshDidFinish?()
            return
        }
        isTrustedCached = current
        logger.info("Accessibility trust refreshed synchronously: \(current ? "granted" : "revoked")")
        onTrustChanged?(current)
        refreshDidFinish?()
    }

    /// Idempotent. No permission prompt: these checks only observe current trust.
    func start() {
        guard trustObserver == nil else { return }
        refresh()
        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        trustTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        if let trustTimer { RunLoop.main.add(trustTimer, forMode: .common) }
        trustObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.apple.accessibility.api"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.scheduleDebouncedRefresh()
            }
        }
    }

    /// Idempotent.
    func stop() {
        debounceTask?.cancel()
        debounceTask = nil
        trustTimer?.invalidate()
        trustTimer = nil
        if let activationObserver { NotificationCenter.default.removeObserver(activationObserver) }
        activationObserver = nil
        if let observer = trustObserver {
            DistributedNotificationCenter.default().removeObserver(observer)
            trustObserver = nil
        }
    }

    private func scheduleDebouncedRefresh() {
        debounceTask?.cancel()
        debounceTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled, let self else { return }
            self.refresh()
            self.debounceTask = nil
        }
    }

    /// Prompts for AX access and registers the app in the Accessibility pane list
    /// as a side effect — the only supported pre-population path.
    @discardableResult
    func promptForTrust() -> Bool {
        // Literal value of kAXTrustedCheckOptionPrompt; the framework symbol is a
        // non-concurrency-safe global var in Swift 6 and the constant has been
        // "AXTrustedCheckOptionPrompt" since macOS 10.9.
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    func openSystemSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    /// Registers in the AX list and opens System Settings as a cross-version fallback.
    func requestAccess() {
        let trusted = promptForTrust()
        refresh()
        if !trusted {
            openSystemSettings()
        }
    }
}
