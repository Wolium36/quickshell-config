import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel

    property var devices: []

    function refreshDevices() {
        listProc.running = true;
    }
    
    // Uproszczone wywołania asynchroniczne za pomocą .exec()
    function sendPing(id) {
        actionProc.exec(["kdeconnect-cli", "-d", id, "--ping"]);
    }
    function ringDevice(id) {
        actionProc.exec(["kdeconnect-cli", "-d", id, "--ring"]);
    }
    function muteDevice(id) {
        actionProc.exec(["kdeconnect-cli", "-d", id, "--mute"]);
    }
    function lockDevice(id) {
        actionProc.exec(["kdeconnect-cli", "-d", id, "--lock"]);
    }
    function shareClipboard(id) {
        actionProc.exec(["kdeconnect-cli", "-d", id, "--share-clipboard"]);
    }
    function fetchClipboard(id) {
        // Pobiera schowek z telefonu i zapisuje do schowka systemowego komputera
        actionProc.exec(["bash", "-c", "kdeconnect-cli -d " + id + " --print-clipboard | wl-copy"]);
    }

    Item {
        width: 250 // Zwiększona szerokość, aby zmieścić wygodną siatkę przycisków
        height: mainCol.implicitHeight + 16

        Component.onCompleted: topLevel.refreshDevices()

        Timer {
            interval: 5000
            repeat: true
            running: true
            onTriggered: topLevel.refreshDevices()
        }

        QtObject {
            id: batteryFetcher
            property string currentId: ""
            function fetchBattery(deviceId) {
                currentId = deviceId;
                batteryProc.command = ["bash", "-c",
                    "charge=$(dbus-send --print-reply --dest=org.kde.kdeconnect " +
                    "/modules/kdeconnect/devices/" + deviceId + "/battery " +
                    "org.freedesktop.DBus.Properties.Get " +
                    "string:\"org.kde.kdeconnect.device.battery\" string:\"charge\" " +
                    "| grep variant | awk '{print $3}'); " +
                    "charging=$(dbus-send --print-reply --dest=org.kde.kdeconnect " +
                    "/modules/kdeconnect/devices/" + deviceId + "/battery " +
                    "org.freedesktop.DBus.Properties.Get " +
                    "string:\"org.kde.kdeconnect.device.battery\" string:\"isCharging\" " +
                    "| grep variant | awk '{print $3}'); " +
                    "echo $charge $charging"];
                batteryProc.running = true;
            }
        }

        Process {
            id: listProc
            running: false
            command: ["kdeconnect-cli", "--list-devices"]
            stdout: SplitParser {
                onRead: line => {
                    if (!line.trim()) return;
                    var match = line.match(/^-\s+(.+?):\s+(\S+)\s+on\s+(\S+)\s+via\s+(\S+)\s+\((.+)\)/);
                    if (!match) return;
                    var name = match[1].trim();
                    var id   = match[2].trim();
                    var ip   = match[3].trim();
                    var via  = match[4].trim();
                    var status = match[5].trim();
                    var reachable = status.indexOf("reachable") !== -1;
                    var paired    = status.indexOf("paired") !== -1;
                    var idx = topLevel.devices.findIndex(d => d.id === id);
                    if (idx >= 0) {
                        var copy = topLevel.devices.slice();
                        copy[idx] = Object.assign({}, copy[idx], { name, ip, via, reachable, paired });
                        topLevel.devices = copy;
                    } else {
                        topLevel.devices = topLevel.devices.concat([{
                            name, id, ip, via, reachable, paired, battery: -1, charging: false
                        }]);
                        batteryFetcher.fetchBattery(id);
                    }
                }
            }
            onExited: {
                if (topLevel.devices.length > 0)
                    batteryFetcher.fetchBattery(topLevel.devices[0].id);
            }
        }

        Process {
            id: batteryProc
            running: false
            stdout: SplitParser {
                onRead: line => {
                    var parts = line.trim().split(" ");
                    if (parts.length < 1) return;
                    var pct = parseInt(parts[0]);
                    var charging = parts[1] === "true";
                    if (isNaN(pct)) return;
                    var idx = topLevel.devices.findIndex(d => d.id === batteryFetcher.currentId);
                    if (idx >= 0) {
                        var copy = topLevel.devices.slice();
                        copy[idx] = Object.assign({}, copy[idx], { battery: pct, charging });
                        topLevel.devices = copy;
                    }
                }
            }
        }

        Process {
            id: actionProc
        }

        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 8
            }
            spacing: 2

            // ── HEADER ──
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 6
                Layout.rightMargin: 6
                Layout.bottomMargin: 4

                Text {
                    text: "KDE Connect"
                    color: Colors.foreground
                    font.pixelSize: 13
                    font.weight: 700
                    Layout.fillWidth: true
                }

                Text {
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                    text: "⟳"
                    color: refreshArea.containsMouse ? Colors.foreground : Colors.inactive
                    font.pixelSize: 14

                    MouseArea {
                        id: refreshArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: topLevel.refreshDevices()
                    }

                    Behavior on color {
                        ColorAnimation { duration: 100 }
                    }
                }
            }

            // ── NO DEVICES ──
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 36
                visible: topLevel.devices.length === 0
                Text {
                    anchors.centerIn: parent
                    text: "No devices found"
                    color: Colors.inactive
                    font.pixelSize: 13
                }
            }

            // ── DEVICES ──
            Repeater {
                model: topLevel.devices

                delegate: ColumnLayout {
                    required property var modelData

                    property string deviceId: modelData.id
                    property string deviceIp: modelData.ip

                    Layout.fillWidth: true
                    spacing: 0
                    opacity: modelData.reachable ? 1.0 : 0.45
                    Behavior on opacity {
                        NumberAnimation { duration: 300 }
                    }

                    // Device row
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36

                        Rectangle {
                            anchors.fill: parent
                            anchors.leftMargin: 2
                            anchors.rightMargin: 2
                            radius: 6
                            color: "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 8

                                Rectangle {
                                    width: 6
                                    height: 6
                                    radius: 3
                                    color: modelData.reachable ? Colors.green : Colors.inactive
                                    Layout.alignment: Qt.AlignVCenter
                                    Behavior on color {
                                        ColorAnimation { duration: 300 }
                                    }
                                }

                                Text {
                                    text: modelData.name
                                    color: Colors.foreground
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    elide: Text.ElideRight
                                }

                                KdeConnectBattery {
                                    visible: modelData.battery >= 0
                                    battery: modelData.battery
                                    charging: modelData.charging
                                    Layout.alignment: Qt.AlignVCenter
                                }
                            }
                        }
                    }

                    // IP info
                    Text {
                        Layout.leftMargin: 26
                        text: modelData.ip + " · " + modelData.via
                        color: Colors.inactive
                        font.pixelSize: 10
                        Layout.bottomMargin: 6
                    }

                    // Zmiana: Układ przycisków w siatce GridLayout (3 kolumny)
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 3
                        rowSpacing: 6
                        columnSpacing: 6
                        visible: modelData.reachable
                        Layout.leftMargin: 4
                        Layout.rightMargin: 4
                        Layout.bottomMargin: 8

                        Repeater {
                            model: ["Ping", "Ring", "Mute", "Push Clip", "Pull Clip", "Lock", "Files"]
                            
                            delegate: Rectangle {
                                required property string modelData
                                property string btnLabel: modelData

                                // Dopasowanie przycisku "Files" do pełnej szerokości ostatniego rzędu
                                Layout.fillWidth: true
                                Layout.columnSpan: btnLabel === "Files" ? 3 : 1
                                
                                height: 24
                                radius: 5
                                color: btnMa.containsMouse ? Colors.hover : "#15ffffff"
                                Behavior on color {
                                    ColorAnimation { duration: 100 }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    text: btnLabel
                                    color: Colors.foreground
                                    font.pixelSize: 10
                                    font.weight: Font.Medium
                                }

                                MouseArea {
                                    id: btnMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (btnLabel === "Ping")
                                            topLevel.sendPing(deviceId);
                                        else if (btnLabel === "Ring")
                                            topLevel.ringDevice(deviceId);
                                        else if (btnLabel === "Mute")
                                            topLevel.muteDevice(deviceId);
                                        else if (btnLabel === "Lock")
                                            topLevel.lockDevice(deviceId);
                                        else if (btnLabel === "Push Clip")
                                            topLevel.shareClipboard(deviceId);
                                        else if (btnLabel === "Pull Clip")
                                            topLevel.fetchClipboard(deviceId);
                                        else {
                                            actionProc.exec(["kdeconnect-cli", "-d", deviceId, "--share-url", "sftp://" + deviceIp]);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Item {
                        Layout.preferredHeight: 4
                    }
                }
            }

            // Dolny margines panelu
            Item {
                Layout.preferredHeight: 2
            }
        }
    }
}
