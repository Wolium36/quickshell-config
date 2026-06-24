pragma Singleton
import QtQuick

QtObject {
    readonly property color foreground: "#FDFAF6"
    readonly property color background: "#95000000"
    readonly property color secondary: "#14FFFFFF"
    readonly property color border: "#303030"
    readonly property color borderPrimary: "#151515"
    readonly property color borderSecondary: "#3a3a3a"
    readonly property color behind: "#95505050"

    readonly property color active: "#20ffffff"
    readonly property color inactive: "#8d8d8d"

    readonly property color hover: "#20ffffff"

    /* ===============================
     *  COLORS
     * =============================== */
    readonly property color red: "#c95151"
    readonly property color green: "#53c951"
    readonly property color blue: "#4d7a9e"
    readonly property color yellow: "#b8a268"
    readonly property color cyan: "#5d9299"
    readonly property color purple: "#94708a"
    readonly property color black: "#151515"
    readonly property color white: "#FDFAF6"

    /* ===============================
     *  WORKSPACES
     * =============================== */
    readonly property color wsActive: "#ffffff"
    readonly property color wsInactive: "transparent"
    readonly property color wsEmpty: "#808080"
    readonly property color wsBorder: "#ffffff"

    /* ===============================
     *  BATTERY
     * =============================== */
    readonly property color batteryGood: "#77DD77"
    readonly property color batteryCharging: green
    readonly property color batteryLow: red
    readonly property color battery: "#80FFFFFF"
}
