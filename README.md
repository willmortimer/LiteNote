# LiteNote

A lightweight, always-available scratch pad for macOS with instant global access, Vim mode, and smart redaction.

![LiteNote Demo](demo.png)

## Features

- **🚀 Instant Access**: Global hotkey (`Option+/`) toggles from anywhere
- **📝 Always Ready**: Menu bar app with zero desktop clutter
- **⚡ Vim Mode**: Optional INSERT/NORMAL mode support with hjkl navigation
- **🔒 Smart Redaction**: Automatically detect and redact API keys, secrets
- **💾 Persistence**: Optional text persistence between sessions
- **🌙 Modern Design**: Translucent, native macOS styling
- **♿ Accessible**: Full VoiceOver and accessibility support
- **🔧 Privacy-First**: All data stays local, no network access

## Installation

### Download
1. Download the latest release from [Releases](../../releases)
2. Drag **LiteNote.app** to your Applications folder
3. Launch and grant permissions if prompted

### Build from Source
```bash
git clone https://github.com/willmortimer/LiteNote.git
cd LiteNote
open LiteNote.xcodeproj
```

**Requirements**: macOS 13.0+, Xcode 15.0+

## Usage

### Basic Operations
- **`Option+/`**: Toggle scratch pad from anywhere
- **`⌘+Return`**: Copy text and hide
- **`⌘+Shift+Return`**: Redact sensitive data, copy, and hide  
- **`⌘+K`**: Clear all text
- **`Escape`**: Hide panel

### Vim Mode
Enable in the toggle switch, then:
- **`Escape`**: Switch to NORMAL mode
- **`i`**: Insert at cursor
- **`a`**: Append after cursor  
- **`A`**: Append at end of line
- **`o`**: Open new line below
- **`hjkl`**: Navigate (NORMAL mode)
- **`w/b`**: Word forward/backward

### Settings
- **Right-click menu bar icon**: Access settings and options
- **`⌘+,`**: Open Settings window
- Configure launch at login and text persistence

## Smart Redaction

LiteNote automatically detects and redacts common sensitive patterns:

- **API Keys**: OpenAI (`sk-...`), AWS (`AKIA...`)
- **Tokens**: Bearer tokens, GitHub tokens
- **Environment Variables**: Common secrets in `.env` files
  - `OPENAI_API_KEY`, `STRIPE_SECRET`, `AWS_SECRET_ACCESS_KEY`
  - `GITHUB_TOKEN`, `DATABASE_URL`, `REDIS_URL`

Example:
```bash
# Before redaction
OPENAI_API_KEY=sk-1234567890abcdef
DATABASE_URL=postgresql://user:pass@host/db

# After redaction  
OPENAI_API_KEY=***REDACTED***
DATABASE_URL=***REDACTED***
```

## Privacy & Security

- ✅ **Local Only**: No network connections, all data stays on your Mac
- ✅ **No Analytics**: Zero telemetry or tracking
- ✅ **Sandboxed**: Runs with minimal system permissions
- ✅ **Optional Persistence**: Text storage is opt-in only
- ✅ **Smart Defaults**: Redaction protects against accidental sharing

Persistent data (when enabled) is stored at:
```
~/Library/Application Support/LiteNote/note.txt
```

## Architecture

- **SwiftUI + AppKit**: Modern UI with mature text editing (NSTextView)
- **Menu Bar Extra**: Always available, minimal system resources
- **Floating Panel**: Non-intrusive, hides automatically
- **HotKey Library**: [soffes/HotKey](https://github.com/soffes/HotKey) for global shortcuts

## Development

### Project Structure
```
LiteNote/
├── LiteNoteApp.swift          # Main app + status bar setup
├── PanelController.swift      # Window management
├── PanelView.swift           # SwiftUI interface + ViewModel  
├── EditorView.swift          # NSTextView wrapper + Vim mode
├── Redactor.swift            # Security pattern matching
├── SettingsView.swift        # Preferences panel
└── Assets.xcassets/          # App icons and resources
```

### Adding New Redaction Rules
Edit `Redactor.swift`:
```swift
("Rule Name", #"regex-pattern"#, "replacement-$1")
```

### Debug Mode
Enable debug logging:
1. **Xcode**: Edit Scheme → Arguments → Add `-DebugMode`
2. **Terminal**: `LiteNote.app/Contents/MacOS/LiteNote -DebugMode`

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

MIT License - see [LICENSE](LICENSE) for details.

## Credits

- **HotKey**: [soffes/HotKey](https://github.com/soffes/HotKey) for global shortcuts
- **Design Inspiration**: macOS screenshot shelf and native system panels

---

**Made for developers, by developers** 🛠️

*Keep your secrets safe, your thoughts organized, and your workflow uninterrupted.*
