import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: fullBar
    property var backend: null
    property real barHeight: backend ? Number(backend.globalValue("height")) : 40
    property real barRadius: backend ? Number(backend.globalValue("radius")) : 8
    property var moduleIds: backend ? backend.barModules() : []

    implicitHeight: barHeight + 34

    Rectangle {
        id: bar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: Math.max(28, fullBar.barHeight)
        radius: fullBar.barRadius
        color: Qt.alpha(backend ? backend.uiSurface : "#202D25", (backend ? Number(backend.globalValue("opacity")) : 100) / 100)

        Row {
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: fullBar.moduleIds
                delegate: Loader {
                    id: faceLoader
                    property var info: backend ? backend.moduleInfo(modelData) : null
                    readonly property string faceUrl: info && info.face
                        ? "file://" + backend.shellRoot + "/quickshell/" + info.face : ""
                    source: faceUrl
                    asynchronous: false
                    visible: status === Loader.Ready

                    onLoaded: {
                        if (!item) return;
                        var stub = stubMaker.createObject(faceLoader, {
                            "moduleId": modelData,
                            "paletteOverride": backend.styleFor(modelData)
                        });
                        item.widget = stub;
                        item.width = Qt.binding(function () { return item.implicitWidth; });
                        item.height = Qt.binding(function () { return item.implicitHeight; });
                    }
                }
            }
        }
    }

    Label {
        anchors.top: bar.bottom
        anchors.topMargin: 4
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Full bar preview · real faces · not the live bar"
        color: backend ? backend.uiSubtext : "#A1B0A0"
        font.pixelSize: 8
    }

    Component {
        id: stubMaker
        QtObject {
            property string moduleId: ""
            property var paletteOverride: ({})
            property bool isPreview: true
            property bool isCompact: false
            property bool isGrouped: false
            property bool isSolid: false
            property bool distinctPills: false
            property bool moduleActive: true
            property string orientation: "horizontal"
            property var previewState: null
            property bool previewHovered: false
            property bool previewActive: false
            property var barWindow: QtObject {
                property bool startupCascadeFinished: true
                property bool isStartupReady: true
                property bool isDataReady: true
                property bool fastPollerLoaded: true
                property real barOpacity: 1
                property string barPosition: "top"
                function s(v) { return v; }
                function cs(v) { return v; }
            }
            function s(v) { return v; }
            function cs(v) { return v; }
        }
    }
}
