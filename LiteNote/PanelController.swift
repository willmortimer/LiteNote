//
//  PanelController.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI
import AppKit

final class KeyablePanel: NSPanel {
    override var canBecomeKey: Bool { return true }
    override var canBecomeMain: Bool { return false }
    override func cancelOperation(_ sender: Any?) { 
        orderOut(nil) 
    }
}

final class PanelController {
    private let panel: KeyablePanel
    private let hosting: NSHostingView<PanelView>
    private let vm = PanelViewModel()

    init() {
        hosting = NSHostingView(rootView: PanelView(vm: vm))

        panel = KeyablePanel(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 360),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered, defer: false
        )
        panel.level = .floating
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = true
        panel.collectionBehavior = [.transient, .ignoresCycle, .moveToActiveSpace]
        panel.isReleasedWhenClosed = false
        panel.contentView = hosting
        
        // Setup hide callback
        vm.onHide = { [weak self] in
            self?.panel.orderOut(nil)
        }
    }

    func toggle(relativeTo statusButton: NSStatusBarButton) {
        if panel.isVisible { 
            panel.orderOut(nil) 
            return 
        }

        if let win = statusButton.window, let screen = win.screen {
            let buttonFrame = win.convertToScreen(statusButton.convert(statusButton.bounds, to: nil))
            var x = buttonFrame.midX - panel.frame.width/2
            var y = buttonFrame.minY - panel.frame.height - 8
            let vf = screen.visibleFrame
            x = max(vf.minX, min(x, vf.maxX - panel.frame.width))
            y = max(vf.minY, min(y, vf.maxY - panel.frame.height))
            panel.setFrameTopLeftPoint(NSPoint(x: x, y: y + panel.frame.height))
        }

        vm.loadIfNeeded()
        NSApp.activate(ignoringOtherApps: true)
        panel.makeKeyAndOrderFront(nil)

        DispatchQueue.main.async {
            if let tv = self.findTextView(in: self.hosting) {
                self.panel.makeFirstResponder(tv)
            }
        }
    }
    
    private func findTextView(in view: NSView) -> NSTextView? {
        if let textView = view as? NSTextView {
            return textView
        }
        for subview in view.subviews {
            if let found = findTextView(in: subview) {
                return found
            }
        }
        return nil
    }
}