pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.settings

Singleton {
    id: root

    property bool haveBattery: UPower.displayDevice.isLaptopBattery
    property string icon: UPower.displayDevice.iconName
    //property real percentage: Math.round(UPower.displayDevice.percentage * 100)
    property real percentage: 100
    property string isCharging: UPower.displayDevice.state
    property real energyCapacity: UPower.displayDevice.energyCapacity

    property string batteryColor: isCharging == 1 ? Colors.batteryCharging : percentage > 20 ? Colors.foreground : Colors.batteryLow
}
