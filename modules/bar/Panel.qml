import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.services as Services
import qs.theme

CustomPanel {
    id: topLevel

    // Stan urządzeń i systemu przeniesiony na poziom topLevel
    property bool bluetoothOn: false
    property bool nightLight: false
    property string currentSong: "Brak mediów"
    property string currentArtist: ""
    property bool isPlaying: false

    Item {
        width: 300 
        height: mainCol.implicitHeight + 16

        Component.onCompleted: {
            btMonitorProc.running = true
            mprisUpdateProc.running = true
        }

        // Ulepszony monitor Bluetooth - nasłuchuje zmian w czasie rzeczywistym
        Process {
            id: btMonitorProc
            command: ["bash", "-c", "bluetoothctl power | while read -r line; do bluetoothctl show | grep -q 'Powered: yes' && echo 'on' || echo 'off'; done"]
            stdout: SplitParser {
                onRead: line => { 
                    topLevel.bluetoothOn = (line.trim() === "on")
                }
            }
        }

        // Ciągły nasłuch odtwarzacza (MPRIS)
        Process {
            id: mprisUpdateProc
            command: ["playerctl", "metadata", "--format", "{{status}}||{{title}}||{{artist}}", "-F"]
            stdout: SplitParser {
                onRead: line => {
                    var parts = line.split("||")
                    if (parts.length >= 3) {
                        topLevel.isPlaying = parts[0].trim() === "Playing"
                        topLevel.currentSong = parts[1].trim() || "Nieznany utwór"
                        topLevel.currentArtist = parts[2].trim() || "Nieznany wykonawca"
                    } else {
                        topLevel.isPlaying = false
                        topLevel.currentSong = "Brak mediów"
                        topLevel.currentArtist = ""
                    }
                }
            }
        }

        // ── GŁÓWNY UKŁAD PANELU ──
        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 8
            }
            spacing: 8

            // ── SEKCJA TOGGLI ──
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 6
                columnSpacing: 6

                ToggleBtn {
                    label: "Network"
                    icon: Services.Wifi.icon ? Services.Wifi.icon.split('/').pop() : "network.svg"
                    active: Services.Wifi.wifiEnabled
                    onToggled: Services.Wifi.toggleWifi()
                }

                ToggleBtn {
                    label: "Bluetooth"
                    icon: "bluetooth.svg"
                    active: topLevel.bluetoothOn
                    onToggled: {
                        var targetState = !topLevel.bluetoothOn
                        Quickshell.execDetached(["bluetoothctl", "power", targetState ? "on" : "off"])
                        topLevel.bluetoothOn = targetState
                    }
                }

                ToggleBtn {
                    label: "Do Not Disturb"
                    icon: "notification.svg"
                    active: Services.NotificationService.doNotDisturb
                    onToggled: Services.NotificationService.doNotDisturb = !Services.NotificationService.doNotDisturb
                }

                ToggleBtn {
                    label: "Night Light"
                    icon: "moon.svg"
                    active: topLevel.nightLight
                    onToggled: {
                        topLevel.nightLight = !topLevel.nightLight
                        if (topLevel.nightLight) {
                            Quickshell.execDetached(["hyprshade", "on", "blue-light-filter"])
                        } else {
                            Quickshell.execDetached(["hyprshade", "off"])
                        }
                    }
                }
            }

            // ── ODTWARZACZ MEDIÓW (MPRIS) ──
            Rectangle {
                Layout.fillWidth: true
                height: 56
                radius: 6
                color: Colors.hover
                opacity: topLevel.currentSong === "Brak mediów" ? 0.6 : 1.0
                Behavior on opacity { NumberAnimation { duration: 200 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1
                        
                        Text {
                            text: topLevel.currentSong
                            color: Colors.foreground
                            font.pixelSize: 11
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true // Wymusza elidowanie tekstu zamiast rozpychania layoutu
                        }
                        Text {
                            text: topLevel.currentArtist
                            color: Colors.inactive
                            font.pixelSize: 9
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            visible: topLevel.currentArtist !== ""
                        }
                    }

                    RowLayout {
                        spacing: 4
                        // Poprawiono ikonę poprzedniego utworu ze skopiowanego play na strzałkę/skip
                        IconButton { icon: "arrow-left.svg"; onClicked: Quickshell.execDetached(["playerctl", "previous"]) }
                        IconButton { 
                            icon: topLevel.isPlaying ? "pause.svg" : "play-fill.svg"
                            onClicked: Quickshell.execDetached(["playerctl", "play-pause"]) 
                        }
                        IconButton { icon: "arrow-right.svg"; onClicked: Quickshell.execDetached(["playerctl", "next"]) }
                    }
                }
            }

            // ── SEPARATOR ──
            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.border; Layout.topMargin: 2; Layout.bottomMargin: 2 }

            // ── SULWAKI (VOLUME & BRIGHTNESS) ──
            SliderRow {
                icon: Services.AudioService.muted ? "volume-mute-fill.svg" :
                      Services.AudioService.volume < 0.33 ? "volume-1-fill.svg" :
                      Services.AudioService.volume < 0.66 ? "volume-2-fill.svg" : "volume-3-fill.svg"
                value: Services.AudioService.muted ? 0 : Services.AudioService.volume
                onIconClicked: Services.AudioService.toggleMute()
                onMoved: v => Services.AudioService.setVolume(v)
                onScrolled: delta => Services.AudioService.changeVolume(delta > 0 ? 0.02 : -0.02)
            }

            SliderRow {
                icon: "brightness-high-fill.svg"
                value: Services.Backlight.percentage
                // Wykorzystanie execDetached zapobiega blokowaniu i gubieniu kroków suwaka
                onMoved: v => {
                    Quickshell.execDetached(["brightnessctl", "set", Math.round(v * 100) + "%"])
                    Services.Backlight.currBrightness = v * Services.Backlight.maxBrightness
                }
                onScrolled: delta => {
                    var cmd = delta > 0 ? "2%+" : "2%-"
                    Quickshell.execDetached(["brightnessctl", "set", cmd])
                }
            }

            // ── SEPARATOR ──
            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.border; Layout.topMargin: 2; Layout.bottomMargin: 2 }

            // ── MONITOR ZASOBÓW (CPU & RAM) ──
            ColumnLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4; Layout.rightMargin: 4
                spacing: 6

                StatBar { label: "CPU"; value: Services.SystemUsage.cpuPerc }
                StatBar { label: "RAM"; value: Services.SystemUsage.memPerc }
            }

            // ── SEPARATOR ──
            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.border; Layout.topMargin: 2; Layout.bottomMargin: 2 }

            // ── DODATKOWE NARZĘDZIA (SCREENSHOT) ──
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 2; Layout.rightMargin: 2

                Rectangle {
                    Layout.fillWidth: true // Rozciągamy narzędzie na pełną szerokość lub dopasowujemy
                    height: 32
                    radius: 5    
                    color: screenshotMa.containsMouse ? Colors.hover : Colors.secondary
                    Behavior on color { ColorAnimation { duration: 100 } }
                    
                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Image { 
                            source: Quickshell.shellDir + "/icons/camera.svg"
                            sourceSize: Qt.size(14, 14)
                            opacity: screenshotMa.containsMouse ? 1.0 : 0.7 
                        }
                        Text { 
                            text: "Zrzut ekranu" 
                            color: Colors.foreground 
                            font.pixelSize: 10 
                            font.weight: Font.Medium
                        }
                    }
                    MouseArea {
                        id: screenshotMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Quickshell.execDetached(["hyprshot", "-m", "region"])
                    }
                }
            }

            // ── SEPARATOR ──
            Rectangle { Layout.fillWidth: true; height: 1; color: Colors.border; Layout.topMargin: 2; Layout.bottomMargin: 2 }

            // ── PRZYCISKI ZASILANIA ──
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 2; Layout.rightMargin: 2
                spacing: 4

                PowerBtn { label: "Lock";     icon: "lock-fill.svg";     onAction: Quickshell.execDetached(["hyprlock"]) }
                PowerBtn { label: "Suspend";  icon: "moon.svg";          onAction: Quickshell.execDetached(["systemctl", "suspend"]) }
                PowerBtn { label: "Logout";   icon: "box-arrow-right.svg"; onAction: Quickshell.execDetached(["hyprctl", "dispatch", "exit"]) }
                PowerBtn { label: "Reboot";   icon: "reboot.svg";        onAction: Quickshell.execDetached(["systemctl", "reboot"]) }
                PowerBtn { label: "Power Off"; icon: "power.svg";         onAction: Quickshell.execDetached(["systemctl", "poweroff"]) }
            }
        }
    }

    // ── KOMPONENT: Toggle Button ──
    component ToggleBtn: Rectangle {
        property string label: ""
        property string icon: ""
        property bool active: false
        signal toggled()

        Layout.fillWidth: true
        height: 48
        radius: 6
        color: active ? "#25ffffff" : Colors.hover
        Behavior on color { ColorAnimation { duration: 120 } }

        ColumnLayout {
            anchors { left: parent.left; bottom: parent.bottom; margins: 8 }
            spacing: 2

            Image {
                source: Quickshell.shellDir + "/icons/" + icon
                sourceSize: Qt.size(14, 14)
                opacity: active ? 1.0 : 0.5
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }

            Text {
                text: label
                color: active ? Colors.foreground : Colors.inactive
                font.pixelSize: 10
                font.weight: active ? Font.Medium : Font.Normal
                Behavior on color { ColorAnimation { duration: 120 } }
            }
        }

        Rectangle {
            anchors { top: parent.top; right: parent.right; margins: 6 }
            width: 5; height: 5; radius: 2.5
            color: active ? Colors.green : Colors.active
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: toggled() }
    }

    // ── KOMPONENT: Przycisk ikonowy (dla odtwarzacza) ──
    component IconButton: Rectangle {
        property string icon: ""
        signal clicked()
        
        Layout.preferredWidth: 26
        Layout.preferredHeight: 26
        radius: 5
        color: ma.containsMouse ? "#15ffffff" : "transparent"
        Behavior on color { ColorAnimation { duration: 100 } }
        
        Image {
            anchors.centerIn: parent
            source: Quickshell.shellDir + "/icons/" + icon
            sourceSize: Qt.size(14, 14)
            opacity: ma.containsMouse ? 1.0 : 0.7
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: clicked() }
    }

    // ── KOMPONENT: Pasek statystyk (CPU/RAM) ──
    component StatBar: RowLayout {
        property string label: ""
        property real value: 0.0
        spacing: 8
        
        Text { text: label; color: Colors.inactive; font.pixelSize: 10; font.weight: Font.Bold; Layout.preferredWidth: 30 }
        
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 6
            Rectangle { width: parent.width; height: parent.height; color: "#15ffffff"; radius: 3 }
            Rectangle { 
                width: parent.width * Math.min(1.0, Math.max(0.0, value))
                height: parent.height
                color: value > 0.85 ? Colors.red : (value > 0.6 ? Colors.orange : Colors.foreground)
                radius: 3 
                Behavior on width { NumberAnimation { duration: 200 } }
            }
        }
        Text { text: Math.round(value * 100) + "%"; color: Colors.foreground; font.pixelSize: 10; Layout.preferredWidth: 35; horizontalAlignment: Text.AlignRight }
    }

    // ── KOMPONENT: Slider Row ──
    component SliderRow: RowLayout {
        property string icon: ""
        property real value: 0
        signal iconClicked()
        signal moved(real v)
        signal scrolled(real delta)

        Layout.fillWidth: true
        Layout.leftMargin: 4; Layout.rightMargin: 4
        spacing: 8

        Image {
            source: Quickshell.shellDir + "/icons/" + icon
            sourceSize: Qt.size(14, 14)
            opacity: sliderMa.containsMouse ? 1.0 : 0.7
            Behavior on opacity { NumberAnimation { duration: 100 } }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: iconClicked() }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 20

            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 3; radius: 2; color: "#20ffffff" }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width * value
                height: 3; radius: 2; color: Colors.foreground
                Behavior on width { NumberAnimation { duration: 80 } }
            }
            Rectangle {
                x: (parent.width - width) * value
                anchors.verticalCenter: parent.verticalCenter
                width: 8; height: 8; radius: 4; color: Colors.foreground
                visible: sliderMa.containsMouse || parent.parent.activeFocus
                Behavior on x { NumberAnimation { duration: 80 } }
            }
            MouseArea {
                id: sliderMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => moved(Math.max(0, Math.min(1, mouse.x / width)))
                onPositionChanged: mouse => { if (pressed) moved(Math.max(0, Math.min(1, mouse.x / width))) }
                onWheel: wheel => scrolled(wheel.angleDelta.y)
            }
        }

        Text { text: Math.round(value * 100) + "%"; color: Colors.inactive; font.pixelSize: 10; Layout.preferredWidth: 30; horizontalAlignment: Text.AlignRight }
    }

    // ── KOMPONENT: Power Button ──
    component PowerBtn: Item {
        property string label: ""
        property string icon: ""
        signal action()

        Layout.fillWidth: true
        height: 48

        Rectangle {
            anchors.fill: parent
            radius: 6
            color: btnMa.containsMouse ? Colors.hover : Colors.secondary
            opacity: btnMa.containsMouse ? 1.0 : 0.7
            Behavior on color   { ColorAnimation  { duration: 100 } }
            Behavior on opacity { NumberAnimation { duration: 100 } }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 4

                Image {
                    Layout.alignment: Qt.AlignHCenter
                    source: Quickshell.shellDir + "/icons/" + icon
                    sourceSize: Qt.size(14, 14)
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: label
                    color: Colors.foreground
                    font.pixelSize: 9
                    font.weight: Font.Medium
                }
            }

            MouseArea { id: btnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: action() }
        }
    }
}
