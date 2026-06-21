pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    property bool doNotDisturb: false
    readonly property var notifications: notificationServer.trackedNotifications.values

    // osobna lista tylko dla popupów
    property var popupNotifications: []

    function dismiss(notification) {
        notification.dismiss();
        // usuń z popupów
        popupNotifications = popupNotifications.filter(n => n !== notification);
    }

    function expirePopup(notification) {
        // usuń z popupów ale NIE zamykaj powiadomienia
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
            } else {
                notif.tracked = true;
                // dodaj do popupów
                root.popupNotifications = [...root.popupNotifications, notif];
            }
        }
    }
}
