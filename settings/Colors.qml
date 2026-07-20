pragma Singleton
import QtQuick

QtObject {
    readonly property color foreground: white
    readonly property color background: "#75000000"
    readonly property color behind: "#45505050"
    readonly property color secondary: "#0FFFFFFF"
    readonly property color border: "#303030"
    readonly property color borderPrimary: "#000000"
    readonly property color borderSecondary: "#555555"

    readonly property color active: "#20ffffff"
    readonly property color inactive: "#8d8d8d"

    readonly property color hover: "#20ffffff"

    readonly property color red: "#c95151"
    readonly property color green: "#53c951"
    readonly property color blue: "#4d7a9e"
    readonly property color yellow: "#b8a268"
    readonly property color cyan: "#5d9299"
    readonly property color purple: "#94708a"
    readonly property color black: "#151515"
    readonly property color white: "#ffffff"

    readonly property color wsActive: "#ffffff"
    readonly property color wsInactive: "transparent"
    readonly property color wsEmpty: "#808080"
    readonly property color wsBorder: "#ffffff"

    readonly property color batteryGood: "#77DD77"
    readonly property color batteryCharging: green
    readonly property color batteryLow: red
    readonly property color battery: "#80FFFFFF"
}
