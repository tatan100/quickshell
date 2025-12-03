import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Widgets

Scope {
    id: root

    required property string sharedOsdState
    required property int sharedOsdVersion
    signal requestShow(string type)

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    property var audioSink: Pipewire.defaultAudioSink
    property var audioObj: audioSink ? audioSink.audio : null

    property real lastVolume: audioObj ? audioObj.volume : 0
    property bool lastMuted: audioObj ? audioObj.muted : false

    onAudioObjChanged: {
        if (audioObj) {
            lastVolume = audioObj.volume;
            lastMuted = audioObj.muted;
        }
    }

    Connections {
        target: root

        function onLastVolumeChanged() {
            if (root.audioObj) {
                root.requestShow("volume");
                hideTimer.restart();
            }
        }

        function onLastMutedChanged() {
            if (root.audioObj) {
                root.requestShow("volume");
                hideTimer.restart();
            }
        }
    }

    Timer {
        interval: 50
        repeat: true
        running: true
        onTriggered: {
            if (root.audioObj) {
                var newVol = root.audioObj.volume;
                var newMute = root.audioObj.muted;
                if (newVol !== root.lastVolume) {
                    root.lastVolume = newVol;
                }
                if (newMute !== root.lastMuted) {
                    root.lastMuted = newMute;
                }
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: {
            if (root.sharedOsdState === "volume") {
                root.requestShow("");
            }
        }
    }

    onSharedOsdVersionChanged: {
        if (root.sharedOsdState !== "volume") {
            hideTimer.stop();
        }
    }

    LazyLoader {
        active: root.sharedOsdState === "volume"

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
                width: 320
                height: 60
                anchors.horizontalCenter: parent.horizontalCenter
                radius: 8
                color: "#cc1a1a2e"
                border.width: 2
                border.color: "#0078d4"

                RowLayout {
                    anchors {
                        fill: parent
                        leftMargin: 16
                        rightMargin: 16
                    }
                    spacing: 12

                    Text {
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 28
                        color: "white"
                        text: {
                            if (!root.audioObj)
                                return "\ue04e";
                            if (root.audioObj.muted)
                                return "\ue04f";
                            var v = root.audioObj.volume ?? 0;
                            if (v <= 0.001)
                                return "\ue04e";
                            if (v < 0.5)
                                return "\ue04d";
                            return "\ue050";
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 10
                        radius: 5
                        color: "#333344"

                        Rectangle {
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }

                            implicitWidth: {
                                if (!root.audioObj || root.audioObj.muted)
                                    return 0;
                                return parent.width * (root.audioObj.volume ?? 0);
                            }
                            radius: parent.radius
                            color: "#0078d4"

                            Behavior on implicitWidth {
                                NumberAnimation {
                                    duration: 100
                                }
                            }
                        }
                    }

                    Text {
                        font.family: "SF Compact Rounded"
                        font.pixelSize: 16
                        font.bold: true
                        color: "white"
                        text: {
                            if (!root.audioObj)
                                return "--%";
                            if (root.audioObj.muted)
                                return "Muted";
                            return Math.round((root.audioObj.volume ?? 0) * 100) + "%";
                        }
                        Layout.minimumWidth: 60
                    }
                }
            }
        }
    }
}
