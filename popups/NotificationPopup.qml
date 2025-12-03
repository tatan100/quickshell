import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

PanelWindow {
    id: notifWindow

    required property var screen

    signal notificationReceived(var notification)

    anchors {
        bottom: true
        right: true
    }

    margins {
        bottom: 8
        right: 8
    }

    implicitWidth: 400
    implicitHeight: notifList.contentHeight

    color: "transparent"
    exclusiveZone: 0

    NotificationServer {
        id: notificationServer

        onNotification: notification => {
            console.log("Notification received:", notification.summary);
            notification.tracked = true;

            notifWindow.notificationReceived(notification);

            if (notificationServer.trackedNotifications.values.length > 5) {
                var oldest = notificationServer.trackedNotifications.values[0];
                console.log("Auto-dismissing oldest:", oldest.summary);
                oldest.expire();
            }
        }
    }

    ListView {
        id: notifList
        anchors.fill: parent

        spacing: 8
        interactive: false
        clip: true

        verticalLayoutDirection: ListView.BottomToTop

        model: notificationServer.trackedNotifications

        delegate: Item {
            id: notifItem

            required property var modelData

            width: notifList.width
            height: notifRect.height

            Rectangle {
                id: notifRect
                anchors {
                    left: parent.left
                    right: parent.right
                }
                radius: 8
                color: "#cc1a1a2e"
                border.width: 2
                border.color: {
                    if (notifItem.modelData.urgency === 2)
                        return "#ff4444";
                    if (notifItem.modelData.urgency === 0)
                        return "#666666";
                    return "#0078d4";
                }

                implicitHeight: contentColumn.implicitHeight + 24

                Timer {
                    id: dismissTimer
                    interval: {
                        if (notifItem.modelData.urgency === 2)
                            return 0;
                        return 5000;
                    }
                    running: interval > 0 && !notifMouse.containsMouse
                    onTriggered: {
                        console.log("Auto-expiring:", notifItem.modelData.summary);
                        notifItem.modelData.expire();
                    }
                }

                MouseArea {
                    id: notifMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.NoButton
                    onEntered: dismissTimer.stop()
                    onExited: {
                        if (dismissTimer.interval > 0) {
                            dismissTimer.restart();
                        }
                    }
                }

                RowLayout {
                    anchors {
                        fill: parent
                        margins: 12
                        rightMargin: 40
                    }
                    spacing: 12

                    IconImage {
                        source: notifItem.modelData.icon || ""
                        implicitSize: 40
                        visible: source !== ""
                        Layout.alignment: Qt.AlignTop
                    }

                    ColumnLayout {
                        id: contentColumn
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                Layout.fillWidth: true
                                text: notifItem.modelData.summary || ""
                                font.family: "SF Compact Rounded"
                                font.pixelSize: 14
                                font.bold: true
                                color: "white"
                                elide: Text.ElideRight
                                maximumLineCount: 1
                            }

                            Text {
                                text: notifItem.modelData.appName || ""
                                font.family: "SF Compact Rounded"
                                font.pixelSize: 11
                                color: "#aaaaaa"
                                visible: text !== ""
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: notifItem.modelData.body || ""
                            font.family: "SF Compact Rounded"
                            font.pixelSize: 12
                            color: "#dddddd"
                            wrapMode: Text.WordWrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            visible: text !== ""
                        }

                        Image {
                            Layout.fillWidth: true
                            Layout.maximumHeight: 150
                            source: notifItem.modelData.image || ""
                            fillMode: Image.PreserveAspectFit
                            visible: source !== ""
                        }
                    }
                }
            }

            Rectangle {
                id: closeBtn
                width: 24
                height: 24
                radius: 4
                color: closeMouse.containsMouse ? "#ff4444" : "transparent"

                anchors {
                    top: parent.top
                    right: parent.right
                    margins: 12
                }

                z: 10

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
                    onClicked: {
                        console.log("Manual dismiss:", notifItem.modelData.summary);
                        notifItem.modelData.dismiss();
                    }
                }
            }
        }
    }
}
