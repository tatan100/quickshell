import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import qs.components

Scope {
    id: root

    signal clockClicked
    signal trayClicked

    property bool systemTrayPopupVisible: false

    PwObjectTracker {
        id: audioTracker
        objects: [Pipewire.defaultAudioSink]
    }

    Process {
        id: launcherProc
        command: ["rofi", "-show", "drun", "-me-select-entry", '', "-me-accept-entry", "MousePrimary"]
    }
    Process {
        id: volumeUp
        command: ["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", "5%+"]
    }
    Process {
        id: volumeDown
        command: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-"]
    }
    Process {
        id: volumeMute
        command: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
    }
    Process {
        id: networkManager
        command: ["ghostty", "-e", "nmtui"]
    }

    property string netIcon: "sync"
    property string netStatus: "Initializing..."
    property color netColor: "white"

    Process {
        id: netMonitor
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser {
            onRead: {
                netChecker.running = false;
                netChecker.running = true;
            }
        }
    }

    Process {
        id: netChecker
        running: false
        command: ["bash", "-c", "echo $(nmcli networking connectivity):$(nmcli -t -f TYPE,STATE connection show --active | head -n1):$(nmcli -t -f TYPE connection show --active | grep vpn | head -n1)"]

        stdout: SplitParser {
            onRead: data => {
                var line = data.trim();
                var parts = line.split(":");
                var connectivity = parts[0];
                var type = parts[1] || "";
                var vpn = parts[3] || "";

                root.netColor = "white";

                if (vpn === "vpn") {
                    root.netIcon = "\uf350";
                    root.netStatus = "VPN Connected";
                    netChecker.running = false;
                    return;
                }
                if (connectivity === "none" || !type) {
                    root.netIcon = "\ue1da";
                    root.netStatus = "No Connection";
                    root.netColor = "#ffaaaa";
                    netChecker.running = false;
                    return;
                }
                if (connectivity === "limited") {
                    root.netIcon = "\uf063";
                    root.netStatus = "No Internet";
                    root.netColor = "#ffaaaa";
                    netChecker.running = false;
                    return;
                }
                if (type === "802-3-ethernet") {
                    root.netIcon = "\ueb2f";
                    root.netStatus = "Ethernet";
                    netChecker.running = false;
                } else if (type === "802-11-wireless") {
                    wifiSignalChecker.running = false;
                    wifiSignalChecker.running = true;
                } else {
                    root.netIcon = "\ue640";
                    root.netStatus = "Connected (" + type + ")";
                    netChecker.running = false;
                }
            }
        }
    }

    Process {
        id: wifiSignalChecker
        running: false
        command: ["bash", "-c", "nmcli -t -f IN-USE,SIGNAL dev wifi | grep '^*' | cut -d: -f2"]
        stdout: SplitParser {
            onRead: data => {
                var signal = parseInt(data.trim()) || 0;
                root.netStatus = "WiFi (" + signal + "%)";
                root.netColor = "white";

                if (signal === 0)
                    root.netIcon = "\uf0b0";
                else if (signal <= 25)
                    root.netIcon = "\uebe4";
                else if (signal <= 50)
                    root.netIcon = "\uebd6";
                else if (signal <= 75)
                    root.netIcon = "\uebe1";
                else
                    root.netIcon = "\ue1d8";

                wifiSignalChecker.running = false;
            }
        }
    }

    Component.onCompleted: {
        netChecker.running = true;
    }

    Variants {
        model: Quickshell.screens

        delegate: Component {
            PanelWindow {
                id: barWindow
                required property var modelData
                screen: modelData

                anchors {
                    bottom: true
                    left: true
                    right: true
                }

                implicitHeight: 48
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    color: "#cc1a1a2e"

                    Rectangle {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                        }
                        height: 1
                        color: "#33ffffff"
                    }
                }

                // Start menu & workspaces
                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    height: parent.height

                    Rectangle {
                        width: 40
                        height: 40
                        radius: 4
                        anchors.verticalCenter: parent.verticalCenter
                        color: startMouse.containsMouse ? "#22ffffff" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "\ue9e2"
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 24
                            color: "#00aaff"
                        }

                        MouseArea {
                            id: startMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: launcherProc.startDetached()
                        }
                    }

                    Repeater {
                        model: Hyprland.workspaces.values.filter(ws => ws.id > 0 && !ws.name.startsWith("special:"))

                        Rectangle {
                            required property var modelData
                            width: 40
                            height: 40
                            radius: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: wsMouse.containsMouse ? "#22ffffff" : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: parent.modelData.id
                                color: modelData.id === Hyprland.focusedMonitor?.activeWorkspace?.id ? "#ffffff" : "#aaaaaa"
                                font.family: "SF Compact Rounded"
                                font.pixelSize: 14
                                font.bold: modelData.id === Hyprland.focusedMonitor?.activeWorkspace?.id
                            }

                            Rectangle {
                                width: 16
                                height: 3
                                radius: 2
                                color: "#00aaff"
                                anchors {
                                    bottom: parent.bottom
                                    horizontalCenter: parent.horizontalCenter
                                    bottomMargin: 4
                                }
                                visible: modelData.id === Hyprland.focusedMonitor?.activeWorkspace?.id
                                Behavior on width {
                                    NumberAnimation {
                                        duration: 200
                                    }
                                }
                            }

                            MouseArea {
                                id: wsMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: Hyprland.dispatch(`workspace ${parent.modelData.id}`)
                            }
                        }
                    }
                }

                // System tray, volume, network, clock
                Row {
                    anchors {
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        rightMargin: 0
                    }
                    height: parent.height
                    spacing: 0

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        rightPadding: 10

                        // System Tray Button
                        Rectangle {
                            width: 28
                            height: 36
                            radius: 4
                            color: trayButtonMouse.containsMouse ? "#22ffffff" : "transparent"
                            anchors.verticalCenter: parent.verticalCenter
                            visible: SystemTray.items.values.length > 0

                            Text {
                                anchors.centerIn: parent
                                text: root.systemTrayPopupVisible ? "\ue313" : "\ue316"
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                color: "white"
                            }

                            MouseArea {
                                id: trayButtonMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.trayClicked()
                            }
                        }

                        // Volume
                        Rectangle {
                            height: 36
                            width: 36
                            radius: 4
                            color: volMouse.containsMouse ? "#22ffffff" : "transparent"
                            anchors.verticalCenter: parent.verticalCenter

                            property var audioSink: Pipewire.defaultAudioSink
                            property var audioObj: audioSink ? audioSink.audio : null
                            readonly property bool isMuted: audioObj ? audioObj.muted : false
                            readonly property real volumeVal: audioObj ? (audioObj.volume ?? 0) : 0

                            Text {
                                anchors.centerIn: parent
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                color: parent.isMuted ? "#ff4444" : "white"
                                text: {
                                    if (parent.isMuted)
                                        return "\ue04f";
                                    var v = parent.volumeVal;
                                    if (v <= 0.001)
                                        return "\ue04e";
                                    if (v < 0.5)
                                        return "\ue04d";
                                    return "\ue050";
                                }
                            }

                            MouseArea {
                                id: volMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: volumeMute.startDetached()
                                onWheel: wheel => {
                                    if (wheel.angleDelta.y > 0)
                                        volumeUp.startDetached();
                                    else
                                        volumeDown.startDetached();
                                }
                            }
                        }

                        // Network
                        Rectangle {
                            width: 36
                            height: 36
                            radius: 4
                            color: netMouse.containsMouse ? "#22ffffff" : "transparent"
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                font.family: "Material Symbols Rounded"
                                font.pixelSize: 20
                                color: root.netColor
                                text: root.netIcon
                                renderType: Text.NativeRendering
                            }

                            MouseArea {
                                id: netMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: networkManager.startDetached()
                                ToolTip.visible: containsMouse
                                ToolTip.text: root.netStatus
                                ToolTip.delay: 500
                            }
                        }

                        // Clock
                        Rectangle {
                            width: clockWidget.implicitWidth + 20
                            height: 36
                            radius: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: clockMouse.containsMouse ? "#22ffffff" : "transparent"

                            ClockWidget {
                                id: clockWidget
                                anchors.centerIn: parent
                                horizontalAlignment: Text.AlignHCenter
                                font.family: "SF Compact Rounded"
                            }

                            MouseArea {
                                id: clockMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.clockClicked()
                            }
                        }
                    }

                    Rectangle {
                        width: 8
                        height: parent.height
                        color: showDesktopMouse.containsMouse ? "#33ffffff" : "transparent"

                        Rectangle {
                            width: 1
                            height: 20
                            color: "#33ffffff"
                            anchors {
                                left: parent.left
                                verticalCenter: parent.verticalCenter
                            }
                        }

                        MouseArea {
                            id: showDesktopMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Hyprland.dispatch("togglespecialworkspace minimize")
                        }
                    }
                }
            }
        }
    }
}
