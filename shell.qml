import QtQuick
import Quickshell
import "./modules/bar"
import "./modules/launcher"
import "./modules/dock"
import "./modules/floatBar"
import "./modules/osd"
import "./modules/notification"
import Quickshell.Services.Greetd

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
