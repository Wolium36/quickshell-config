import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import QtQuick
import Quickshell.Io
import QtQuick.Effects
import qs.settings

Rectangle {
    id: root
    height: 23
    width: 35
    radius: 5
    color: mouse.panel ? Colors.active : "transparent"
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenter: parent.horizontalCenter

    readonly property MprisPlayer player: {
        var players = Mpris.players.values;
        for (var i = 0; i < players.length; i++)
            if (players[i].isPlaying)
                return players[i];
        return players.length > 0 ? players[0] : null;
    }

    Image {
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        source: Quickshell.shellDir + "/icons/music.svg"
        
        sourceSize.width: 20
        sourceSize.height: 20

        opacity: root.player ? 1.0 : 0.4
            Behavior on opacity {
                NumberAnimation {
                    duration: 200
                }
        }
        
        MouseArea {
            id: mouse
            anchors.fill: parent
            
            property bool panel: false
            hoverEnabled: true
            onClicked: panel = !panel

            cursorShape: Qt.PointingHandCursor

            MediaPanel {
                id: mediaPanel
                hoverTarget: mouse
                panelVisible: mouse.panel
            }
        }
    }
}
