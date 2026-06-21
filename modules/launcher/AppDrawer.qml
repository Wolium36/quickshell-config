import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets
import qs.theme

ScrollView {
    anchors.right: parent.right
    width: 580
    height: appsLength <= 8 ? (appsLength * 50) + 5 : 420

    Behavior on height {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 580

        Repeater {
            anchors.horizontalCenter: parent.horizontalCenter
            model: filterApps
            height: 50
            width: 580

            delegate: Rectangle {
                width: 580
                height: 50
                color: modelData.name == appSelect.name ? "#20ffffff" : "transparent"
                radius: 5

                anchors.horizontalCenter: parent.horizontalCenter
                property var desktopEntry: DesktopEntries.heuristicLookup(modelData.appId)

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 15

Item {
    anchors.verticalCenter: parent.verticalCenter
    width: 30
    height: 30

    // sprawdź czy ikona istnieje
    property string checkedIcon: Quickshell.iconPath(modelData.icon, true)  // ← check=true

    Image {
        id: appIcon
        anchors.fill: parent
        source: parent.checkedIcon
        visible: parent.checkedIcon !== ""
        fillMode: Image.PreserveAspectFit
    }

    Rectangle {
        anchors.fill: parent
        visible: parent.checkedIcon === ""
        radius: 6
        color: Colors.hover

        Text {
            anchors.centerIn: parent
            text: modelData.name.charAt(0).toUpperCase()
            color: Colors.foreground
            font.pixelSize: 16
            font.weight: Font.Bold
        }
    }
}
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#fff"
                        text: modelData.name.charAt(0).toUpperCase() + modelData.name.slice(1)
                        font.pixelSize: 14
                    }
                }
            }
        }
    }
}
