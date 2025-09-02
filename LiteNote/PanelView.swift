//
//  PanelView.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI
import AppKit

final class PanelViewModel: ObservableObject {
    @Published var text: String = ""
    @Published var showDotEnvBadge: Bool = false
    @Published var vimMode: Bool = false
    @Published var vimCurrentMode: String = "INSERT"
    
    @AppStorage("persistNote") private var persistNote = false
    var onHide: (() -> Void)?
    
    private var noteURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = dir.appendingPathComponent("LiteNote")
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        return appDir.appendingPathComponent("note.txt")
    }

    func analyzeDotEnv() {
        let firstLine = text.split(whereSeparator: \.isNewline).first.map(String.init) ?? ""
        showDotEnvBadge = firstLine.contains("=") && !firstLine.trimmingCharacters(in: .whitespaces).hasPrefix("#")
    }

    func copyAndHide() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        onHide?()
    }

    func redactCopyAndHide() {
        let redacted = Redactor.redact(text)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(redacted, forType: .string)
        onHide?()
    }

    func clear() { text.removeAll() }
    
    func hide() {
        saveIfNeeded()
        onHide?()
    }
    
    func loadIfNeeded() {
        guard persistNote, let data = try? Data(contentsOf: noteURL),
              let s = String(data: data, encoding: .utf8) else { return }
        text = s
    }
    
    func saveIfNeeded() {
        guard persistNote else { return }
        try? text.data(using: .utf8)?.write(to: noteURL, options: .atomic)
    }
}

struct PanelView: View {
    @ObservedObject var vm: PanelViewModel
    
    @ViewBuilder
    func chip(_ text: String, color: Color? = nil) -> some View {
        Text(text)
            .font(.caption2.weight(.medium))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .foregroundStyle(color == nil ? .secondary : .white)
            .background((color ?? .secondary.opacity(0.12)), in: Capsule(style: .continuous))
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                if vm.showDotEnvBadge { 
                    chip("Detected .env") 
                }
                if vm.vimMode { 
                    chip(vm.vimCurrentMode, color: vm.vimCurrentMode == "INSERT" ? .blue : .orange) 
                }
                Spacer()
                Toggle(isOn: Binding(
                    get: { vm.vimMode },
                    set: { newValue in
                        Task { @MainActor in
                            vm.vimMode = newValue
                        }
                    }
                )) { 
                    Image(systemName: "chevron.left.forwardslash.chevron.right") 
                }
                .toggleStyle(.switch)
                .labelsHidden()
            }
            .padding(.horizontal, 10)

            EditorView(text: $vm.text, wrap: .constant(true), vimMode: $vm.vimMode, onChange: vm.analyzeDotEnv, onVimModeChange: { mode in
                vm.vimCurrentMode = mode
            })
            .frame(minWidth: 480, minHeight: 280)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .textBackgroundColor))
            )

            HStack(spacing: 8) {
                Button("Copy & Hide") { vm.copyAndHide() }
                    .keyboardShortcut(.return, modifiers: [.command])
                    .accessibilityLabel("Copy text to clipboard and hide panel")
                Button("Redact → Copy & Hide") { vm.redactCopyAndHide() }
                    .keyboardShortcut(.return, modifiers: [.command, .shift])
                    .accessibilityLabel("Copy redacted text to clipboard and hide panel")
                Spacer()
                Button("Clear") { vm.clear() }
                    .keyboardShortcut("k", modifiers: [.command])
                    .accessibilityLabel("Clear all text")
                Button("Hide") { vm.hide() }
                    .accessibilityLabel("Hide panel")
            }
            .padding(.horizontal, 10)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(.white.opacity(0.12), lineWidth: 1)
        )
        .shadow(radius: 18, y: 8)
        .frame(minWidth: 520, minHeight: 320)
    }
}