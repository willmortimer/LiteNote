//
//  SettingsView.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @AppStorage("launchAtLogin") private var launchAtLogin = false {
        didSet {
            do {
                if launchAtLogin {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Failed to \(launchAtLogin ? "register" : "unregister") launch at login: \(error)")
            }
        }
    }
    @AppStorage("persistNote") private var persistNote = false

    var body: some View {
        Form {
            Toggle("Launch at login", isOn: $launchAtLogin)
            Toggle("Persist note between launches", isOn: $persistNote)
            Text("Global hotkey: Option+/ to toggle panel")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .padding()
        .frame(width: 420)
    }
}