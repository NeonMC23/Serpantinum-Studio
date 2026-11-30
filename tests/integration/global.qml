import QtQuick
import Quickshell

Item {
    id: root
    property var be: null
    readonly property string studioRoot: Quickshell.env("STUDIO_ROOT") || ""
    Loader {
        id: page
        source: "file://" + encodeURI(root.studioRoot) + "/qml/StudioFallback.qml"
        asynchronous: false
        onLoaded: if (page.item && page.item.page) root.be = page.item.page.backendRef
    }
    Timer {
        interval: 1500; running: true; repeat: false
        onTriggered: {
            if (!root.be) { console.log("GL fail: no backend"); Qt.exit(10); return; }
            root.be.setGlobal("height", 44);
            root.be.setGlobal("radius", 12);
            root.be.applyGlobal();
            check.start();
        }
    }
    Timer {
        id: check; interval: 2500; repeat: false
        onTriggered: {
            var doc = null;
            try { doc = JSON.parse(root.be.settingsText); } catch (e) { Qt.exit(11); }
            var ok = doc.bar.height === 44 && doc.theme.borderRadius === 12;
            console.log("GL outcome=" + root.be.lastOutcome + " ok=" + ok);
            Qt.exit(ok && root.be.lastOutcome === "verified" ? 0 : 12);
        }
    }
}
