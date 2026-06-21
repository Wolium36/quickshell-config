pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // CPU (0–1)
    property real cpuPerc: 0
    property real lastIdle: 0
    property real lastTotal: 0
    property real cpuTemp: 0
    property real cpuMaxFreq: 0
    property real cpuFreq: 0
    readonly property real cpuFreqPerc: cpuMaxFreq > 0 ? cpuFreq / cpuMaxFreq : 0
    
    // RAM
    property real memTotal: 1
    property real memUsed: 0
    readonly property real memPerc: memUsed / memTotal

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            cpu.reload()
            mem.reload()
            cpuFreqView.reload()
        }
    }

    // CPU
    FileView {
        id: cpu
        path: "/proc/stat"

        onLoaded: {
            let m = text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/)
            if (!m) return

            let user = parseInt(m[1])
            let nice = parseInt(m[2])
            let system = parseInt(m[3])
            let idle = parseInt(m[4])
            let iowait = parseInt(m[5])

            let idleAll = idle + iowait
            let total = user + nice + system + idle + iowait

            let totalDiff = total - root.lastTotal
            let idleDiff = idleAll - root.lastIdle

            if (totalDiff > 0)
                root.cpuPerc = 1 - idleDiff / totalDiff

            root.lastTotal = total
            root.lastIdle = idleAll
        }
    }

    //CPU TEMP
    FileView {
        id: temp
        path: "/sys/class/thermal/thermal_zone0/temp"

        onLoaded: {
            root.cpuTemp = parseInt(text()) / 1000
        }
    }

    FileView {
        id: cpuFreqView
        path: "/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"

        onLoaded: {
            let v = parseInt(text().trim())
            if (!isNaN(v))
                root.cpuFreq = v / 1000000 // GHz
        }
    }

    FileView {
        id: cpuMaxFreqView
        path: "/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq"

        onLoaded: {
            let v = parseInt(text().trim())
            if (!isNaN(v))
                root.cpuMaxFreq = v / 1000000
        }
    }

    

    // RAM
    FileView {
        id: mem
        path: "/proc/meminfo"

        onLoaded: {
            let data = text()

            let total = data.match(/MemTotal:\s+(\d+)/)
            let avail = data.match(/MemAvailable:\s+(\d+)/)

            if (!total || !avail) return

            root.memTotal = parseInt(total[1])
            let available = parseInt(avail[1])

            root.memUsed = root.memTotal - available
        }
    }

    
}
