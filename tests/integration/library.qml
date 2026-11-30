import QtQuick
import Quickshell

Item {
    id: root
    property var be: null
    property int phase: 0
    readonly property string studioRoot: Quickshell.env("STUDIO_ROOT") || ""

    Loader {
        id: page
        source: "file://" + encodeURI(root.studioRoot) + "/qml/StudioFallback.qml"
        asynchronous: false
        onLoaded: if (page.item && page.item.page) root.be = page.item.page.backendRef
    }

    function fail(code, message) { console.log("LIB fail: " + message); Qt.exit(code); }

    Timer {
        interval: 1500; running: true; repeat: false
        onTriggered: {
            if (!root.be) { root.fail(10, "backend missing"); return; }
            root.be.saveTheme("Library Theme", false);
            phase = 1; check.start();
        }
    }

    Timer {
        id: check
        interval: 1200; repeat: false
        onTriggered: {
            if (phase === 1) {
                console.log("LIB phase1 count=" + root.be.library.length + " error=" + root.be.libraryError);
                if (root.be.library.length !== 1) { root.fail(11, "save failed"); return; }
                root.be.libraryDuplicate(root.be.library[0]);
                phase = 2;
            } else if (phase === 2) {
                console.log("LIB phase2 count=" + root.be.library.length);
                if (root.be.library.length !== 2) { root.fail(12, "duplicate failed"); return; }
                var target = root.be.library[root.be.library.length - 1];
                root.be.libraryRename(target, "Renamed Theme");
                phase = 3;
            } else if (phase === 3) {
                var names = root.be.library.map(function (p) { return p.split("/").pop(); });
                console.log("LIB phase3 names=" + names.join(","));
                if (names.indexOf("renamed-theme.sstudio.json") === -1) { root.fail(13, "rename failed"); return; }
                var doomed = root.be.library[0];
                root.be.libraryDelete(doomed);
                phase = 4;
            } else if (phase === 4) {
                console.log("LIB phase4 count=" + root.be.library.length);
                Qt.exit(root.be.library.length === 1 ? 0 : 14);
            }
            if (phase > 1) check.start();
        }
    }
}
