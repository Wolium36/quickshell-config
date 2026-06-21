

   Rectangle{
                    height: 50
                    width: 50
                    color: "#20909090"
                    radius: 10

                    Text{
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:  ""
                        color: "white"
                        font.pixelSize: 16
                    }
                }

                Rectangle{
                    height: 50
                    width: 50
                    color: "#20909090"
                    radius: 10

                    Text{
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:  ""
                        color: "white"
                        font.pixelSize: 16
                    }                    MouseArea{
                        id: mouseAreaSuspend
                        anchors.fill: parent
                        hoverEnabled: true

                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                console.info("prawy")
                            }

                            if(mouse.button === Qt.LeftButton){
                                panelProc.exec(["suspend"])
                                console.info("lewy")
                            }
                        }
                    }
                }

                
                Rectangle{
                    height: 50
                    width: 50
                    color: "#20909090"
                    radius: 10

                    Text{
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.horizontalCenter: parent.horizontalCenter
                        text:  ""
                        color: "white"
                        font.pixelSize: 16
                    }

                    MouseArea{
                        id: mouseArea
                        anchors.fill: parent
                        hoverEnabled: true

                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                console.info("prawy")
                            }

                            if(mouse.button === Qt.LeftButton){
                                panelProc.exec(["hyprlock"])
                                console.info("lewy")
                            }
                        }
                    }
                }
