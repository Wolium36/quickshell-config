import qs.widgets

import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower

import QtQuick
import QtQuick.Controls 

CustomPopup{
    id: topLevel
    
    Text{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        
        color: "#FFFFFF"
                    
        text: {
            var t = UPower.displayDevice.timeToEmpty;
            if (t <= 0) return "time left: --";

            var hours = Math.floor(t / 3600);
            var minutes = Math.floor((t % 3600) / 60);

            "Time Left: " + hours + "h " + minutes + "m"
        }
    }
}
