import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Io
import Quickshell.Hyprland
import qs.theme

PanelWindow {
    id: dock
    anchors.bottom: true
    property real spacing: 1
    property real calcWidth: appModel.length * 64 + (spacing * (appModel.length - 1)) + spacing + spacing + 2 + 64
    implicitWidth: calcWidth
    implicitHeight: 64
    color: "transparent"

    property var pinnedApps: []
    FileView {
        id: pinnedFile
        path: Qt.resolvedUrl("/home/wolium/.config/quickshell/modules/dock/PinnedApps.json")
        blockLoading: true
        preload: true

        JsonAdapter {
            id: jsonAdapter
            property list<string> pinned: []
        }

        onAdapterUpdated: writeAdapter()
    }



    property var appModel: {
        var countMap = {}
        for (const pinnedId of jsonAdapter.pinned) {
            if (countMap[pinnedId] === undefined) {
                countMap[pinnedId] = {
                    appId: pinnedId,
                    toplevel: null,
                    count: 0,
                    workspaces: ""
                }
            }
        }

        // 1. Aktywne okna
        for (const toplevel of ToplevelManager.toplevels.values) {
            const id = toplevel.appId

            if (countMap[id] === undefined) {
                countMap[id] = {
                    appId: id,
                    toplevel: toplevel,
                    count: 1,
                    workspaces: HyprlandWorkspace.name
                }
            } else {
                countMap[id].count += 1
            }
        }

        // 2. Dodaj pinned z JSON (nawet jeśli nie ma uruchomionego okna)

        // 3. Zamień mapę na tablicę
        var arr = []
        for (var key in countMap) {
            arr.push(countMap[key])
        }

        return arr
    }

    Rectangle{
                anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            implicitWidth: calcWidth
            implicitHeight: 64
            color: Colors.behind
            radius: 5

            border.width: 2
            border.color: "#171717"
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            implicitWidth: calcWidth
            implicitHeight: 64
            color: Colors.background
            radius: 5

            border.width: 2
            border.color: "#171717"


            Row {
                spacing: spacing
                anchors.horizontalCenter: parent.horizontalCenter

                Loader {
                    anchors.verticalCenter: parent.verticalCenter
                    source: "DockApps.qml"
                    // przekazanie modelu aplikacji do DockApps
                }

                Loader {
                    anchors.verticalCenter: parent.verticalCenter
                    source: "DockSeparator.qml"
                }

                Loader {
                    anchors.verticalCenter: parent.verticalCenter
                    source: "Trash.qml"
                }
            }

    }
    }
}
