//@ pragma UseQApplication

import Quickshell
import Quickshell.Services.Notifications
import qs.osd
import qs.popups

ShellRoot {
    id: rootShell

    property string activeOsd: ""
    property int osdVersion: 0
    property bool notificationCenterVisible: false
    property bool systemTrayPopupVisible: false
    property var notificationHistory: []

    Bar {
        systemTrayPopupVisible: rootShell.systemTrayPopupVisible

        onClockClicked: rootShell.notificationCenterVisible = !rootShell.notificationCenterVisible
        onTrayClicked: rootShell.systemTrayPopupVisible = !rootShell.systemTrayPopupVisible
    }

    VolumeOSD {
        sharedOsdState: rootShell.activeOsd
        sharedOsdVersion: rootShell.osdVersion
        onRequestShow: type => {
            rootShell.activeOsd = type;
            rootShell.osdVersion++;
        }
    }

    CapsLockOSD {
        sharedOsdState: rootShell.activeOsd
        sharedOsdVersion: rootShell.osdVersion
        onRequestShow: type => {
            rootShell.activeOsd = type;
            rootShell.osdVersion++;
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: NotificationPopup {
            required property var modelData
            screen: modelData
            onNotificationReceived: notif => {
                var temp = rootShell.notificationHistory.slice();
                temp.push({
                    id: notif.id,
                    appName: notif.appName,
                    summary: notif.summary,
                    body: notif.body,
                    icon: notif.icon,
                    desktopEntry: notif.desktopEntry,
                    actions: notif.actions,
                    urgency: notif.urgency,
                    timestamp: new Date()
                });
                rootShell.notificationHistory = temp;
            }
        }
    }

    Variants {
        model: [Quickshell.screens[0]]
        delegate: NotificationCenter {
            required property var modelData
            screen: modelData
            visible: rootShell.notificationCenterVisible
            history: rootShell.notificationHistory
            onCloseRequested: {
                rootShell.notificationCenterVisible = false;
            }
            onClearAllRequested: {
                rootShell.notificationHistory = [];
            }
        }
    }

    Variants {
        model: [Quickshell.screens[0]]
        delegate: SystemTrayPopup {
            required property var modelData
            screen: modelData
            visible: rootShell.systemTrayPopupVisible
            onCloseRequested: {
                rootShell.systemTrayPopupVisible = false;
            }
        }
    }
}
