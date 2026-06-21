pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    property PwNode sink: Pipewire.defaultAudioSink
    property PwNode source: Pipewire.defaultAudioSource

    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio.volume ?? 0
    readonly property bool muted: sink?.audio.muted ?? false

    readonly property string icon: {
        if (muted)
            return "/icons/volume-mute-fill.svg";
        if (volume === 0)
            return "/icons/volume-0-fill.svg";
        if (volume <= 0.33)
            return "/icons/volume-1-fill.svg";
        if (volume <= 0.66)
            return "/icons/volume-2-fill.svg";
        return "/icons/volume-3-fill.svg";
    }

    PwObjectTracker {
        objects: [sink, source]
    }

    function setVolume(v) {
        if (!sink?.audio)
            return;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function changeVolume(delta) {
        setVolume(volume + delta);
    }

    function toggleMute() {
        if (!sink?.audio)
            return;
        sink.audio.muted = !sink.audio.muted;
    }

    function outputDevices() {
        return Pipewire.nodes.values.filter(n => n?.audio && n.isSink && !n.isStream);
    }

    function setDefaultSink(node) {
        Pipewire.preferredDefaultAudioSink = node;
    }
}
