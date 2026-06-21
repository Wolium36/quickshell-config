import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import Quickshell.Io
import Quickshell.Wayland

WrapperItem{
    anchors.top: parent.top
    anchors.horizontalCenter: parent.horizontalCenter
            
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
    
    Text{
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(clock.date, "ddd dd MMM hh:mm")
        font.pixelSize: 13
        color: "#ffffff"
    }
}
