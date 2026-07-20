import Quickshell
import QtQuick
import QtQuick.Controls
import Quickshell.Bluetooth
import Quickshell.Widgets
import qs.settings

WrapperItem{
    Column{
        spacing: 10

        Text{
            text: "Devices"
            color: Colors.foreground
                            font.weight: Font.Bold
                font.pixelSize: 12
        }
        
        Repeater {
            model: bluetoothDevices

            delegate: Item {
                visible: modelData.paired ? true : false
                width: 380
                height: 20
                
                Row{
                    spacing: 5
                    
                    Rectangle{
                        anchors.bottom: parent.bottom
                        anchors.topMargin: -3
                        width: 20
                        height: 20
                        color: "#A0252525"
                        
                        radius: 100
                        
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            text: getBluetoothIcon(modelData.icon)
                            color: Colors.foreground
                            font.pixelSize: 13
                        }                    
                    }
                    
                    Text {
                        anchors.bottom: parent.bottom
                        text: modelData.name
                        color: Colors.foreground
                        font.pixelSize: 13
                    }
                }
                
                Row{
                    anchors.right: parent.right
                    spacing: 5
                    
                    Canvas{
                        anchors.verticalCenter: parent.verticalCenter
                        id: batteryRing
                        visible: modelData.battery
                        height: 16
                        width: 16
                        property real progress: modelData.battery // 0–1
                        property color ringColor: "#FFFFFF"
                        property color bgColor: "#40FFFFFF"
                        property int ringWidth: 3
                                    
                        onPaint: {
                            const ctx = getContext("2d");
                            const radius = width / 2 - ringWidth / 2;
                            const center = width / 2;
                            ctx.clearRect(0, 0, width, height);
                            // tło pierścienia
                            ctx.beginPath();
                            ctx.lineWidth = ringWidth;
                            ctx.strokeStyle = bgColor;
                            ctx.arc(center, center, radius, 0, 2 * Math.PI);
                            ctx.stroke();
                            // aktywny (kolorowy) pierścień
                            ctx.beginPath();
                            ctx.lineWidth = ringWidth;
                            ctx.lineCap = "round";
                            ctx.strokeStyle = ringColor;
                            const endAngle = progress * 2 * Math.PI - Math.PI / 2; // start od góry
                            ctx.arc(center, center, radius, -Math.PI / 2, endAngle);
                            ctx.stroke();
                        }
                        
                        onProgressChanged: requestPaint()
                        
                        Behavior on progress {
                            NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
                        }
                    }
                    
                    Rectangle{
                        id: connectButton
                        anchors.top: parent.top
                        width: modelData.connected ? 90 : 80
                        height: 20
                        radius: 5
                        color: "#A0252525"
                        
                        Text{
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.connected ? "Disconnect" : "Connect"
                            color: "white"
                            font.pixelSize: 13
                        }

                        MouseArea{
                            id: deviceButton
                            anchors.fill: parent

                        
                            onClicked: (mouse) => {
                                if(mouse.button === Qt.LeftButton){
                                    console.info(modelData.address)
                                    
                                    if(modelData.connected){
                                        modelData.disconnect()
                                    }else{
                                        modelData.connect()

                                        if(modelData.connected){
                                            connectButton.color = "#00FF00"
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
