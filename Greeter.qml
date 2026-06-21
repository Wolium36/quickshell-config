// Greeter.qml
import Quickshell
import Quickshell.Services.Greetd
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    color: "#1e1e2e"

    // ── Stan ──
    property string currentUser: "wolium"
    property string errorMessage: ""
    property bool loading: false
    property string promptText: "Password"
    property bool echoPassword: false

    // ── Greetd sygnały ──
    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            root.promptText = message
            root.echoPassword = echoResponse
            root.loading = false
            if (!responseRequired) {
                // wiadomość informacyjna, nie wymaga odpowiedzi
                Greetd.respond("")
            } else {
                passwordField.focus = true
            }
        }

        function onAuthFailure(message) {
            root.errorMessage = message || "Authentication failed"
            root.loading = false
            passwordField.text = ""
            passwordField.focus = true
            // restart sesji
            Greetd.createSession(root.currentUser)
        }

        function onReadyToLaunch() {
            root.loading = true
            Greetd.launch(["Hyprland"])
        }

        function onError(error) {
            root.errorMessage = error
            root.loading = false
        }
    }

    Component.onCompleted: {
        Greetd.createSession(root.currentUser)
    }

    // ── UI ──
    Rectangle {
        anchors.centerIn: parent
        width: 360
        height: mainCol.implicitHeight + 48
        radius: 16
        color: "#313244"

        ColumnLayout {
            id: mainCol
            anchors.centerIn: parent
            width: 300
            spacing: 16

            // Avatar / ikona
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 72
                height: 72
                radius: 36
                color: "#45475a"

                Text {
                    anchors.centerIn: parent
                    text: root.currentUser[0].toUpperCase()
                    font.pixelSize: 32
                    font.weight: 700
                    color: "#cdd6f4"
                }
            }

            // Nazwa użytkownika
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.currentUser
                font.pixelSize: 18
                font.weight: 600
                color: "#cdd6f4"
            }

            // Pole hasła
            Rectangle {
                Layout.fillWidth: true
                height: 42
                radius: 8
                color: "#45475a"
                border.color: passwordField.activeFocus ? "#89b4fa" : "transparent"
                border.width: 2

                Behavior on border.color {
                    ColorAnimation { duration: 150 }
                }

                TextInput {
                    id: passwordField
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 12
                    echoMode: root.echoPassword ? TextInput.Normal : TextInput.Password
                    color: "#cdd6f4"
                    font.pixelSize: 14
                    clip: true

                    // placeholder
                    Text {
                        visible: passwordField.text === ""
                        text: root.promptText
                        color: "#6c7086"
                        font.pixelSize: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Keys.onReturnPressed: submitPassword()
                }
            }

            // Błąd
            Text {
                visible: root.errorMessage !== ""
                Layout.alignment: Qt.AlignHCenter
                text: root.errorMessage
                color: "#f38ba8"
                font.pixelSize: 12
            }

            // Przycisk login
            Rectangle {
                Layout.fillWidth: true
                height: 42
                radius: 8
                color: loginArea.pressed ? "#7287fd" : "#89b4fa"

                Behavior on color {
                    ColorAnimation { duration: 100 }
                }

                Text {
                    anchors.centerIn: parent
                    text: root.loading ? "..." : "Login"
                    color: "#1e1e2e"
                    font.pixelSize: 14
                    font.weight: 600
                }

                MouseArea {
                    id: loginArea
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: !root.loading
                    onClicked: submitPassword()
                }
            }
        }
    }

    function submitPassword() {
        if (root.loading) return
        root.loading = true
        root.errorMessage = ""
        Greetd.respond(passwordField.text)
        passwordField.text = ""
    }
}
