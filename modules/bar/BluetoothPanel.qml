import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import Quickshell.Io
import Quickshell.Wayland
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel 

    property var bluetoothAdapter: Bluetooth.defaultAdapter
    property var bluetoothDevices:  bluetoothAdapter.devices

    
    property var test: {
        console.info(bluetoothAdapter.discovering)
    
    }
    
    property bool bluetoothOn: true
    
    
    function getBluetoothIcon(icon): string{
        console.info(icon)
        switch(icon){
            case "audio-headset":
                return ""
            default:
                return ""
        }
    }

    Rectangle {
        width: 400
        height: 400
        radius: 10
        color: "transparent"


    Process {
        id: bluetoothProc
    }
        Column {
            width: 380
            height: 200
            anchors.top: parent.top
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter
            
            spacing: 10
            
            Item{
                width: 380        
                height: 13
                
                Text{
                    text: "Bluetooth"

                    font.weight: 700
                    color: "white"
                    font.pixelSize: 13
                }

                Row{
                    anchors.top: parent.top
                    anchors.right: parent.right
                    spacing: 10
                    Rectangle{
                        width: 65
                        height: 19
                        radius: 999
                        color: "#A0252525"

                        Text{
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: " Scan"
                            color: "white"
                            font.pixelSize: 13
                        }
                    
                        MouseArea{
                            id: mouseAreaScan
                            anchors.fill: parent

                        
                            onClicked: (mouse) => {
                                if(mouse.button === Qt.LeftButton){
                                    console.info(bluetoothAdapter.state.toString())
                                }
                            }
                        }     
                    }
                
                    Rectangle{
                        anchors.top: parent.top
                        width: 38
                        height: 19

                        radius: 100
                        
                        color: bluetoothOn ? Colors.green : Colors.inactive

                        Rectangle{
                            id: buttonToggle
                            anchors.right: parent.right
                            width: 19
                            height: 19
                            color: "#ffffff"
                            radius: 100   
                        }
                        
                        MouseArea{
                            id: mouseArea
                            anchors.fill: parent

                            
                            onClicked: (mouse) => {
                                if(mouse.button === Qt.LeftButton){
                                    if(bluetoothOn == true){
                                        buttonToggle.anchors.right = parent.horizontalCenter
                                    }else{
                                        buttonToggle.anchors.right = parent.right
                                    }

                                    bluetoothOn = !bluetoothOn
                                }
                            }
                        } 
                    }
                }
            }
            
            Loader {
                source: "PairedDevices.qml"
            }

            Text{
                text: "Other Devices"
                color: "white"
            }

            Loader {
                source: "UnpairedDevices.qml"
            }
        }
    }
}

