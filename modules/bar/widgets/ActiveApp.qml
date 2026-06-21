import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

WrapperItem {
    property string activeWindow: ""
    property string windowName: ""

    // Funkcja aktualizująca aktywne okno
    function updateActiveWindow() {
        const active = ToplevelManager.activeToplevel;
        if (active && active.appId) {
            activeWindow = active.appId;
            const entry = DesktopEntries.heuristicLookup(activeWindow);
            windowName = entry ? entry.name : "";
            if (windowName == "Quickshell") {
                windowName = active.title;
            }
        } else {
            activeWindow = "";
            windowName = "";
        }
    }

    // Nasłuchiwanie zmiany aktywnego okna
    Connections {
        target: ToplevelManager
        function onActiveToplevelChanged() {
            updateActiveWindow();
        }
    }

    // Nasłuchiwanie zamknięcia okien
    Connections {
        target: ToplevelManager.toplevels
        function onRowsRemoved(parent, first, last) {
            updateActiveWindow();
        }
    }

    // Nasłuchiwanie zmiany workspace
    Connections {
        target: Hyprland

        function onFocusedWorkspaceChanged() {
            if (Hyprland.focusedWorkspace.toplevels.values.length == 0) {
                activeWindow = "";
                windowName = "";
            } else {
                updateActiveWindow();
            }
        }
    }

    Text {
        anchors.top: parent.top
        text: windowName.length > 0 ? windowName.charAt(0).toUpperCase() + windowName.slice(1) : ""

        font.pixelSize: 13
        font.weight: 500
        color: "#ffffff"
    }
}
