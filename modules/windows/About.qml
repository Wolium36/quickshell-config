import Quickshell
import QtQuick
import Quickshell.Io
import Quickshell
import QtQuick.Controls 


FloatingWindow {
    id: myWindow
    title: "About"
    implicitWidth: 400
    implicitHeight: 500
    visible: false
    
    color: "#C5000000"

    property string productName: ""
    property string producentName: ""
    property string screenSize: ""
    property string productionDate: ""
    property string cpuModel: ""
    property var gpuList: []  
    property string ramSize: ""

    
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        color: "transparent"
        width: 400
        height: 400
    
        Column{
            width: 400 - 20
            height: 400 - 20

            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: parent.horizontalCenter
    
            spacing: 10

            Image{
                anchors.horizontalCenter: parent.horizontalCenter
                source: Quickshell.shellDir + "/icons/linux.svg"

            sourceSize.width: 200
            }
            
            Text{
                anchors.horizontalCenter: parent.horizontalCenter
                text: producentName + " " + productName

                color: "white"
                font.pixelSize: 19
                font.weight: 600
            }

            Row{
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                
                Text{
                    text: screenSize + " inch"

                    color: "white"
                    font.pixelSize: 15
                    font.weight: 500
                }

                Text{  
                    text: productionDate

                    color: "white"
                    font.pixelSize: 15
                    font.weight: 500
                }
            }

            Text{
                anchors.horizontalCenter: parent.horizontalCenter
                text: "CPU: " + cpuModel

                color: "white"
                font.pixelSize: 13
                font.weight: 500
            }

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 5
                Repeater {
                    model: gpuList
                    Text {
                        text: "GPU: " + modelData
                        color: "white"
                    }
                }
            }

            
            Text{
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Memory: " + ramSize

                color: "white"
                font.pixelSize: 13
                font.weight: 500
            }

            Text{
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Linux: " + osName

                color: "white"
                font.pixelSize: 13
                font.weight: 500
            }

        }
    }


    Process {
        id: product
        running: true
        command: ["sh", "-c", "cat /sys/class/dmi/id/product_name"]

        stdout: SplitParser {
            onRead: data => {
                productName = data.trim()
            }
        }
    }
    
    Process {
        id: producent
        running: true
        command: ["sh", "-c", "cat /sys/class/dmi/id/sys_vendor"]

        stdout: SplitParser {
            onRead: data => {
                producentName = data.trim()
            }
        }
    }
Process {
    id: screenProcess
    running: true
    command: ["sh", "-c", "cat /sys/class/drm/*/edid | edid-decode | grep 'DTD 1' | awk '{print $11, $14}'"]

    stdout: SplitParser {
        onRead: data => {
            // Usuń nawiasy, np. "(344 193)" -> "344 193"
            let clean = data.replace(/[()]/g, "").trim()
            let parts = clean.split(" ")
            if (parts.length === 2) {
                let w_mm = parseInt(parts[0])
                let h_mm = parseInt(parts[1])
                let diag_inch = Math.sqrt(w_mm*w_mm + h_mm*h_mm)/25.4
                screenSize = diag_inch.toFixed(1)
            }
        }
    }
}


Process {
    id: biosProcess
    running: true
    command: ["sh", "-c", "cut -d/ -f3 /sys/class/dmi/id/bios_date"]

    stdout: SplitParser {
        onRead: data => {
            productionDate = data.trim()
        }
    }
}


Process {
    id: cpuProcess
    running: true
    command: ["sh", "-c", "grep 'model name' /proc/cpuinfo | head -n1 | cut -d: -f2"]

    stdout: SplitParser {
        onRead: data => {
            let clean = data.replace(/^\s+|\s+$/g, "")  // usuń spacje/tabulatory

            // Usuń tylko Intel(R), Core(TM) i częstotliwość po CPU
            clean = clean.replace(/Intel\(R\)\s*/, " ")
                         .replace(/\(TM\)\s*/, " ")     // usuwa tylko (TM)
                         .replace(/CPU.*$/," ")         // usuwa wszystko po słowie CPU
                         .trim()

            cpuModel = clean  // np. "Core i7-8550U"
        }
    }
}
Process {
    id: gpuProcess
    running: true
    command: ["sh", "-c", "lspci | grep -E 'VGA|3D' | cut -d: -f3"]
    stdout: SplitParser {
        onRead: data => {
            // Podziel wszystkie linie
            var lines = data.trim().split("\n")
gpuList = lines.map(line =>
    line.replace(/Corporation\s*/g, "")   // usuwa tylko słowo Corporation i spacje po nim
        .replace(/\s*\(rev.*\)/g, "")    // usuwa (rev XX)
        .trim()
)
        }
    }
}
Process {
    id: ramProcess
    running: true
    command: ["sh", "-c", "grep MemTotal /proc/meminfo | awk '{print $2}'"]

    stdout: SplitParser {
        onRead: data => {
            let kb = parseInt(data.trim())
            ramSize = (kb / 1024 / 1024).toFixed(1) + " GiB"
        }
    }
}


property string osName: ""

Process {
    id: osProcess
    running: true
    command: ["sh", "-c", "grep '^PRETTY_NAME=' /etc/os-release | cut -d= -f2 | tr -d '\"'"]

    stdout: SplitParser {
        onRead: data => {
            osName = data.trim()
        }
    }
}


}

