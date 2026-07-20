import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Controls 
import qs.widgets
import qs.settings

CustomPopup{
    id: topLevel
    
    Text{
        text: {
            var t = UPower.displayDevice.timeToEmpty;
            if (t <= 0) return "time left: --";

            var hours = Math.floor(t / 3600);
            var minutes = Math.floor((t % 3600) / 60);

            "Time Left: " + hours + "h " + minutes + "m"
        }
        color: Colors.foreground        
        font.pixelSize: 11
    }
}
