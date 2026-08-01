// /home/ateebam/Projects/convertible-shell/TopCurtain.qml

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    // handle some edge case here

    id: topCurtain

    //properties of the item with id=topCurtain
    property bool animating: false
    property bool shown: false
    property real dragOffset: 0

    signal requestOpen()
    signal requestClose()

    function dragTo(distance) {
        animating = false;
        dragOffset = Math.max(0, Math.min(parent.height, distance));
    }

    function finishDrag(distance) {
        animating = true;
        const threshold = parent.height / 3;
        if (distance > threshold) {
            dragOffset = parent.height;
            requestOpen();
            // topCurtain.y = 0;
            console.log(`you dragged finger more than the threshold so we opened the curtain and set the y=0`);
            console.log(`Parent height right now is = ${parent.height}`);
        } else if (distance < threshold) {
            dragOffset = 0;
            requestClose();
            console.log(`you dragged finger less than the threshold`);
        } else {
            // dragOffset = 0;
            // y = 0;
            // requestClose();
            console.log(`the dragged distance was neither >< than the threshold`);
        }
    }

    width: parent.width
    height: parent.height
    // y: 0
    visible: false
    y: -parent.height + dragOffset
    Component.onCompleted: {
        console.log(`Curtain is completed loaded`);
        console.log(`Parent height when component completed = ${parent.height}`);
        topCurtain.y = -parent.height;
        topCurtain.visible = true; //why are we making it true on just completion?
        topCurtain.animating = true;
    }
    onShownChanged: {
        topCurtain.y = shown ? 0 : -parent.height;
        console.log("y is now: " + topCurtain.y);
    }

    Rectangle {
        anchors.fill: parent
        color: "#CC1e1e2e"

        Text {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            text: `height: ${topCurtain.height}`
            color: "white"
            font.pixelSize: 24
        }

    }

    //this was for debugging purposes. TO click on the screen to show/hide, we will handle this with a lisgd gesture
    MouseArea {
        // onClicked: panel.shown = !panel.shown

        anchors.fill: parent
    }

    Connections {
        function onHeightChanged() {
            console.log(`parent.height changed → ${parent.height} | shown: ${topCurtain.shown} | y: ${topCurtain.y}`);
            if (topCurtain.shown) {
                topCurtain.animating = false;
                topCurtain.y = 0;
                topCurtain.animating = true;
            } else if (topCurtain.animating) {
                topCurtain.animating = false;
                topCurtain.y = -parent.height;
                topCurtain.animating = true;
            }
        }

        target: parent
    }

    IpcHandler {
        function open() {
            topCurtain.requestOpen();
        }

        function close() {
            topCurtain.requestClose();
        }

        function toggle() {
            topCurtain.shown ? topCurtain.requestClose() : topCurtain.requestOpen();
        }

        target: "topCurtain"
    }

    Behavior on y {
        enabled: topCurtain.animating

        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }

    }

}
