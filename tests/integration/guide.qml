import QtQuick
import Quickshell

PanelWindow {
    id: win
    screen: Quickshell.screens[0]
    implicitWidth: 1280
    implicitHeight: 820
    color: "#101713"
    visible: true

    Item {
        id: surface
        anchors.fill: parent
        Loader {
            id: guide
            anchors.fill: parent
            source: "file://" + encodeURI(Quickshell.env("GUIDE_ROOT")) + "/src/quickshell/guide/GuidePopup.qml"
            asynchronous: false
            onLoaded: { item.visible = true; openTimer.start(); }
        }
    }

    Timer {
        id: openTimer
        interval: 700; repeat: false
        onTriggered: {
            var g = guide.item;
            if (!g) { Qt.exit(3); return; }
            var barIdx = -1, subIdx = -1;
            for (var i = 0; i < g.tabsModel.length; i++) {
                if (g.tabsModel[i].key === "bar") {
                    barIdx = i;
                    var subs = g.tabsModel[i].subtabs || [];
                    for (var s = 0; s < subs.length; s++) if (subs[s].key === "studio_appearance") subIdx = s;
                }
            }
            console.log("GUIDE bar=" + barIdx + " appearance=" + subIdx + " tabs=" + g.tabsModel.length);
            if (barIdx < 0 || subIdx < 0) { Qt.exit(4); return; }
            g.currentTab = barIdx;
            g.expandedTab = barIdx;
            g.currentSubTab = subIdx;
            shot.start();
        }
    }

    Timer {
        id: shot
        interval: 2500; repeat: false
        onTriggered: surface.grabToImage(function (r) {
            var target = Quickshell.env("GUIDE_SHOT");
            console.log("GUIDE shot " + (target ? r.saveToFile(target) : false));
            Qt.exit(0);
        });
    }
}
