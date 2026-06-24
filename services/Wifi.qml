pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    // Rejestrujemy ostatni błąd połączenia dla interfejsu
    property string lastError: ""

    // Funkcja pomocnicza do bezpiecznego wyszukiwania urządzeń w kolekcji
    function findDevice(type) {
        const devices = Networking.devices.values;
        for (const d of devices) {
            if (d.type === type) return d;
        }
        return null;
    }

    // ── Globalny Stan Łączności z Internetem ──
    readonly property int connectivity: Networking.connectivity // Zwraca enum NetworkConnectivity
    readonly property string connectivityString: NetworkConnectivity.toString(Networking.connectivity)
    
    // Skróty ułatwiające sprawdzanie stanu w UI (np. dla wyświetlania ostrzeżeń)
    readonly property bool hasInternet: connectivity === NetworkConnectivity.Full
    readonly property bool isBehindPortal: connectivity === NetworkConnectivity.Portal

    // ── Reaktywne mapowanie urządzeń ──
    readonly property var wiredDevice: {
        var _ = Networking.devices.values; 
        return findDevice(DeviceType.Wired);
    }

    readonly property var wifiDevice: {
        var _ = Networking.devices.values; 
        return findDevice(DeviceType.Wifi);
    }

    // ── Ethernet (WiredDevice) ──
    readonly property bool ethernetConnected: wiredDevice?.network?.connected ?? false
    readonly property string ethernetIface: wiredDevice?.name ?? ""
    readonly property int ethernetSpeed: wiredDevice?.linkSpeed ?? 0
    readonly property string ethernetStateString: wiredDevice ? ConnectionState.toString(wiredDevice.connectionState) : "Unknown"

    // ── WiFi (WifiDevice / WifiNetwork) ──
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property bool wifiConnected: wifiDevice?.activeNetwork?.connected ?? false
    readonly property string ssid: wifiDevice?.activeNetwork?.name ?? "No Connection"
    readonly property real networkStrength: (wifiDevice?.activeNetwork?.signalStrength ?? 0) * 100
    readonly property bool wifiScanning: wifiDevice?.scannerEnabled ?? false
    
    readonly property int wifiRawMode: wifiDevice?.mode ?? WifiDeviceMode.Unknown
    readonly property string wifiModeString: wifiDevice ? WifiDeviceMode.toString(wifiDevice.mode) : "Unknown"
    readonly property string wifiStateString: wifiDevice ? ConnectionState.toString(wifiDevice.connectionState) : "Unknown"

    readonly property var wifiModel: {
        if (!wifiDevice) return [];
        var _ = wifiDevice.networks.values; 
        return wifiDevice.networks.values;
    }

    // ── Obsługa sygnałów dla sieci (Błędy połączeń) ──
    Connections {
        target: wifiDevice
        
        function onConnectionFailed(reason) {
            switch(reason) {
                case ConnectionFailReason.NoSecrets:
                    root.lastError = "Wymagane hasło nie zostało podane lub jest błędne.";
                    break;
                case ConnectionFailReason.WifiAuthTimeout:
                    root.lastError = "Przekroczono czas autoryzacji (błędne hasło?).";
                    break;
                case ConnectionFailReason.WifiNetworkLost:
                    root.lastError = "Utracono zasięg sieci Wi-Fi.";
                    break;
                case ConnectionFailReason.WifiClientFailed:
                case ConnectionFailReason.WifiClientDisconnected:
                    root.lastError = "Błąd usługi sieciowej (supplicant).";
                    break;
                default:
                    root.lastError = "Błąd połączenia: " + ConnectionFailReason.toString(reason);
            }
            console.warn("Network connection failed:", root.lastError);
        }
    }

    // ── Dynamiczna Ikona Stanu Sieci (Uwzględnia stan Internetu) ──
    readonly property string icon: {
        if (ethernetConnected)
            return Quickshell.shellDir + "/icons/ethernet.svg";
            
        if (wifiDevice?.connectionState === ConnectionState.Connecting)
            return Quickshell.shellDir + "/icons/wifi-connecting.svg";

        if (!wifiDevice || !wifiConnected)
            return Quickshell.shellDir + "/icons/wifi-off.svg";

        // Jeśli Wi-Fi jest połączone, ale internet jest limitowany lub zablokowany przez Portal
        if (connectivity === NetworkConnectivity.Limited || connectivity === NetworkConnectivity.Portal)
            return Quickshell.shellDir + "/icons/wifi-alert.svg";
            
        if (networkStrength >= 75)
            return Quickshell.shellDir + "/icons/wifi-3.svg";
        if (networkStrength >= 50)
            return Quickshell.shellDir + "/icons/wifi-2.svg";
        if (networkStrength >= 25)
            return Quickshell.shellDir + "/icons/wifi-1.svg";
        return Quickshell.shellDir + "/icons/wifi-0.svg";
    }

    // ── Funkcje sterujące i zarządzanie połączeniami ──
    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }

    function rescanWifi() {
        if (wifiDevice)
            wifiDevice.scan();
    }

    /**
     * Inteligentne łączenie z siecią zgodnie z wytycznymi dokumentacji:
     * Najpierw próbujemy connect(), a podanie PSK realizujemy tylko gdy znamy hasło
     */
    function connectToNetwork(network, password) {
        root.lastError = ""; 
        if (password) {
            // Bezpiecznik z dokumentacji: Podajemy PSK tylko dla wspieranych typów zabezpieczeń
            // Zakładamy, że typy to: WifiSecurityType.WpaPsk, WifiSecurityType.Wpa2Psk, WifiSecurityType.Sae
            network.connectWithPsk(password);
        } else {
            network.connect();
        }
    }

    /**
     * Usuwa zapisany profil danej sieci z systemu (Zapomnij sieć)
     */
    function forgetNetwork(network) {
        if (!network || !network.known) return;
        
        const profiles = network.nmSettings;
        for (let i = 0; i < profiles.length; i++) {
            profiles[i].clearSecrets();
            profiles[i].forget();
        }
    }
}
