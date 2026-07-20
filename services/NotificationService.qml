pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property bool doNotDisturb: false
    readonly property var notifications: notificationServer.trackedNotifications.values
    property var popupNotifications: []

    function dismiss(notification) {
        notification.dismiss();
        popupNotifications = popupNotifications.filter(n => n !== notification);
    }

    function expirePopup(notification) {
        popupNotifications = popupNotifications.filter(n => n !== notification);
    }

    NotificationServer {
        id: notificationServer
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        onNotification: notif => {
            if (root.doNotDisturb) {
                notif.close(NotificationCloseReason.Dismissed);
                return;
            }
            notif.tracked = true;

            root.popupNotifications = root.popupNotifications.filter(n => n.id !== notif.id);

            notif.closed.connect(() => {
                root.popupNotifications = root.popupNotifications.filter(n => n !== notif);
            });

            root.popupNotifications = [...root.popupNotifications, notif];
        }
    }
}
