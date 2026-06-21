import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Hyprland

WrapperItem {
    id: root
    height: 14
    property var workspaceList: []

    width: workspaceList.length * 10 + 8

    function rebuildWorkspaces() {
        const existing = Hyprland.workspaces.values
        let maxId = 0

        // znajdź najwyższy numer workspace
        for (let ws of existing) {
            if (ws.id > maxId)
                maxId = ws.id
        }

        let out = []

        // generuj 1..maxId
        for (let i = 1; i <= maxId; i++) {
            const real = existing.find(w => w.id === i)
            if (real) {
                out.push({
                    id: i,
                    active: real.active,
                    exists: true
                })
            } else {
                out.push({
                    id: i,
                    active: false,
                    exists: false
                })
            }
        }

        workspaceList = out
    }

    Component.onCompleted: rebuildWorkspaces()
    
    Connections {
        target: Hyprland.workspaces
        function onRowsInserted() { rebuildWorkspaces() }
        function onRowsRemoved()  { rebuildWorkspaces() }
        function onDataChanged()  { rebuildWorkspaces() }
        function onModelReset()   { rebuildWorkspaces() }
    }

    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged()   { rebuildWorkspaces() }
    }

    Rectangle {
        anchors.centerIn: parent
        height: 20
        radius: 10
        color: "transparent"
        border.width: 1
        border.color: "#ffffff"

        Row {
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: workspaceList

                Rectangle {
                    width: 8
                    height: 8
                    radius: 10

                    color: modelData.active
                        ? "#ffffff"
                        : "transparent"

                    border.width: 1
                    border.color: modelData.exists ? "#ffffff" : "#8d8d8d"
                }
            }
        }
    }
}

