import QtQuick
import Quickshell
import "./modules/bar"
import "./modules/launcher"
import "./modules/notification"

ShellRoot {
    id: root

    Loader {
        active: true
        sourceComponent: 
            Bar {}
            NotificationPopup {}
            Launcher {}
    }
}
