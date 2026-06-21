import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls
import Quickshell.Widgets
import Quickshell.Io
import Qt.labs.folderlistmodel

WrapperItem {
    id: root
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: parent.left

    Row {
        spacing: 1
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: appModel

            delegate: Rectangle {
                id: buttonWrapper

                property string iconPath: ""

                property bool isVisiblate: false
                property string activeColor: "#40000000"
                property string inactiveColor: "#00ffffff"
                property bool isActive: {
                    return ToplevelManager.activeToplevel && ToplevelManager.activeToplevel.appId === modelData.appId;
                }
                property bool isHovered: false
                property string currColor: isActive || isHovered ? activeColor : inactiveColor
                property string thisAppId: modelData.appId
                property var desktopEntry: DesktopEntries.heuristicLookup(modelData.appId)

                Connections {
                    target: ToplevelManager
                    function onActiveToplevelChanged() {
                        isActive = ToplevelManager.activeToplevel && ToplevelManager.activeToplevel.appId === modelData.appId;
                    }
                }

                width: 64
                height: 64
                color: "#00ffffff"

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.horizontalCenter: parent.horizontalCenter

                    width: 60
                    height: 60
                    color: "#00aaaaaa"

                    Image {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: Quickshell.iconPath(desktopEntry.icon, "image-missing")
                        width: 42
                        height: 42
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true

                        onEntered: isHovered = true
                        onExited: isHovered = false

                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) {
                                console.info("prawy");
                                isVisiblate: true;
                            }

                            if (mouse.button === Qt.LeftButton) {
                                if (modelData.count == 0) {
                                    console.info("exe");
                                    desktopEntry.execute();
                                    return;
                                }
                                console.info(desktopEntry.id);
                                modelData.toplevel.activate();
                            }
                        }
                    }

                    Loader {
                        id: contextLoader
                        active: true
                        visible: false
                        source: "DockMenu.qml"
                        onLoaded: {
                            item.appId = thisAppId;
                            item.visible = isVisiblate;
                        }
                    }
                }

                Rectangle {
                    anchors {
                        bottom: parent.bottom
                        horizontalCenter: parent.horizontalCenter
                        bottomMargin: 0
                    }

                    width: modelData.count > 0 ? 5 : 0
                    height: modelData.count > 0 ? 5 : 0
                    radius: 10
                    color: "#FAF9F6"
                }
            }
        }
    }
}
