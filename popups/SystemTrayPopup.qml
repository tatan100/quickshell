import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

PanelWindow {
    id: trayPopup

    required property var screen

    signal closeRequested

    anchors {
        bottom: true
        right: true
    }

    margins {
        bottom: 8
        right: 8
    }

    implicitWidth: Math.max(250, Math.min((SystemTray.items.values.length * 64) + 32, screen.width - 100))
    implicitHeight: 140

    color: "transparent"
    exclusiveZone: 0

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#e61a1a2e"
        border.width: 2
        border.color: "#0078d4"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "System Tray"
                    font.family: "SF Compact Rounded"
                    font.pixelSize: 16
                    font.bold: true
                    color: "white"
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 24
                    height: 24
                    radius: 4
                    color: closeMouse.containsMouse ? "#ff4444" : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 12
                        color: "white"
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: trayPopup.closeRequested()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#333344"
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 64

                Flickable {
                    anchors.fill: parent
                    contentWidth: trayRow.implicitWidth
                    contentHeight: height
                    clip: true
                    flickableDirection: Flickable.HorizontalFlick

                    Row {
                        id: trayRow
                        anchors.centerIn: parent
                        height: parent.height
                        spacing: 8

                        Repeater {
                            model: SystemTray.items

                            Rectangle {
                                id: trayItem
                                required property var modelData

                                width: 56
                                height: 64
                                radius: 8
                                color: trayMouse.containsMouse ? "#2a2a3e" : "#1a1a2e"
                                border.width: 1
                                border.color: "#333344"

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    IconImage {
                                        source: trayItem.modelData.icon
                                        implicitSize: 28
                                        Layout.alignment: Qt.AlignHCenter
                                    }

                                    Text {
                                        text: trayItem.modelData.title || ""
                                        font.family: "SF Compact Rounded"
                                        font.pixelSize: 9
                                        color: "#aaaaaa"
                                        elide: Text.ElideRight
                                        maximumLineCount: 1
                                        Layout.maximumWidth: 52
                                        Layout.alignment: Qt.AlignHCenter
                                        visible: text !== ""
                                    }
                                }

                                QsMenuAnchor {
                                    id: menuAnchor
                                    menu: trayItem.modelData.menu
                                    anchor.window: trayPopup
                                    anchor.item: trayItem
                                }

                                MouseArea {
                                    id: trayMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton

                                    onClicked: mouse => {
                                        if (mouse.button === Qt.LeftButton) {
                                            trayItem.modelData.activate();
                                        } else if (mouse.button === Qt.RightButton) {
                                            if (menuAnchor.menu) {
                                                menuAnchor.open();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "No tray items"
                    font.family: "SF Compact Rounded"
                    font.pixelSize: 14
                    color: "#666666"
                    visible: SystemTray.items.values.length === 0
                }
            }
        }
    }
}
