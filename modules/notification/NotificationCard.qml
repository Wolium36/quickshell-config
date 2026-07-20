import QtQuick
import QtQuick.Layouts
import qs.services as Services
import qs.settings

Item {
    id: card

    required property var modelData

    property var notification: modelData
    property string appIcon: modelData?.appIcon ?? ""
    property string appName: modelData?.appName ?? ""
    property string summary: modelData?.summary ?? ""
    property string body: modelData?.body ?? ""
    
    property int rawTimeout: modelData?.timeout ?? -1
    property int expireTimeout: (rawTimeout > 0) ? rawTimeout : 2500

    implicitWidth: 320
    implicitHeight: background.implicitHeight

    Rectangle {
        id: background
        color: Colors.behind
        border.color: Colors.borderPrimary
        border.width: 1
        radius: Config.radius
        width: 320
        implicitHeight: notifRow.implicitHeight + 16


        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            color: "transparent"
            radius: Config.radius - 1
            border.color: Colors.borderSecondary
            border.width: 1

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                color: Colors.background
                radius: Config.radius - 2

                RowLayout {
                    id: notifRow
                    anchors {
                        left: parent.left
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        margins: 10
                    }
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 45
                        Layout.preferredHeight: 45
                        radius: Config.radius
                        color: Colors.hover
                        Layout.alignment: Qt.AlignTop

                        Image {
                            id: appIconImage
                            anchors.fill: parent
                            anchors.margins: 4
                            source: card.appIcon
                            fillMode: Image.PreserveAspectFit
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: appIconImage.status !== Image.Ready
                            text: (card.appName !== "" ? card.appName[0] : "?").toUpperCase()
                            color: Colors.foreground
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: card.summary
                                color: Colors.foreground
                                font.pixelSize: 13
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: card.appName
                                color: Colors.foreground
                                font.pixelSize: 11
                            }
                        }

                        Text {
                            visible: card.body !== ""
                            text: card.body
                            color: Colors.foreground
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 24 
                        Layout.preferredHeight: 24
                        radius: 12
                        color: dismissHover.containsMouse ? Colors.foreground : "transparent"
                        Layout.alignment: Qt.AlignTop

                        Canvas {
                            id: progressRing
                            anchors.fill: parent
                            property real progress: 1.0 
                            
                            visible: card.rawTimeout !== 0 

                            onProgressChanged: requestPaint()

                            Connections {
                                target: dismissHover
                                function onContainsMouseChanged() { progressRing.requestPaint(); }
                            }

                            onPaint: {
                                var ctx = getContext("2d");
                                ctx.clearRect(0, 0, width, height);
                                
                                ctx.beginPath();
                                var startAngle = -Math.PI / 2; 
                                var endAngle = startAngle + (progress * 2 * Math.PI);
                                
                                ctx.arc(width / 2, height / 2, (width / 2) - 1.5, startAngle, endAngle);
                                
                                ctx.lineWidth = 2;
                                ctx.strokeStyle = dismissHover.containsMouse ? "#1e1e2e" : Colors.foreground;
                                ctx.stroke();
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            color: dismissHover.containsMouse ? "#1e1e2e" : Colors.foreground
                            font.pixelSize: 16
                            anchors.verticalCenterOffset: -1 
                        }

                        MouseArea {
                            id: dismissHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            
                            // Usunęliśmy stąd ręczne .pause() i .resume()

                            onClicked: {
                                if (card.notification) {
                                    Services.NotificationService.dismiss(card.notification)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    HoverHandler {
        id: cardHover
    }

    NumberAnimation {
        id: countdownAnim
        target: progressRing
        property: "progress"
        from: 1.0
        to: 0.0
        duration: card.expireTimeout
        running: card.rawTimeout !== 0
        
        // Magia dzieje się tutaj: animacja pauzuje, gdy karta lub krzyżyk są najechane
        paused: cardHover.hovered
        
        onFinished: {
            if (card.notification && progressRing.progress <= 0.01) {
                Services.NotificationService.expirePopup(card.notification)
            }
        }
    }
}
