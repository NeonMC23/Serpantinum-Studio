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
        console.log("IT fail: " + message);
        Qt.exit(code);
    }

    Timer {
        interval: 1500; running: true; repeat: false
        onTriggered: {
            if (!root.be) { root.fail(10, "backend not available"); return; }
            if (root.be.capabilities.readOnly) { root.fail(11, "unexpected read-only mode: " + root.be.capabilities.reason); return; }
            root.be.setRole("kb", "background", "#112233");
            root.be.applyModule("kb");
            root.phase = 1;
            applyCheck.start();
        }
    }

    Timer {
        id: applyCheck
        interval: 2500; repeat: false
        onTriggered: {
            var doc = null;
            try { doc = JSON.parse(root.be.settingsText); } catch (e) { root.fail(12, "settings unreadable"); return; }
            var applied = !!(doc.bar && doc.bar.moduleStyles && doc.bar.moduleStyles.kb
                && doc.bar.moduleStyles.kb.background === "#112233");
            console.log("IT phase1 outcome=" + root.be.lastOutcome + " applied=" + applied + " snapshots=" + root.be.snapshots.length);
            if (!applied || root.be.lastOutcome !== "verified") { root.fail(13, "apply was not verified"); return; }
            root.phase = 2;
            root.be.revertLast();
        }
    }

    Timer {
        id: revertWatch
        interval: 1200; repeat: false
        onTriggered: {
            var doc = null;
            try { doc = JSON.parse(root.be.settingsText); } catch (e) { root.fail(14, "settings unreadable after revert"); return; }
            var styles = (doc.bar && doc.bar.moduleStyles) || {};
            var restored = !styles.kb || styles.kb.background !== "#112233";
            console.log("IT revert outcome=" + root.be.lastOutcome + " restored=" + restored);
            Qt.exit(restored && root.be.lastOutcome === "verified" ? 0 : 15);
        }
    }

    Connections {
        target: root.be
        ignoreUnknownSignals: true
        function onLastOutcomeChanged() {
            if (root.phase === 2 && root.be.lastOutcome === "verified") revertWatch.start();
        }
    }
}
