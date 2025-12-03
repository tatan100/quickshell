# Quickshell Configuration
Personal Quickshell configuration files for Hyprland.

## Description
A modular Quickshell setup with panel bar, notifications, OSD, and system tray integration.

## Structure
```
├── shell.qml                    # Main entry point
├── Bar.qml                      # Bottom panel
├── components/                  # UI components
│   ├── ClockWidget.qml
│   └── Time.qml
├── osd/                         # On-screen displays
│   ├── CapsLockOSD.qml
│   └── VolumeOSD.qml
└── popups/                      # Popup windows
    ├── NotificationCenter.qml
    ├── NotificationPopup.qml
    └── SystemTrayPopup.qml
```

## Requirements
- Quickshell
- Hyprland
- PipeWire
- NetworkManager
- Rofi
- Ghostty
- Fonts: SF Compact Rounded, Material Symbols Rounded

## Installation
```
git clone https://github.com/tatan100/quickshell.git ~/.config/quickshell
```

Add to Hyprland config:
```
exec-once = qs
```

## Theme
Dark theme with `#1a1a2e` background and `#0078d4` blue accent.