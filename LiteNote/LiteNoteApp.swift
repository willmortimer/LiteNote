//
//  LiteNoteApp.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI
import AppKit
import HotKey

@main
struct LiteNoteApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene { 
        Settings { 
            SettingsView() 
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var panelController: PanelController!
    private var hotKey: HotKey?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "note.text", accessibilityDescription: "Scratch Pad")
            button.toolTip = "LiteNote — toggle scratch pad (⌥/)"
            button.action = #selector(statusItemClicked(_:))
            button.target = self
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }

        panelController = PanelController()

        hotKey = HotKey(key: .slash, modifiers: [.option])
        hotKey?.keyDownHandler = { [weak self] in self?.togglePanel() }
    }
    
    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }
        switch event.type {
        case .rightMouseUp:
            let menu = NSMenu()
            menu.addItem(NSMenuItem(title: "Open", action: #selector(togglePanel), keyEquivalent: ""))
            menu.addItem(.separator())
            menu.addItem(NSMenuItem(title: "Settings…", action: #selector(showSettings), keyEquivalent: ","))
            menu.addItem(.separator())
            menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
            statusItem.popUpMenu(menu)
        default:
            togglePanel()
        }
    }
    
    @objc private func showSettings() {
        NSApp.sendAction(Selector(("showPreferencesWindow:")), to: nil, from: nil)
    }
    
    func applicationShouldRestoreWindows(_ app: NSApplication) -> Bool { 
        return false 
    }

    @objc private func togglePanel() {
        guard let button = statusItem.button else { return }
        panelController.toggle(relativeTo: button)
    }
}
