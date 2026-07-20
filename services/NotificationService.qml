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
        // closed signal i tak posprząta popupNotifications, ale usuwamy też od razu,
        // żeby UI zareagował natychmiast, a nie dopiero po roundtripie sygnału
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

            // Jeśli to podmiana notyfikacji o tym samym id (np. update paska postępu),
            // usuń starą z popupów, żeby nie zostać z duplikatem.
            root.popupNotifications = root.popupNotifications.filter(n => n.id !== notif.id);

            // KLUCZOWE: notyfikacja może zostać zamknięta z zewnątrz (przez aplikację,
            // akcję, serwer) zanim odpali się nasz własny Timer w PopupNotification.qml.
            // Musimy posprzątać popupNotifications od razu w handlerze closed,
            // bo po jego zakończeniu obiekt notyfikacji jest niszczony i wszystkie
            // referencje do niego (w tym popup.notification) zostaną wyzerowane —
            // to właśnie dlatego popup czasem "nie chce zniknąć".
            notif.closed.connect(() => {
                root.popupNotifications = root.popupNotifications.filter(n => n !== notif);
            });

            root.popupNotifications = [...root.popupNotifications, notif];
        }
    }
}
