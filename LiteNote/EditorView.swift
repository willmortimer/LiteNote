//
//  EditorView.swift
//  LiteNote
//
//  Created by Will Mortimer on 8/30/25.
//

import SwiftUI
import AppKit

enum VimMode {
    case normal
    case insert
}

final class LiteTextView: NSTextView {
    private let DEBUG_ENABLED = ProcessInfo.processInfo.arguments.contains("-DebugMode")
    
    var vimEnabled = false
    var vimMode: VimMode = .insert {
        didSet {
            DispatchQueue.main.async {
                self.onVimModeChange?(self.vimMode == .insert ? "INSERT" : "NORMAL")
            }
        }
    }
    var onVimModeChange: ((String) -> Void)?
    
    override func keyDown(with event: NSEvent) {
        guard vimEnabled,
              event.modifierFlags.intersection(.deviceIndependentFlagsMask).isEmpty,
              event.type == .keyDown,
              let chars = event.charactersIgnoringModifiers, chars.count == 1
        else { 
            return super.keyDown(with: event) 
        }

        switch vimMode {
        case .normal:
            handleNormalMode(chars: chars)
        case .insert:
            handleInsertMode(chars: chars, event: event)
        }
    }
    
    private func handleNormalMode(chars: String) {
        switch chars {
        case "h": moveLeft(nil)
        case "l": moveRight(nil)
        case "j": moveDown(nil)
        case "k": moveUp(nil)
        case "w": moveWordForward(nil)
        case "b": moveWordBackward(nil)
        case "i": 
            vimMode = .insert
            updateCursor()
        case "a":
            moveRight(nil)
            vimMode = .insert
            updateCursor()
        case "A":
            moveToEndOfLine(nil)
            vimMode = .insert
            updateCursor()
        case "I":
            moveToBeginningOfLine(nil)
            vimMode = .insert
            updateCursor()
        case "o":
            moveToEndOfLine(nil)
            insertNewline(nil)
            vimMode = .insert
            updateCursor()
        case "O":
            moveToBeginningOfLine(nil)
            insertNewline(nil)
            moveUp(nil)
            vimMode = .insert
            updateCursor()
        default:
            break
        }
    }
    
    private func handleInsertMode(chars: String, event: NSEvent) {
        switch chars {
        case String(Character(UnicodeScalar(27)!)): // Escape key
            vimMode = .normal
            updateCursor()
        default:
            super.keyDown(with: event)
        }
    }
    
    override func keyUp(with event: NSEvent) {
        // Handle escape key properly for vim mode
        if vimEnabled && event.keyCode == 53 { // Escape key code
            if vimMode == .insert {
                vimMode = .normal
                updateCursor()
                return
            }
        }
        super.keyUp(with: event)
    }
    
    private func updateCursor() {
        // Visual indication of vim mode could be added here
        // For now, just ensure we stay responsive
        window?.makeFirstResponder(self)
    }
}

struct EditorView: NSViewRepresentable {
    @Binding var text: String
    @Binding var wrap: Bool
    @Binding var vimMode: Bool
    var onChange: () -> Void
    var onVimModeChange: ((String) -> Void)?
    
    private let DEBUG_ENABLED = ProcessInfo.processInfo.arguments.contains("-DebugMode")

    func makeNSView(context: Context) -> NSTextViewContainer {
        let container = NSTextViewContainer()
        let tv = container.textView

        if DEBUG_ENABLED { print("🔧 Setting up NSTextView") }
        
        // Font and colors with debug info
        let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
        let textColor = NSColor.labelColor
        let bgColor = NSColor.textBackgroundColor
        
        if DEBUG_ENABLED {
            print("🎨 Font: \(font)")
            print("🎨 Text color: \(textColor)")  
            print("🎨 Background color: \(bgColor)")
        }
        
        tv.font = font
        tv.textColor = textColor
        tv.drawsBackground = true
        tv.backgroundColor = bgColor
        tv.usesAdaptiveColorMappingForDarkAppearance = true
        
        tv.isAutomaticQuoteSubstitutionEnabled = false
        tv.isAutomaticDashSubstitutionEnabled = false
        tv.isAutomaticDataDetectionEnabled = false
        tv.isAutomaticTextReplacementEnabled = false
        tv.isRichText = false
        tv.isGrammarCheckingEnabled = false
        tv.isContinuousSpellCheckingEnabled = false
        tv.usesFindPanel = true
        tv.allowsUndo = true
        tv.isEditable = true
        tv.isSelectable = true
        tv.textContainerInset = NSSize(width: 6, height: 6)
        tv.delegate = context.coordinator
        tv.vimEnabled = vimMode
        tv.onVimModeChange = onVimModeChange

        let sv = container.scrollView
        sv.hasVerticalScroller = true
        sv.hasHorizontalScroller = true
        sv.drawsBackground = false

        tv.string = text
        if DEBUG_ENABLED {
            print("📝 Initial text set to: '\(text)'")
            print("📐 TextView bounds: \(tv.bounds)")
            print("📐 TextView frame: \(tv.frame)")
        }

        container.configureWrapping = { wrap in
            applyWrap(tv, scrollView: sv, wrap: wrap, debug: DEBUG_ENABLED)
        }
        applyWrap(tv, scrollView: sv, wrap: wrap, debug: DEBUG_ENABLED)

        return container
    }

