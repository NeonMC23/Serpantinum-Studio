import QtQuick
import Quickshell

PanelWindow {
    id: win
    screen: Quickshell.screens[0]
    implicitWidth: 1360
    implicitHeight: 900
    color: "#101713"
    visible: true

    anchors.top: true
    anchors.left: true
    margins.top: 40
    margins.left: 40
    exclusiveZone: 0

    Item {
        id: surface
        anchors.fill: parent
        Loader {
            id: page
            anchors.fill: parent
            source: "file://" + encodeURI(Quickshell.env("STUDIO_ROOT") || "") + "/qml/StudioFallback.qml"
            asynchronous: false
        }
    }

    Timer {
        interval: 2200; running: (Quickshell.env("STUDIO_SHOT") || "") !== ""; repeat: false
        onTriggered: surface.grabToImage(function (result) {
            console.log("STANDALONE shot " + result.saveToFile(Quickshell.env("STUDIO_SHOT")));
            Qt.exit(0);
        })
    }

    Timer {
        interval: Number(Quickshell.env("STUDIO_AUTOCLOSE") || "0"); running: interval > 0; repeat: false
        onTriggered: {
            console.log("STANDALONE auto-close");
            Qt.exit(0);
        }
    }
}
