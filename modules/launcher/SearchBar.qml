import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Widgets

Item {
    id: search
    height: 30
    width: 600
    
    Row{
        anchors.verticalCenter: parent.verticalCenter
        
        Rectangle{
            width: 40
            height: 20
            color: "transparent"

            Image{
                id: icon
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                source: Quickshell.shellDir + "/icons/search.svg"

                sourceSize.width: 24
                sourceSize.height: 24

                opacity: 0.5
            }            
        }
            
        Text{
            anchors.verticalCenter: parent.verticalCenter
            color: "white"
            text: searchApp == "" ? "Search Applications" : searchApp
            font.pixelSize: 14
            opacity: searchApp == "" ? 0.5 : 1
        }
    }  
}
