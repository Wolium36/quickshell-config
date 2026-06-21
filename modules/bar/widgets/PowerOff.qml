import QtQuick
import QtQuick.Controls 
import Quickshell
import Quickshell.Io
import Quickshell.Widgets


WrapperItem{
    height: 25
    width: 150
   
    Rectangle {
        width: parent.width
        height: 25
        color: "transparent"   // domyślny kolor
        radius: 5
        
        Row {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 5
            spacing: 5
            
            Image{
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.shellDir + "/icons/reboot.svg"

                sourceSize.width: 14
                sourceSize.height: 14

            }
            Text{
                text: "Reboot"
                color: "white"
                font.pixelSize: 13
            }    
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: parent.color = "#333333"
            onExited: parent.color = "transparent"
        }
    }
}
