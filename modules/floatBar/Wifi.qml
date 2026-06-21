import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import qs.services as Services

WrapperItem{
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.topMargin: -3.5
  
    property string noSignal: ""
        
    Text{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        color: "white"
        
        text: Services.Wifi.wifiIcon
        font.pixelSize: 20
    }
}
