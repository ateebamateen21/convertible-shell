// /home/ateebamateen/shell/TopCurtain.qml

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: topCurtain

    width: parent.width
    height: parent.height
    // y: 0
    visible: false
    signal requestOpen
    signal requestClose

    //properties of the item with id=topCurtain
    property bool animating: false
    property bool shown: false
    property real dragOffset: 0
    y: -parent.height + dragOffset
    Component.onCompleted: {
        topCurtain.y = -parent.height;
        topCurtain.visible = true;
        topCurtain.animating = true;
    }
    onShownChanged: {
        topCurtain.y = shown ? 0 : -parent.height;
        console.log("shown changed to: " + shown);
    }

    Rectangle {
        anchors.fill: parent
        color: "#CC1e1e2e"
    }

    //this was for debugging purposes. TO click on the screen to show/hide, we will handle this with a lisgd gesture
    MouseArea {
        // onClicked: panel.shown = !panel.shown

        anchors.fill: parent
    }

    Connections {
        target: parent
        function onHeightChanged(): void {
            if (!topCurtain.shown && topCurtain.animating) {
                topCurtain.animating = false;
                topCurtain.y = -parent.height;
                topCurtain.animating = true;
            }
        }
    }

    function dragTo(distance): void {
        animating = false;
        dragOffset = Math.max(0, Math.min(parent.height, distance));
    }

    function finishDrag(distance): void {
        animating = true;

        const threshold = parent.height / 3;

        if (distance > threshold) {
            dragOffset = parent.height;
            requestOpen();
        } else {
            dragOffset = 0;
            requestClose();
        }
    }
    IpcHandler {
        target: "topCurtain"
        function open(): void {
            topCurtain.requestOpen();
        }
        function close(): void {
            topCurtain.requestClose();
        }
        function toggle(): void {
            topCurtain.shown ? topCurtain.requestClose() : topCurtain.requestOpen();
        }
    }
    Behavior on y {
        enabled: topCurtain.animating

        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }
}
