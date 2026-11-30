import QtQuick
import Quickshell

PanelWindow {
    id: win
    screen: Quickshell.screens[0]
    implicitWidth: 1280
    implicitHeight: 820
    color: "#101713"
    visible: true

    property var page: null
    property int step: 0
    readonly property var names: ["01-overview", "02-global", "03-modules", "04-themes", "05-advanced"]

    Item {
        id: surface
        anchors.fill: parent
        Loader {
            id: loader
            anchors.fill: parent
            source: "file://" + encodeURI(Quickshell.env("STUDIO_ROOT") || "") + "/qml/StudioFallback.qml"
            asynchronous: false
            onLoaded: if (loader.item && loader.item.page) win.page = loader.item.page
        }
    }

    Timer {
        interval: 1800; running: true; repeat: false
        onTriggered: {
            var module = Quickshell.env("STUDIO_MODULE") || "";
            if (module !== "" && win.page && win.page.backendRef) {
                win.page.backendRef.selectedModule = module;
                win.page.backendRef.updatePreviewPalette(module);
            }
            win.capture();
        }
    }

    function capture() {
        if (!surface.grabToImage) { Qt.exit(2); return; }
        if (win.step === 0) { win.page.activeView = 0; }
        else if (win.step === 1) { win.page.activeView = 1; win.page.appearanceSub = 0; }
        else if (win.step === 2) { win.page.activeView = 1; win.page.appearanceSub = 1; }
        else if (win.step === 3) { win.page.activeView = 2; }
        else if (win.step === 4) { win.page.activeView = 3; }

        var target = Quickshell.env("STUDIO_SHOTS") + "/" + win.names[win.step] + ".png";
        surface.grabToImage(function (result) {
            console.log("SHOT " + win.names[win.step] + " " + result.saveToFile(target));
            win.step++;
            if (win.step >= win.names.length) Qt.exit(0);
            else settle.restart();
        });
    }

    Timer {
        id: settle
        interval: 350; repeat: false
        onTriggered: win.capture()
    }
}
