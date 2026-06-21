import QtQuick
import QtQuick.Controls
import Quickshell.Io
import Quickshell

PanelWindow {
    id: contextMenu
    property string appId: modelData.appId
    anchors.top: parent.top
    color: "#00ffffff"
    FileView {
        id: pinnedFile
        path: Qt.resolvedUrl("/home/wolium/.config/quickshell/modules/dock/PinnedApps.json")
        blockLoading: true
        preload: true

        JsonAdapter {
            id: jsonAdapter
            // <- tutaj definiujesz strukturę JSON
            property list<string> pinned: []
        }

        // Autozapis jak coś się zmieni
        onAdapterUpdated: writeAdapter()
    }

    // Czy aplikacja jest przypięta?
    property bool isPinned: jsonAdapter.pinned.includes(appId)

    MenuItem {
        text: buttonWrapper.isHovered ? isPinned ? "❌ Odepnij" : "📌 Przypnij" : ""
        onTriggered: {
            var list = jsonAdapter.pinned
            console.info("aplikacja " + appId)
            if (isPinned) {
                // usuń appId
                list = list.filter(x => x !== appId)
            } else {
                // dodaj appId
                list.push(appId)
            }

            jsonAdapter.pinned = list    // <- nadpisanie listy
            pinnedFile.writeAdapter()    // <- zapis do pliku
        }
    }
}
