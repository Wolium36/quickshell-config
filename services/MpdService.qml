pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    // Current track info
    property string title: ""
    property string artist: ""
    property string album: ""
    property string file: ""

    // Playback state
    property string status: "stopped"  // playing, paused, stopped
    property real elapsed: 0
    property real duration: 0
    property real percent: duration > 0 ? elapsed / duration : 0

    // Mixer
    property int volume: 0
    property bool repeat: false
    property bool random: false
    property bool single: false
    property bool consume: false

    // Formatted time strings
    readonly property string elapsedStr: formatTime(elapsed)
    readonly property string durationStr: formatTime(duration)

    function formatTime(secs) {
        if (isNaN(secs) || secs < 0)
            return "0:00";
        var s = Math.floor(secs);
        var m = Math.floor(s / 60);
        var h = Math.floor(m / 60);
        s = s % 60;
        m = m % 60;
        if (h > 0)
            return h + ":" + (m < 10 ? "0" : "") + m + ":" + (s < 10 ? "0" : "") + s;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    // Controls
    function play() {
        cmdProc.exec("mpc play");
    }
    function pause() {
        cmdProc.exec("mpc pause");
    }
    function togglePlay() {
        cmdProc.exec("mpc toggle");
    }
    function stop() {
        cmdProc.exec("mpc stop");
    }
    function next() {
        cmdProc.exec("mpc next");
    }
    function prev() {
        cmdProc.exec("mpc prev");
    }
    function seekTo(secs) {
        cmdProc.exec("mpc seek " + Math.floor(secs));
    }
    function seekPercent(p) {
        cmdProc.exec("mpc seek " + Math.floor(p * 100) + "%");
    }
    function setVolume(v) {
        cmdProc.exec("mpc volume " + Math.max(0, Math.min(100, Math.floor(v))));
    }
    function setRepeat(on) {
        cmdProc.exec("mpc repeat " + (on ? "on" : "off"));
    }
    function setRandom(on) {
        cmdProc.exec("mpc random " + (on ? "on" : "off"));
    }

    // Fire-and-forget command runner
    Process {
        id: cmdProc
        property string pendingCmd: ""
        function exec(cmd) {
            pendingCmd = cmd;
            if (!running) {
                command = ["bash", "-c", cmd];
                running = true;
            }
        }
        onExited: {
            running = false;
            pollTimer.triggered(); // refresh immediately after command
        }
    }

    // Polling process — runs mpc status + current song
    Process {
        id: pollProc
        command: ["bash", "-c", ["mpc status --format '%title%\\n%artist%\\n%album%\\n%file%'", "echo '---'", "mpc status"].join(" && ")]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                root.parse(this.text);
                pollProc.running = false;
            }
        }
    }

    function parse(raw) {
        if (!raw)
            return;
        var lines = raw.split("\n").map(l => l.trim()).filter(l => l.length > 0);

        // Find separator
        var sep = lines.indexOf("---");
        if (sep < 0)
            return;

        // Track info (before ---)
        var info = lines.slice(0, sep);
        root.title = info[0] ?? "";
        root.artist = info[1] ?? "";
        root.album = info[2] ?? "";
        root.file = info[3] ?? "";

        // Status lines (after ---)
        var statusLines = lines.slice(sep + 1);

        for (var i = 0; i < statusLines.length; i++) {
            var line = statusLines[i];

            // State line: "[playing] #1/5  0:12/3:45 (5%)"
            var stateMatch = line.match(/^\[(playing|paused|stopped)\]/);
            if (stateMatch) {
                root.status = stateMatch[1];

                // Time: "0:12/3:45"
                var timeMatch = line.match(/(\d+):(\d+)\/(\d+):(\d+)/);
                if (timeMatch) {
                    root.elapsed = parseInt(timeMatch[1]) * 60 + parseInt(timeMatch[2]);
                    root.duration = parseInt(timeMatch[3]) * 60 + parseInt(timeMatch[4]);
                } else {
                    root.elapsed = 0;
                    root.duration = 0;
                }
                continue;
            }

            // Volume: "volume: 75%"
            var volMatch = line.match(/volume:\s*(\d+)/);
            if (volMatch) {
                root.volume = parseInt(volMatch[1]);
                continue;
            }

            // Flags: "repeat: on   random: off   single: off   consume: off"
            var repeatMatch = line.match(/repeat:\s*(on|off)/);
            if (repeatMatch)
                root.repeat = repeatMatch[1] === "on";

            var randomMatch = line.match(/random:\s*(on|off)/);
            if (randomMatch)
                root.random = randomMatch[1] === "on";

            var singleMatch = line.match(/single:\s*(on|off)/);
            if (singleMatch)
                root.single = singleMatch[1] === "on";

            var consumeMatch = line.match(/consume:\s*(on|off)/);
            if (consumeMatch)
                root.consume = consumeMatch[1] === "on";
        }

        // If status output had no state line, MPD is stopped
        if (!statusLines.some(l => l.match(/^\[(playing|paused|stopped)\]/))) {
            root.status = "stopped";
            root.elapsed = 0;
            root.duration = 0;
            root.title = "";
            root.artist = "";
            root.album = "";
            root.file = "";
        }
    }

    // Poll every second
    Timer {
        id: pollTimer
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            if (!pollProc.running)
                pollProc.running = true;
        }
    }

    // Elapsed ticker — increments elapsed locally between polls for smooth UI
    Timer {
        id: tickTimer
        interval: 1000
        repeat: true
        running: root.status === "playing"
        onTriggered: {
            if (root.status === "playing" && root.duration > 0) {
                root.elapsed = Math.min(root.elapsed + 1, root.duration);
            }
        }
    }
}
