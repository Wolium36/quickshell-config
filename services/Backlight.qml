pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property real currBrightness: 100
    property real maxBrightness: 100
    property real percentage: maxBrightness > 0 ? (currBrightness / maxBrightness) : 0
    
    // NOWOŚĆ: Tutaj zapiszemy nazwę Twojego monitora
    property string monitorName: "Monitor"

    // Proces do czytania jasności na starcie systemu
    Process {
        id: readCurrentProc
        stdout: SplitParser {
            onRead: data => {
                let tokens = data.trim().split(/\s+/);
                let cIndex = tokens.indexOf("C");
                if (cIndex !== -1 && cIndex + 1 < tokens.length) {
                    let val = parseInt(tokens[cIndex + 1]);
                    if (!isNaN(val)) root.currBrightness = val;
                }
            }
        }
    }

    // NOWOŚĆ: Proces wykrywający nazwę monitora sprzętowo
    Process {
        id: detectMonitorProc
        stdout: SplitParser {
            onRead: data => {
                // ddcutil detect zwraca m.in. linię "Model:           GIGABYTE G24F"
                let match = data.match(/Model:\s+(.+)/);
                if (match && match[1]) {
                    root.monitorName = match[1].trim();
                }
            }
        }
    }

    Component.onCompleted: {
        readCurrentProc.exec(["ddcutil", "getvcp", "10", "-t"]);
        detectMonitorProc.exec(["ddcutil", "detect"]); // Wykryj nazwę przy starcie
    }

    // Proces do wprowadzania zmian w tle
    Process {
        id: brightnessProc
    }

    IpcHandler {
        target: "backlight"

        function increment(): void {
            if (root.currBrightness >= root.maxBrightness) return;
            let targetValue = Math.min(root.maxBrightness, root.currBrightness + 10);
            root.currBrightness = targetValue;
            brightnessProc.exec(["ddcutil", "setvcp", "10", targetValue.toString()]);
        }

        function decrement(): void {
            if (root.currBrightness <= 0) return;
            let targetValue = Math.max(0, root.currBrightness - 10);
            root.currBrightness = targetValue;
            brightnessProc.exec(["ddcutil", "setvcp", "10", targetValue.toString()]);
        }
    }
}
