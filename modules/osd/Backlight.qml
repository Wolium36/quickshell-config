import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import qs.services as Services
import qs.theme

PopupWindow{
    id: backlight
    visible: backlightOsd
    
    anchor.window: osd
    
    anchor.rect.x: Screen.width / 2 - (250 / 2) 
    anchor.rect.y: 120
    
    implicitWidth: 270
    implicitHeight: 300 
    
    color: "transparent"

    property bool ready: false 

    Timer {
        id: hideOsdTimer
        interval: 1500
        repeat: false
        onTriggered: backlightOsd = false
    }

    Connections {
        target: Services.Backlight
        
        function onChangeChanged(value) {
            backlightOsd = true
            hideOsdTimer.restart()
        }
    }

    Rectangle{
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 90
        height: 50
        width: 270

        border.width: 2
        border.color: Colors.border

        radius: 5

        color: Colors.background

        Row{
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20
            
            Image{
                anchors.verticalCenter: parent.verticalCenter
                source: Services.Backlight.percentage > 0.4 ? Quickshell.shellDir + "/icons/brightness-high-fill.svg" : Quickshell.shellDir + "/icons/brightness-low-fill.svg"

                sourceSize.width: 24
                sourceSize.height: 24
            }
            
            Rectangle{
                anchors.verticalCenter: parent.verticalCenter
                width: 160
                height: 5

                color: "#B0252525"
                radius: 5

                Rectangle{
                    anchors.left: parent.left

                    width: Services.Backlight.currBrightness * 160 / Services.Backlight.maxBrightness
                    height: 5

                    radius: 5
                    
                    Behavior on width {
                        NumberAnimation {
                            duration: 100
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }

            Text{
                text: Services.Backlight.currBrightness 

                color: Colors.foreground
            }
        }
    }
}
