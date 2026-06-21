import QtQuick 
import QtQuick.Controls
import Quickshell.Services.Greetd

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#000000cc"

    property string username: "twoj_user"

    Component.onCompleted: {
        if (Greetd.available) {
            Greetd.createSession(username)
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 16

        Text {
            text: "Login"
            color: "white"
            font.pixelSize: 26
            horizontalAlignment: Text.AlignHCenter
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Text {
            id: status
            text: {
                switch (Greetd.state) {
                case GreetdState.Authenticating: return "Authenticating..."
                case GreetdState.ReadyToLaunch: return "Logged in"
                default: return ""
                }
            }
            color: "#ffffffaa"
        }

        Rectangle {
            width: 320
            height: 52
            radius: 12
            color: "#1e1e1ecc"
            border.width: 1
            border.color: "#ffffff14"

            TextInput {
                id: password
                anchors.fill: parent
                anchors.margins: 14
                focus: true
                echoMode: TextInput.Password
                color: "white"
                font.pixelSize: 18

                onAccepted: {
                    Greetd.respond(text)
                    text = ""
                }
            }
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) {
                password.focus = true
            }
        }

        function onReadyToLaunch() {
            Greetd.launch(["Hyprland"])
        }

        function onAuthFailure(message) {
            status.text = message
        }

        function onError(error) {
            status.text = error
        }
    }
}
