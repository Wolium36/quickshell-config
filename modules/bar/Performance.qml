import Quickshell
import QtQuick
import Quickshell.Io
import QtQuick.Controls                       
import qs.services as Services

Rectangle{
    width: 380
    height: 100
    radius: 10
    color: "#20909090"

    Row{
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 20
                    
        Canvas{
            id: cpuRing
            height: 60
            width: 60

            property real progress: Services.SystemUsage.cpuPerc // 0–1
            property color ringColor: "#FFFFFF"
            property color bgColor: "#40FFFFFF"
            property int ringWidth: 4
                        
            onPaint: {
                const ctx = getContext("2d");
                const radius = width / 2 - ringWidth / 2;
                const center = width / 2;

                ctx.clearRect(0, 0, width, height);

                // tło pierścienia
                ctx.beginPath();
                ctx.lineWidth = ringWidth;
                ctx.strokeStyle = bgColor;
                ctx.arc(center, center, radius, 0, 2 * Math.PI);
                ctx.stroke();

                // aktywny (kolorowy) pierścień
                ctx.beginPath();
                ctx.lineWidth = ringWidth;
                ctx.lineCap = "round";
                ctx.strokeStyle = ringColor;

                const endAngle = progress * 2 * Math.PI - Math.PI / 2; // start od góry
                ctx.arc(center, center, radius, -Math.PI / 2, endAngle);
                ctx.stroke();
            }

            onProgressChanged: requestPaint()
            
            Text{
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                            
                text: ""
                color: "white"
                font.pixelSize: 24
            }

            Behavior on progress {
                NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
            }
        }

        Canvas {
    id: tempRing
    width: 60
    height: 60

    // progress: od 0.0 do 1.0 w zależności od temp / maxTemp
    property real progress: Math.min(Services.SystemUsage.cpuTemp / 100, 1) 
    property color ringColor: "#FFFFFF"       // kolor czerwony
    property color bgColor: "#40FFFFFF"       // tło pierścienia
    property int ringWidth: 4
    property int maxTemp: 100                 // maksymalna temp do pełnego wypełnienia pierścienia

    onPaint: {
        const ctx = getContext("2d");
        const radius = width / 2 - ringWidth / 2;
        const center = width / 2;

        ctx.clearRect(0, 0, width, height);

        // tło pierścienia
        ctx.beginPath();
        ctx.lineWidth = ringWidth;
        ctx.strokeStyle = bgColor;
        ctx.arc(center, center, radius, 0, 2 * Math.PI);
        ctx.stroke();

        // aktywny pierścień
        ctx.beginPath();
        ctx.lineWidth = ringWidth;
        ctx.lineCap = "round";
        ctx.strokeStyle = ringColor;

        const endAngle = progress * 2 * Math.PI - Math.PI / 2; // start od góry
        ctx.arc(center, center, radius, -Math.PI / 2, endAngle);
        ctx.stroke();
    }

    onProgressChanged: requestPaint()

    Text {
        anchors.centerIn: parent
        text: ""
        color: "white"
        font.pixelSize: 24
    }

    Behavior on progress {
        NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
    }
}

Canvas {
    id: ramRing
    width: 60
    height: 60

    // progress: od 0.0 do 1.0 w zależności od użycia RAM
    property real progress: Services.SystemUsage.memPerc 
    property color ringColor: "#55AAFF"       // kolor niebieski
    property color bgColor: "#40FFFFFF"       // tło pierścienia
    property int ringWidth: 4

    onPaint: {
        const ctx = getContext("2d");
        const radius = width / 2 - ringWidth / 2;
        const center = width / 2;

        ctx.clearRect(0, 0, width, height);

        // tło pierścienia
        ctx.beginPath();
        ctx.lineWidth = ringWidth;
        ctx.strokeStyle = bgColor;
        ctx.arc(center, center, radius, 0, 2 * Math.PI);
        ctx.stroke();

        // aktywny pierścień
        ctx.beginPath();
        ctx.lineWidth = ringWidth;
        ctx.lineCap = "round";
        ctx.strokeStyle = ringColor;

        const endAngle = progress * 2 * Math.PI - Math.PI / 2; // start od góry
        ctx.arc(center, center, radius, -Math.PI / 2, endAngle);
        ctx.stroke();
    }

    onProgressChanged: requestPaint()

    Text {
        anchors.centerIn: parent
        text: ""
        color: "white"
        font.pixelSize: 14
    }

    Behavior on progress {
        NumberAnimation { duration: 500; easing.type: Easing.InOutQuad }
    }
}



        Rectangle{
            height: 60
            width: 60
            color: "transparent"
            radius: 1000
            border.width: 2
            border.color: "#60FFFFFF"
                    
            Text{
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
                            
                text: ""
                color: "white"
                font.pixelSize: 24
            }
        }
    }
}
