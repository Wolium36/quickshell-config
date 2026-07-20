import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.settings

ScrollView {
    id: scrollView

    anchors.horizontalCenter: parent.horizontalCenter

    width: 680
    height: filterApps.length <= 10
            ? (filterApps.length * 39) + 8
            : 390

    clip: true

    property int highlightedIndex: 0

    ScrollBar.vertical: ScrollBar {
        id: vBar

        width: 6
        policy: ScrollBar.AsNeeded

        background: Item {}

        contentItem: Rectangle {
            radius: 3
            color: "#28ffffff"
        }
    }

    Behavior on height {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    onHighlightedIndexChanged: ensureVisible(highlightedIndex)

    function ensureVisible(index) {
        if (!scrollView.contentItem)
            return

        var itemHeight = 39
        var itemY = index * itemHeight
        var itemBottom = itemY + itemHeight
        var cy = scrollView.contentItem.contentY
        var viewHeight = scrollView.height

        if (itemY < cy)
            scrollView.contentItem.contentY = itemY

        else if (itemBottom > cy + viewHeight)
            scrollView.contentItem.contentY = itemBottom - viewHeight
    }

    Column {
        width: parent.width
        spacing: 4

        Repeater {
            model: filterApps

            delegate: Rectangle {

                anchors.horizontalCenter: parent.horizontalCenter

                width: 680
                height: 35

                radius: 8

                color: index === scrollView.highlightedIndex
                       ? "#20ffffff"
                       : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: 50
                    }
                }

                property var appData:
                    modelData.item ? modelData.item : modelData

                RowLayout {

                    anchors.fill: parent

                    anchors.leftMargin: 14
                    anchors.rightMargin: 14

                    spacing: 14

                    Item {

                        width: 24
                        height: 24

                        Layout.alignment: Qt.AlignVCenter

                        property string checkedIcon:
                            Quickshell.iconPath(appData.icon, true)

                        IconImage {
                            anchors.fill: parent

                            source: parent.checkedIcon

                            asynchronous: true
                            mipmap: true

                            visible: parent.checkedIcon !== ""
                        }

                        Rectangle {

                            anchors.fill: parent
                            radius: 8
                            color: "#25ffffff"
                            visible: parent.checkedIcon === ""

                            Text {
                                anchors.centerIn: parent

                                text: appData.name
                                      ? appData.name.charAt(0).toUpperCase()
                                      : ""

                                color: "white"
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                            }
                        }
                    }



                        Text {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            
                            text: appData.name
                                  ? appData.name
                                  : ""

                            color: "white"

                            font.pixelSize: 13
                            font.weight: Font.DemiBold

                            elide: Text.ElideRight
                        }

                    Rectangle {

                        width: 26
                        height: 22

                        radius: 6

                        color: "#15ffffff"

                        Layout.alignment: Qt.AlignVCenter

                        Text {

                            anchors.centerIn: parent

                            text: "↵"

                            color: "#A0ffffff"

                            font.pixelSize: 13
                            font.weight: Font.Bold
                        }
                    }
                }
            }
        }
    }
}
