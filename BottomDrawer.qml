// /home/ateebamateen/shell/BottomDrawer.qml

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: bottomDrawer
    signal requestOpen
    signal requestClose

    width: parent.width
    height: parent.height
    // y: 0
    visible: false

    property real dragOffset: parent ? parent.height : 0

    y: dragOffset
    //properties of the item with id=bottomDrawer
    property bool animating: false
    property bool shown: false

    Component.onCompleted: {
        bottomDrawer.y = +parent.height;
        bottomDrawer.visible = true;
        bottomDrawer.animating = true;
    }
    onShownChanged: {
        bottomDrawer.y = shown ? 0 : +parent.height;
        console.log("shown changed to: " + shown);
    }

    Rectangle {
        anchors.fill: parent
        color: "#C51e2e80"
    }

    //this was for debugging purposes. TO click on the screen to show/hide, we will handle this with a lisgd gesture
    MouseArea {
        // onClicked: panel.shown = !panel.shown

        anchors.fill: parent
    }

    Connections {
        target: parent
        function onHeightChanged(): void {
            if (!bottomDrawer.shown && bottomDrawer.animating) {
                bottomDrawer.animating = false;
                bottomDrawer.y = parent.height;
                bottomDrawer.animating = true;
            }
        }
      }

      // this flickable right now is only for testing purposes to mimic android notification shade behaviour where scrolling the notification scroll area up doesn't trigger the closing of notification shade until the scroll area has reached its bottom.
      // Currently, this flickable code is making it *too easy* to accidentally close the drawer, we need a stricter threshold kinda thing after the flickable has reached its beginning so normal scrolling doesn't accidentally keeps closing on reaching the top of scrollable area. #TODO

    // Flickable {
    //     id: contentFlickable
    //     anchors.fill: parent
    //     contentHeight: contentColumn.height
    //     clip: true
    //
    //     Column {
    //         id: contentColumn
    //         width: parent.width
    //
    //         Repeater {
    //             model: 20
    //             Rectangle {
    //                 width: parent.width
    //                 height: 80
    //                 color: index % 2 === 0 ? "#AA1e1e2e" : "#AA2e1e3e"
    //             }
    //         }
    //     }
    //
    //     onAtYBeginningChanged: {
    //         if (atYBeginning && moving) {
    //             bottomDrawer.requestClose();
    //         }
    //     }
    // }

    function dragTo(distance): void {
        animating = false;

        dragOffset = Math.max(0, parent.height - distance);
    }

    function finishDrag(distance): void {
        animating = true;

        const threshold = parent.height / 2;

        if (distance > threshold) {
            dragOffset = 0;
            requestOpen();
        } else {
            dragOffset = parent.height;
            requestClose();
        }
    }

    IpcHandler {

        target: "bottomDrawer"
        function open(): void {
            bottomDrawer.requestOpen();
        }
        function close(): void {
            bottomDrawer.requestClose();
        }
        function toggle(): void {
            bottomDrawer.shown ? bottomDrawer.requestClose() : bottomDrawer.requestOpen();
        }
    }
    Behavior on y {
        enabled: bottomDrawer.animating

        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }
}
