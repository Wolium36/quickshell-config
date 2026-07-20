import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import qs.widgets
import qs.settings

Popup {
    id: popupRoot

    popupWidth: 700
    popupHeight: targetHeight

    property real targetHeight:
        appsLength <= 10
            ? (appsLength == 0 ? 70 : (appsLength * 39) + 74) - (56 - 30) + 5
            : 390 + 74 - (56 - 30) + 8

    Behavior on popupHeight {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    property string searchApp: ""
    property var appSelect: ""

    property var apps: DesktopEntries.applications
    property real appsLength: 0
    property real selectedIndex: 0
    property var filterApps: apps

    Component.onCompleted: {
        appsLength = DesktopEntries.applications.rowCount()
    }

    Connections {
        target: DesktopEntries.applications

        function onRowsInserted(parent, first, last) {
            appsLength = DesktopEntries.applications.rowCount()
        }
    }

    content: [
        FocusScope {

            anchors.fill: parent
            focus: true

            Keys.onPressed: e => {

                if (e.key === Qt.Key_Escape) {
                    open = false
                }

                else if (e.key === Qt.Key_Backspace) {

                    if (searchApp.length > 0)
                        searchApp = searchApp.slice(0, -1)

                    launcherUpdate()
                }

                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {

                    if (appSelect)
                        appSelect.execute()

                    open = false
                }

                else if (e.key === Qt.Key_Down) {

                    selectedIndex = Math.min(
                        selectedIndex + 1,
                        filterApps.length - 1
                    )

                    appSelect = filterApps[selectedIndex]
                }

                else if (e.key === Qt.Key_Up) {

                    selectedIndex = Math.max(
                        selectedIndex - 1,
                        0
                    )

                    appSelect = filterApps[selectedIndex]
                }

                else if (e.text.length > 0) {

                    searchApp += e.text
                    launcherUpdate()
                }
            }

            Column {

                anchors.fill: parent

                anchors.margins: 10

                spacing: 6

                Loader {
                    source: "SearchBar.qml"
                }

                Loader {
                    id: appDrawerLoader

                    source: "AppDrawer.qml"
                }
            }
        }
    ]

    IpcHandler {
        target: "launcher"

        function toggle(): void {

            open = !open

            searchApp = ""
            selectedIndex = 0

            launcherUpdate()
        }
    }

    Binding {

        target: appDrawerLoader.item

        property: "highlightedIndex"

        value: selectedIndex

        when: appDrawerLoader.status === Loader.Ready
    }

    function launcherUpdate() {

        const query = searchApp.trim().toLowerCase()
        const appsList = apps.values

        if (query === "") {

            filterApps = appsList
            appsLength = filterApps.length

            selectedIndex = 0
            appSelect = filterApps[0]

            return
        }

        const tokens = query.split(/\s+/)

        function fuzzy(text, pattern) {

            let ti = 0
            let pi = 0

            while (ti < text.length && pi < pattern.length) {

                if (text[ti] === pattern[pi])
                    pi++

                ti++
            }

            return pi === pattern.length
        }

        function score(name) {

            name = name.toLowerCase()

            let s = 0

            for (let t of tokens) {

                if (name.startsWith(t))
                    s += 100

                else if (name.includes(t))
                    s += 50

                else if (fuzzy(name, t))
                    s += 10

                else
                    return -1
            }

            return s
        }

        let out = []

        for (let app of appsList) {

            const s = score(app.name)

            if (s >= 0)
                out.push({
                    app,
                    score: s
                })
        }

        out.sort((a, b) => b.score - a.score)

        filterApps = out.map(x => x.app)
        appsLength = filterApps.length

        selectedIndex = 0
        appSelect = filterApps[0]
    }
}
