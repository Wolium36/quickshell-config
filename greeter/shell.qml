import QtQuick
import Quickshell
import Quickshell.Services.Greetd

ShellRoot {
    id: root

    Loader {
        active: true
        sourceComponent: Greeter{}
    }
}
