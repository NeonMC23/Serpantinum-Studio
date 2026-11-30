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

    function fail(code, message) {
        console.log("CR fail: " + message);
        Qt.exit(code);
    }

    Timer {
        interval: 1500; running: true; repeat: false
        onTriggered: {
            if (!root.be) { root.fail(10, "backend not available"); return; }
            if (!root.be.interrupted) { root.fail(11, "journal was not detected"); return; }
            root.phase = 1;
            root.be.recoverInterrupted();
        }
    }

    Timer {
        id: checkTimer
        interval: 900; repeat: false
        onTriggered: {
            var doc = null;
            try { doc = JSON.parse(root.be.settingsText); } catch (e) { root.fail(12, "settings unreadable"); return; }
            var styles = (doc.bar && doc.bar.moduleStyles) || {};
            var restored = !styles.kb || styles.kb.background !== "#112233";
            console.log("CR outcome=" + root.be.lastOutcome + " restored=" + restored);
            Qt.exit(restored && root.be.lastOutcome === "verified" ? 0 : 13);
        }
    }

    Connections {
        target: root.be
        ignoreUnknownSignals: true
        function onLastOutcomeChanged() {
            if (root.phase === 1 && root.be.lastOutcome === "verified") checkTimer.start();
        }
    }
}
