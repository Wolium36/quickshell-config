import Quickshell
import QtQuick
import qs.services as Services

Scope {
    Variants {
        model: Services.NotificationService.popupNotifications

        delegate: NotificationItem {}  // ← czysto, bez niczego
    }
}
