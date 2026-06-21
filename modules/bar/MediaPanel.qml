import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel

    readonly property MprisPlayer player: {
        var players = Mpris.players.values;
        for (var i = 0; i < players.length; i++) {
            if (players[i].isPlaying)
                return players[i];
        }
        return players.length > 0 ? players[0] : null;
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool isPlaying: hasPlayer && player.isPlaying

    Item {
        id: root
        width: 340
        height: mainCol.implicitHeight

        // Właściwość niezbędna do poprawnego działania odświeżania czasu i suwaka
        property int progressTicker: 0

        function formatTime(secs) {
            if (!secs || isNaN(secs) || secs < 0)
                return "0:00";
            var s = Math.floor(secs) % 60;
            var m = Math.floor(secs / 60) % 60;
            var h = Math.floor(secs / 3600);
            if (h > 0)
                return h + ":" + (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
            return m + ":" + (s < 10 ? "0" : "") + s;
        }

        // Ticker pozycji utworu
        Timer {
            interval: 1000
            repeat: true
            running: topLevel.isPlaying
            onTriggered: {
                if (topLevel.player) {
                    topLevel.player.positionChanged();
                    root.progressTicker++;
                }
            }
        }

        // Animacja wejścia panelu
        property real intro: 0
        NumberAnimation on intro {
            from: 0
            to: 1
            duration: 280
            easing.type: Easing.OutCubic
            running: true
        }

        opacity: intro
        transform: Translate {
            y: (1 - root.intro)
        }

        ColumnLayout {
            id: mainCol
            anchors.fill: parent
            spacing: 12

            // ── NAGŁÓWEK Z ZIELONĄ KROPKĄ AKTYWNOŚCI ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                visible: topLevel.hasPlayer

                Rectangle {
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Colors.green || "#34c759"
                    opacity: topLevel.isPlaying ? 1.0 : 0.4
                    Layout.alignment: Qt.AlignVCenter
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                }

                Text {
                    text: topLevel.player ? (topLevel.player.identity || "Media Player") : "Media"
                    color: Colors.inactive || "#888888"
                    font.weight: Font.Bold
                    font.pixelSize: 11
                    Layout.fillWidth: true
                }
            }

            // ── SEKCJA GŁÓWNA: Okładka i informacje ──
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                // Zaokrąglona okładka albumu
                Rectangle {
                    width: 54
                    height: 54
                    radius: 8
                    color: Colors.hover || Qt.rgba(1, 1, 1, 0.06)
                    Layout.alignment: Qt.AlignVCenter

                    Image {
                        id: artImg
                        anchors.fill: parent
                        source: (topLevel.hasPlayer && topLevel.player.trackArtUrl) ? topLevel.player.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        visible: false
                    }

                    Rectangle {
                        id: artMask
                        anchors.fill: parent
                        radius: 8
                        visible: false
                        layer.enabled: true
                    }

                    MultiEffect {
                        anchors.fill: parent
                        source: artImg
                        maskEnabled: true
                        maskSource: artMask
                        opacity: artImg.status === Image.Ready ? 1.0 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 300 } }
                    }

                    // Ikona aplikacji w razie braku okładki
                    Image {
                        id: appIcon
                        anchors.fill: parent
                        anchors.margins: 10
                        visible: artImg.status !== Image.Ready && status === Image.Ready
                        source: {
                            if (!topLevel.hasPlayer) return ""
                            var identity = topLevel.player.identity || ""
                            var entry = DesktopEntries.heuristicLookup(identity)
                            if (entry && entry.icon) return "image://icon/" + entry.icon
                            return ""
                        }
                        fillMode: Image.PreserveAspectFit
                    }

                    // Domyślna nutka
                    Text {
                        anchors.centerIn: parent
                        visible: artImg.status !== Image.Ready && appIcon.status !== Image.Ready
                        text: "♪"
                        color: Colors.foreground || "white"
                        font.pixelSize: 18
                    }
                }

                // Tytuł i wykonawca
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 3

                    // Przewijany tytuł utworu
                    Item {
                        id: titleClip
                        Layout.fillWidth: true
                        Layout.preferredHeight: 18
                        clip: true

                        Item {
                            id: titleMarquee
                            height: parent.height

                            Row {
                                spacing: 20
                                Text {
                                    id: titleTxt
                                    text: topLevel.hasPlayer ? (topLevel.player.trackTitle || "Unknown Title") : "Nothing playing"
                                    color: Colors.foreground || "white"
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    onTextChanged: {
                                        titleMarquee.x = 0;
                                        titleAnim.stop();
                                        if (implicitWidth > titleClip.width)
                                            titleAnim.restart();
                                    }
                                }
                                Text {
                                    text: titleTxt.text
                                    color: Colors.foreground || "white"
                                    font.pixelSize: 14
                                    font.weight: Font.Medium
                                    visible: titleTxt.implicitWidth > titleClip.width
                                }
                            }

                            SequentialAnimation on x {
                                id: titleAnim
                                loops: Animation.Infinite
                                running: titleTxt.implicitWidth > titleClip.width
                                PauseAnimation { duration: 2000 }
                                NumberAnimation {
                                    from: 0
                                    to: -(titleTxt.implicitWidth + 20)
                                    duration: (titleTxt.implicitWidth + 20) * 24
                                }
                                PropertyAction { target: titleMarquee; property: "x"; value: 0 }
                            }
                        }
                    }

                    // Wykonawca
                    Text {
                        text: topLevel.hasPlayer ? (topLevel.player.trackArtist || "Unknown Artist") : ""
                        color: Colors.inactive || "#888888"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // ── PASEK POSTĘPU I CZAS ──
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Item {
                    id: progressTrack
                    Layout.fillWidth: true
                    Layout.preferredHeight: 4

                    Rectangle {
                        anchors.fill: parent
                        radius: 2
                        color: Qt.rgba(1, 1, 1, 0.1)
                    }

                    Rectangle {
                        width: {
                            var dummy = root.progressTicker; 
                            if (!topLevel.hasPlayer || topLevel.player.length <= 0) return 0;
                            var progress = topLevel.player.position / topLevel.player.length;
                            return parent.width * Math.max(0.0, Math.min(progress, 1.0));
                        }
                        height: parent.height
                        radius: 2
                        color: Colors.active || "#34c759"

                        Behavior on width {
                            NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => {
                            if (topLevel.hasPlayer && topLevel.player.canSeek && topLevel.player.length > 0) {
                                topLevel.player.position = (mouse.x / width) * topLevel.player.length;
                                root.progressTicker++;
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: {
                            var dummy = root.progressTicker;
                            return root.formatTime(topLevel.hasPlayer ? topLevel.player.position : 0);
                        }
                        color: Colors.inactive || "#888888"
                        font.pixelSize: 10
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: root.formatTime(topLevel.hasPlayer ? topLevel.player.length : 0)
                        color: Colors.inactive || "#888888"
                        font.pixelSize: 10
                    }
                }
            }

            // ── ELEMENTY STEROWANIA (KONTROLKI) ──
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: 16

                // Losowo (Shuffle)
                Item {
                    width: 24; height: 24
                    visible: topLevel.hasPlayer && topLevel.player.shuffleSupported
                    opacity: (topLevel.hasPlayer && topLevel.player.shuffle) ? 1.0 : 0.35

                    Text {
                        anchors.centerIn: parent
                        text: "⤮"
                        color: Colors.foreground || "white"
                        font.pixelSize: 14
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (topLevel.hasPlayer && topLevel.player.canControl) topLevel.player.shuffle = !topLevel.player.shuffle
                    }
                }

                Item { Layout.fillWidth: true }

                // Poprzedni utwór (Prev)
                Item {
                    width: 32; height: 32
                    opacity: (topLevel.hasPlayer && topLevel.player.canGoPrevious) ? 1.0 : 0.25

                    Image {
                        anchors.centerIn: parent
                        source: Quickshell.shellDir + "/icons/arrow-left.svg"
                        sourceSize: Qt.size(18, 18)
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (topLevel.hasPlayer && topLevel.player.canGoPrevious) topLevel.player.previous()
                    }
                }

                // Odtwarzaj / Pauza (Play/Pause)
                Rectangle {
                    width: 38; height: 38
                    radius: 19
                    color: playArea.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(1, 1, 1, 0.05)
                    opacity: (topLevel.hasPlayer && topLevel.player.canTogglePlaying) ? 1.0 : 0.25

                    Text {
                        anchors.centerIn: parent
                        // Mała poprawka wyrównania wizualnego dla trójkąta "Play"
                        anchors.horizontalCenterOffset: !topLevel.isPlaying ? 1 : 0
                        text: topLevel.isPlaying ? "⏸" : "▶"
                        color: Colors.foreground || "white"
                        font.pixelSize: 14
                    }
                    MouseArea {
                        id: playArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (topLevel.hasPlayer && topLevel.player.canTogglePlaying) topLevel.player.togglePlaying()
                    }
                }

                // Następny utwór (Next)
                Item {
                    width: 32; height: 32
                    opacity: (topLevel.hasPlayer && topLevel.player.canGoNext) ? 1.0 : 0.25

                    Text {
                        anchors.centerIn: parent
                        text: "⏭"
                        color: Colors.foreground || "white"
                        font.pixelSize: 16
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (topLevel.hasPlayer && topLevel.player.canGoNext) topLevel.player.next()
                    }
                }

                Item { Layout.fillWidth: true }

                // Pętla (Loop)
                Item {
                    width: 24; height: 24
                    visible: topLevel.hasPlayer && topLevel.player.loopSupported
                    opacity: (topLevel.hasPlayer && topLevel.player.loopState !== MprisLoopState.None) ? 1.0 : 0.35

                    Text {
                        anchors.centerIn: parent
                        text: (topLevel.hasPlayer && topLevel.player.loopState === MprisLoopState.Track) ? "🔂" : "🔁"
                        color: Colors.foreground || "white"
                        font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!topLevel.hasPlayer || !topLevel.player.canControl) return;
                            var ls = topLevel.player.loopState;
                            if (ls === MprisLoopState.None) topLevel.player.loopState = MprisLoopState.Playlist;
                            else if (ls === MprisLoopState.Playlist) topLevel.player.loopState = MprisLoopState.Track;
                            else topLevel.player.loopState = MprisLoopState.None;
                        }
                    }
                }
            }
        }
    }
}
