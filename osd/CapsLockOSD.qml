import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

Scope {
    id: root

    required property string sharedOsdState
    required property int sharedOsdVersion
    signal requestShow(string type)

    property bool capsLockOn: false
    property bool lastCapsState: false

    Timer {
        id: capsPoller
        interval: 80
        repeat: true
        running: true
        onTriggered: capsChecker.running = true
    }

    Process {
        id: capsChecker
        command: ["bash", "-c", "hyprctl devices -j | grep -q '\"capsLock\": true' && echo 'true' || echo 'false'"]

        stdout: SplitParser {
            onRead: data => {
                var newState = (data.trim() === "true");

                if (newState !== root.lastCapsState) {
                    root.capsLockOn = newState;
                    root.lastCapsState = newState;
                    root.requestShow("capslock");
                    hideTimer.restart();
                }
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: {
            if (root.sharedOsdState === "capslock") {
                root.requestShow("");
            }
        }
    }

    onSharedOsdVersionChanged: {
        if (root.sharedOsdState !== "capslock") {
            hideTimer.stop();
        }
    }

    LazyLoader {
        active: root.sharedOsdState === "capslock"

        PanelWindow {
            anchors {
                bottom: true
                left: true
                right: true
            }

            color: "transparent"
            exclusiveZone: 0
            mask: Region {}

            Rectangle {
                width: 240
                height: 80
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 8
                color: root.capsLockOn ? "#cc1a1a2e" : "#cc2e1a1a"
                border.width: 2
                border.color: root.capsLockOn ? "#0078d4" : "#666666"

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 28
                        color: root.capsLockOn ? "#0078d4" : "#888888"
                        text: "\ue897"
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        font.family: "SF Compact Rounded"
                        font.pixelSize: 14
                        font.bold: true
                        color: "white"
                        text: root.capsLockOn ? "CAPS LOCK ON" : "Caps Lock Off"
                    }
                }
            }
        }
    }
}
