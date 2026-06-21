import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import qs.widgets

Popup {
    popupWidth: 610
    popupHeight: targetHeight

    property real targetHeight:
        appsLength <= 8
            ? appsLength == 0 ? 50 : (appsLength * 50) + 10 + 20 + 10 + 10 + 10
            : 485

    Behavior on popupHeight {
        NumberAnimation {
            duration: 150
            easing.type: Easing.Cubic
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
     
     Connections{ 
        target: DesktopEntries.applications 
        function onRowsInserted(parent, first, last) { 
            appsLength = DesktopEntries.applications.rowCount()
         }
     }

    content: [
        FocusScope{
            anchors.left: parent.left
            focus: true
            
            Keys.onPressed: e => { 
                if (e.key === Qt.Key_Escape) {
                    open = !open
                }else if(e.key === Qt.Key_Backspace){
                    if(searchApp.length > 0){
                        searchApp = searchApp.substr(0, searchApp.length - 1)
                    }
                    launcherUpdate()
                }else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    appSelect.execute()
                    open = !open
                }else if (e.key === Qt.Key_Down) {
                    selectedIndex = Math.min(selectedIndex + 1, filterApps.length - 1)
                    appSelect = filterApps[selectedIndex]
                }
                else if (e.key === Qt.Key_Up) {
                    selectedIndex = Math.max(selectedIndex - 1, 0)
                    appSelect = filterApps[selectedIndex]
                }else{
                    searchApp += e.text
                    launcherUpdate()
                }
            }   
             
            Column{
                anchors.left: parent.left
                anchors.top: parent.top
                spacing: 10
                
                Item{
                    height: -1
                    width: -1
                }
                
                Loader{
                    source: "SearchBar.qml"
                }

                Loader{
                    anchors.horizontalCenter: parent.horizontalCenter 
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
    
    
    function launcherUpdate(): void {
        const query = searchApp.trim().toLowerCase()
        const appsList = apps.values

        if (query === "") {
            filterApps = appsList
            appSelect = filterApps[0]
            appsLength = filterApps.length
            selectedIndex = 0
            return
        }

        const tokens = query.split(/\s+/)

        function score(appName) {
            const name = appName.toLowerCase()
            let s = 0

            for (let t of tokens) {
                if (name.startsWith(t)) {
                    s += 100
                } else if (name.includes(t)) {
                    s += 50
                } else if (fuzzyMatch(name, t)) {
                    s += 10
                } else {
                    return -1 // jeden token nie pasuje → out
                }
            }
            return s
        }

        function fuzzyMatch(text, pattern) {
            let ti = 0
            let pi = 0

            while (ti < text.length && pi < pattern.length) {
                if (text[ti] === pattern[pi])
                    pi++
                ti++
            }
            
            return pi === pattern.length
        }

        let out = []

        for (let app of appsList) {
            const s = score(app.name)
            if (s >= 0) {
                out.push({ app, score: s })
            }
        }

        out.sort((a, b) => b.score - a.score)

        
        filterApps = out.map(e => e.app)
        appsLength = filterApps.length
        appSelect = filterApps[0]
        selectedIndex = 0
    }
}
