import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell
import QtQuick.Controls 
import Quickshell.Widgets
import qs.widgets
import qs.services as Services

CustomPanel{
    id: topLevel

    property real panelWidth: 530
    property real panelHeight: 230
    
    Item{
        id: panelRect
        width: panelWidth
        height: panelHeight
        
        Row{
            width: panelWidth - 20
            height: panelHeight - 20

                    
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
    
            Column{
                spacing: 10

                Row{
                    spacing: 10
                    
                    Rectangle{
                        width: 260
                        height: 60
                        radius: 5

                        color:"#ff070707"
                        border.width: 2
                        border.color: "#ff171717"

                        Column{
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            Text{
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Battery"
                                color:"white"
                                font.pixelSize: 14
                            }

                            Text{
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Time Left: 1:07"
                                color:"white"
                            }
                        }
                        
                    }

                    

                    Rectangle{
                        width: 115
                        height: 60
                        radius: 5

                        Row{
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.verticalCenter: parent.verticalCenter
                            Text{
                                text: Services.Wifi.wifiIcon
                                font.pixelSize: 24
                            }

                            Column{
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1

                                Text{
                                    text: "XDD"
                                }

                                Text{
                                    text: "XDD"
                                }
                            }
                        }
                        
                    }

                    Rectangle{
                        width: 115
                        height: 60
                        radius: 5
                    }
                }

                Row{
                    spacing: 10
                    
                    Rectangle{
                        width: 80
                        height: 60
                        radius: 5

                        Text{
                            text: "Power Saver"
                        }
                    }

                    Rectangle{
                        width: 80
                        height: 60
                        radius: 5

                        Text{
                            text: "Balanced"
                        }
                    }

                    Rectangle{
                        width: 80
                        height: 60
                        radius: 5

                        Text{
                            text: "Performance"
                        }
                    }
                }

                Item{
                    width: 250
                    height: 30
                
                    Rectangle{
                        anchors.verticalCenter: parent.verticalCenter
                        width: 250
                        height: 10
                        radius: 5
                        color: "#202020"
                    }
                    
                    Rectangle{
                        width: 220
                        height: 30
                        radius: 5
                        color: "#FFFFFF"
                    }
                }

                Item{
                    width: 250
                    height: 30
                
                    Rectangle{
                        anchors.verticalCenter: parent.verticalCenter
                        width: 250
                        height: 10
                        radius: 5
                        color: "#202020"
                    }
                    
                    Rectangle{
                        width: 220
                        height: 30
                        radius: 5
                        color: "#FFFFFF"
                    }
                }
            }
        }
    }
}
