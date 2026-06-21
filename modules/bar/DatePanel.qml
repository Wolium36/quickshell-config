import Quickshell
import Quickshell.Widgets
import QtQuick
import Quickshell.Io
import qs.widgets
import qs.theme

CustomPanel {
    id: topLevel
    property int monthOffset: 0
    property var out: days()

    Item {
        width: 280
        height: 270

        SystemClock {
            id: hourClock
            precision: SystemClock.Hours
        }
        
        Column {
            id: looks
            anchors.fill: parent
            spacing: 12
            padding: 16

            Row {
                width: parent.width - 32
                height: 24
                
                Rectangle {
                    width: 28
                    height: 28
                    radius: 6
                    color: navMouseBack.containsMouse ? Colors.hover : "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        anchors.centerIn: parent
                        source: Quickshell.shellDir + "/icons/arrow-left.svg"
                        sourceSize.width: 11
                        sourceSize.height: 11
                        opacity: navMouseBack.containsMouse ? 1 : 0.7
                    }

                    MouseArea {
                        id: navMouseBack
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            topLevel.monthOffset -= 1;
                            topLevel.out = topLevel.days();
                        }
                    }
                }

                // Nazwa Miesiąca i Roku
                Text {
                    width: parent.width - 56
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: topLevel.currentMonthLabel()
                    font.pixelSize: 13
                    font.bold: true // Pogrubiony nagłówek dla lepszej hierarchii
                    color: Colors.foreground
                }

                // Przycisk Dalej
                Rectangle {
                    width: 28
                    height: 28
                    radius: 6
                    color: navMouseNext.containsMouse ? Colors.hover : "transparent"
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        anchors.centerIn: parent
                        source: Quickshell.shellDir + "/icons/arrow-right.svg"
                        sourceSize.width: 11
                        sourceSize.height: 11
                        opacity: navMouseNext.containsMouse ? 1 : 0.7
                    }

                    MouseArea {
                        id: navMouseNext
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            topLevel.monthOffset += 1;
                            topLevel.out = topLevel.days();
                        }
                    }
                }
            }

            // Separator pod nagłówkiem
            Rectangle {
                width: parent.width - 32
                height: 1
                color: Colors.hover
            }

            // ===============================
            // DNI TYGODNIA
            // ===============================
            Row {
                spacing: 6
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    Text {
                        width: 30
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        font.pixelSize: 11
                        color: Colors.inactive // Użycie koloru z palety tematycznej zamiast "#666"
                    }
                }
            }

            // ===============================
            // SIATKA DNI (Grid)
            // ===============================
            Grid {
                columns: 7
                spacing: 6
                anchors.horizontalCenter: parent.horizontalCenter

                Repeater {
                    model: out
                    
                    Rectangle {
                        id: dayCell
                        width: 30
                        height: 30
                        radius: 8 // Zaokrąglone kafelki dni
                        
                        // Kolor tła: Dzisiaj = Biały, Hover = Delikatne podświetlenie szkła, Reszta = Transparent
                        color: modelData.isToday ? Colors.white : (dayMouse.containsMouse ? Colors.hover : "transparent")
                        
                        // Skala/Animacja przy najechaniu myszką
                        scale: dayMouse.containsMouse ? 1.05 : 1.0
                        Behavior on scale { NumberAnimation { duration: 100 } }
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: modelData.day
                            font.pixelSize: 12
                            
                            // Logika kolorów tekstu z palety macOS
                            color: modelData.isToday ? Colors.black 
                                                     : (modelData.outside ? Colors.inactive + "80" : Colors.foreground) 
                                                       // "80" dodaje 50% przezroczystości dla dni poza bieżącym miesiącem
                        }

                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                        }
                    }
                }
            }
        }
        }

    function currentMonthLabel() {
        let year = parseInt(Qt.formatDateTime(hourClock.date, "yyyy"));
        let month = parseInt(Qt.formatDateTime(hourClock.date, "M")) - 1;
        month += topLevel.monthOffset;
        while (month < 0) {
            month += 12;
            year -= 1;
        }
        while (month > 11) {
            month -= 12;
            year += 1;
        }
        let names = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
        return names[month] + " " + year;
    }

    function daysInMonth(month, year) {
        return [31, (year % 4 === 0 && (year % 100 !== 0 || year % 400 === 0)) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][month];
    }

    function firstDayOfWeek(month, year) {
        // Zeller — zwraca 0=Mon..6=Sun
        let m = month + 1;
        let y = year;
        if (m < 3) {
            m += 12;
            y -= 1;
        }
        let k = y % 100;
        let j = Math.floor(y / 100);
        let h = (1 + Math.floor(13 * (m + 1) / 5) + k + Math.floor(k / 4) + Math.floor(j / 4) - 2 * j) % 7;
        return (h + 5) % 7;
    }

    function days() {
        let out = [];
        let year = parseInt(Qt.formatDateTime(hourClock.date, "yyyy"));
        let month = parseInt(Qt.formatDateTime(hourClock.date, "M")) - 1;
        let todayDay = parseInt(Qt.formatDateTime(hourClock.date, "d"));
        let todayMonth = month;
        let todayYear = year;

        month += topLevel.monthOffset;
        while (month < 0) {
            month += 12;
            year -= 1;
        }
        while (month > 11) {
            month -= 12;
            year += 1;
        }

        let firstDow = topLevel.firstDayOfWeek(month, year);
        let dimMonth = month;

        // Dni z poprzedniego miesiąca
        if (firstDow > 0) {
            let prevMonth = month - 1;
            let prevYear = year;
            if (prevMonth < 0) {
                prevMonth = 11;
                prevYear -= 1;
            }
            let prevDays = topLevel.daysInMonth(prevMonth, prevYear);
            for (let i = firstDow - 1; i >= 0; i--)
                out.push({
                    day: prevDays - i,
                    isToday: false,
                    outside: true
                });
        }

        // Dni bieżącego miesiąca
        let dim = topLevel.daysInMonth(month, year);
        for (let d = 1; d <= dim; d++)
            out.push({
                day: d,
                isToday: d === todayDay && month === todayMonth && year === todayYear,
                outside: false
            });

        // Dni z następnego miesiąca — dopełnij do pełnych tygodni
        let remaining = (7 - (out.length % 7)) % 7;
        for (let d = 1; d <= remaining; d++)
            out.push({
                day: d,
                isToday: false,
                outside: true
            });

        return out;
    }
}
