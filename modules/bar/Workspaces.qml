import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Effects
import Quickshell.Hyprland
import qs.settings

WrapperItem {
    anchors.centerIn: parent
    height: 22

    Row {
        anchors.centerIn: parent
        spacing: 4

        Repeater {
            model: Hyprland.workspaces

            Rectangle {
                id: ws
                required property var modelData

                height: 22
                radius: 5
                color: Colors.active 

                border.width: 1
                border.color: "#30ffffff"

                property var apps: modelData.toplevels ? modelData.toplevels.values : []

                width: content.implicitWidth + (apps.length ? 3: 0)

                Row {
                    id: content
                    spacing: 4 
                    
                    Rectangle {
                        width: 21
                        height: 21
                        radius: 5
                        color: ws.modelData.active ? "#50ffffff"  : "transparent" 

                        Text {
                            anchors.centerIn: parent
                            text: ws.modelData.id
                            font.pixelSize: 13
                            font.weight: 500
                            color: Colors.foreground
                            opacity: ws.modelData.active ? 1 : 0.6
                        }
                    }

                    Row {
                        spacing: 3
                        anchors.verticalCenter: parent.verticalCenter
                        visible: ws.apps.length > 0 

                        Repeater {
                            model: ws.apps
                            
                            Item {
                                required property var modelData

                                implicitWidth: 22
                                implicitHeight: 22

                                property string appId: modelData.wayland ? modelData.wayland.appId : ""

                                function normalize(str) {
                                    return (str || "")
                                        .toLowerCase()
                                        .replace(/^com\./, "")
                                        .replace(/^org\./, "")
                                        .replace(/\.desktop$/, "")
                                        .replace(/[_\-.]/g, "");
                                }

                                function findEntry(id) {
                                    let entry = DesktopEntries.heuristicLookup(id);
                                    if (entry)
                                        return entry;

                                    const target = normalize(id);

                                    for (const app of DesktopEntries.applications.values) {
                                        if (normalize(app.id) === target)
                                            return app;

                                        if (normalize(app.icon) === target)
                                            return app;

                                        if (normalize(app.name) === target)
                                            return app;
                                    }

                                    for (const app of DesktopEntries.applications.values) {
                                        const nid = normalize(app.id);

                                        if (nid.includes(target) || target.includes(nid))
                                            return app;
                                    }

                                    return null;
                                }

                                property var entry: findEntry(appId)

                                property string iconPath: entry
                                    ? Quickshell.iconPath(entry.icon, true)
                                    : ""

                                property bool iconFound: iconPath !== ""

                                IconImage {
                                    id: icon
                                    anchors.fill: parent
                                    source: iconPath
                                    asynchronous: true
                                    mipmap: true
                                    visible: iconFound
                                }

                                MultiEffect {
                                    anchors.fill: parent
                                    source: icon
                                    brightness: 0.1  
                                }

                                Rectangle {
                                    anchors.centerIn: parent
                                    visible: !iconFound
                                    radius: 3
                                    color: "#50ffffff"
                                    width: 16
                                    height: 16

                                    Text {
                                        anchors.centerIn: parent
                                        text: entry
                                            ? entry.name.charAt(0).toUpperCase()
                                            : (appId.length ? appId.charAt(0).toUpperCase() : "?")
                                        font.pixelSize: 9
                                        font.weight: Font.DemiBold
                                        color: Colors.foreground
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
