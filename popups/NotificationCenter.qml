import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Io

PanelWindow {
    id: notifCenter

    required property var screen
    required property var history

    signal closeRequested
    signal clearAllRequested

    anchors {
        bottom: true
        right: true
    }

    margins {
        bottom: 8
        right: 8
    }

    implicitWidth: 420
    implicitHeight: 650

    color: "transparent"
    exclusiveZone: 0

    Process {
        id: appLauncher
        running: false
    }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: "#e61a1a2e"
        border.width: 2
        border.color: "#0078d4"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: "Notifications"
                    font.family: "SF Compact Rounded"
                    font.pixelSize: 18
                    font.bold: true
                    color: "white"
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 80
                    height: 28
                    radius: 4
                    color: clearMouse.containsMouse ? "#333344" : "#222233"

                    Text {
                        anchors.centerIn: parent
                        text: "Clear All"
                        font.family: "SF Compact Rounded"
                        font.pixelSize: 11
                        color: "white"
                    }

                    MouseArea {
                        id: clearMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notifCenter.clearAllRequested()
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 4
                    color: closeMouse.containsMouse ? "#ff4444" : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        font.pixelSize: 14
                        color: "white"
                    }

                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: notifCenter.closeRequested()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#333344"
            }

            ListView {
                id: historyList
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 8
                clip: true

                model: notifCenter.history.slice().reverse()

                delegate: Rectangle {
                    required property var modelData
                    required property int index

                    width: historyList.width
                    height: notifContent.implicitHeight + 24
                    radius: 8
                    color: historyMouse.containsMouse ? "#2a2a3e" : "#1a1a2e"
                    border.width: 1
                    border.color: {
                        if (modelData.urgency === 2)
                            return "#ff4444";
                        if (modelData.urgency === 0)
                            return "#666666";
                        return "#0078d4";
                    }

                    MouseArea {
                        id: historyMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            console.log("Notification clicked:", modelData.summary);

                            if (modelData.actions && modelData.actions.length > 0) {
                                console.log("Invoking action:", modelData.actions[0].text);
                                modelData.actions[0].invoke();
                            } else if (modelData.desktopEntry) {
                                console.log("Opening desktop entry:", modelData.desktopEntry);
                                appLauncher.command = ["gtk-launch", modelData.desktopEntry];
                                appLauncher.running = true;
                            } else {
                                console.log("No action available");
                            }
                        }
                    }

                    RowLayout {
                        id: notifContent
                        anchors {
                            fill: parent
                            margins: 12
                        }
                        spacing: 12

                        IconImage {
                            source: modelData.icon || ""
                            implicitSize: 40
                            visible: source !== ""
                            Layout.alignment: Qt.AlignTop
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.summary || ""
                                    font.family: "SF Compact Rounded"
                                    font.pixelSize: 13
                                    font.bold: true
                                    color: "white"
                                    elide: Text.ElideRight
                                    maximumLineCount: 1
                                }

                                Text {
                                    text: Qt.formatDateTime(modelData.timestamp, "hh:mm")
                                    font.family: "SF Compact Rounded"
                                    font.pixelSize: 10
                                    color: "#888888"
                                }
                            }

                            Text {
                                text: modelData.appName || ""
                                font.family: "SF Compact Rounded"
                                font.pixelSize: 10
                                color: "#aaaaaa"
                                visible: text !== ""
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.body || ""
                                font.family: "SF Compact Rounded"
                                font.pixelSize: 11
                                color: "#cccccc"
                                wrapMode: Text.WordWrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "No notifications"
                    font.family: "SF Compact Rounded"
                    font.pixelSize: 14
                    color: "#666666"
                    visible: historyList.count === 0
                }
            }
        }
    }
}