    func updateNSView(_ container: NSTextViewContainer, context: Context) {
        let tv = container.textView

        if tv.string != text {
            if DEBUG_ENABLED { print("🔄 Updating text from '\(tv.string)' to '\(text)'") }
            let prevSel = tv.selectedRange()
            tv.string = text
            let utf16Len = (text as NSString).length
            if prevSel.location <= utf16Len {
                tv.setSelectedRange(prevSel)
            } else {
                tv.setSelectedRange(NSRange(location: utf16Len, length: 0))
            }
            if DEBUG_ENABLED { print("✅ Text updated, cursor at: \(tv.selectedRange())") }
        }
        
        if tv.vimEnabled != vimMode {
            if DEBUG_ENABLED { print("🔄 Vim mode changing from \(tv.vimEnabled) to \(vimMode)") }
            tv.vimEnabled = vimMode
            // When vim is enabled, start in insert mode for immediate typing
            if vimMode {
                tv.vimMode = .insert
            }
        }

        container.setWrap(wrap)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, NSTextViewDelegate {
        let parent: EditorView
        init(_ parent: EditorView) { self.parent = parent }
        func textDidChange(_ notification: Notification) {
            guard let tv = notification.object as? NSTextView else { return }
            if parent.DEBUG_ENABLED {
                print("📝 Text changed to: '\(tv.string)' (length: \(tv.string.count))")
                print("🎨 Current font: \(tv.font?.description ?? "nil")")
                print("🎨 Current textColor: \(tv.textColor?.description ?? "nil")")
                print("📐 TextView frame: \(tv.frame)")
                print("📐 Container size: \(tv.textContainer?.containerSize ?? .zero)")
            }
            DispatchQueue.main.async {
                self.parent.text = tv.string
                self.parent.onChange()
            }
        }
    }
}

private func applyWrap(_ tv: NSTextView, scrollView: NSScrollView, wrap: Bool, debug: Bool = false) {
    guard let tc = tv.textContainer else { return }
    if debug { print("📏 Applying wrap: \(wrap), scrollView content size: \(scrollView.contentSize)") }
    
    if wrap {
        let width = max(scrollView.contentSize.width, 600)
        tc.widthTracksTextView = false
        tc.containerSize = NSSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        tv.isHorizontallyResizable = false
        if debug { print("📏 Set wrap mode with width: \(width)") }
    } else {
        tc.widthTracksTextView = false
        tc.containerSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        tv.isHorizontallyResizable = true
        if debug { print("📏 Set no-wrap mode") }
    }
    
    // Force layout update
    tv.needsLayout = true
    tv.layoutManager?.ensureLayout(for: tc)
    if debug { print("📏 Final container size: \(tc.containerSize)") }
}

final class NSTextViewContainer: NSView {
    let scrollView = NSScrollView()
    let textView = LiteTextView(frame: .zero)
    var configureWrapping: ((Bool) -> Void)?
    private var currentWrap: Bool = true

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        scrollView.documentView = textView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError() }

    override var acceptsFirstResponder: Bool { false }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        DispatchQueue.main.async { self.window?.makeFirstResponder(self.textView) }
    }

    override func layout() {
        super.layout()
        applyWrap(textView, scrollView: scrollView, wrap: currentWrap)
    }

    func setWrap(_ wrap: Bool) {
        currentWrap = wrap
        configureWrapping?(wrap)
    }
}