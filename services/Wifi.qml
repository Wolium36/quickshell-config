pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var wifiDevice: {
        const devices = Networking.devices.values;
        for (const d of devices) {
            if (d.type === DeviceType.Wifi)
                return d;
        }
        return null;
    }

    readonly property var wiredDevice: {
        const devices = Networking.devices.values;
        for (const d of devices) {
            if (d.type === DeviceType.Wired) {
                console.log("wired device found:", JSON.stringify(Object.keys(d)));
                console.log("wired name:", d.name);
                console.log("wired state:", d.connectionState);
                console.log("wired managed:", d.managed);
                return d;
            }
        }
        console.log("no wired device found, total devices:", devices.length);
        return null;
    }
    // ── Ethernet ──
    readonly property bool ethernetConnected: wiredDevice?.connected ?? false
    readonly property string ethernetIface: wiredDevice?.name ?? ""

    // ── WiFi ──
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property string ssid: wifiDevice?.activeNetwork?.ssid ?? "No Connection"
    readonly property real networkStrength: (wifiDevice?.activeNetwork?.signalStrength ?? 0) * 100  // ← 0.0-1.0 → 0-100

    readonly property var wifiModel: {
        if (!wifiDevice)
            return [];
        return wifiDevice.networks.values;
    }

    // ── Icon ──
    readonly property string icon: {
        if (ethernetConnected)
            return Quickshell.shellDir + "/icons/ethernet.svg";
        if (!wifiDevice || !wifiDevice.connected)
            return Quickshell.shellDir + "/icons/wifi-off.svg";
        if (networkStrength >= 75)
            return Quickshell.shellDir + "/icons/wifi-3.svg";
        if (networkStrength >= 50)
            return Quickshell.shellDir + "/icons/wifi-2.svg";
        if (networkStrength >= 25)
            return Quickshell.shellDir + "/icons/wifi-1.svg";
        return Quickshell.shellDir + "/icons/wifi-0.svg";
    }

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function rescanWifi() {
        if (wifiDevice)
            wifiDevice.scan();
    }

    function connectToNetwork(network, password) {
        if (password)
            network.connectWithPsk(password);
        else
            network.connect();
    }
}
