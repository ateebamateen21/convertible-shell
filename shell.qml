// /home/ateebam/Projects/convertible-shell/shell.qml

import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    PanelWindow {
        // Timer {
        //     interval: 1000
        //     running: true
        //     onTriggered: panel.shown = true
        // }

        id: panel

        // property bool shown: false
        property string activePanel: ""

        onActivePanelChanged: {
            topCurtain.shown = activePanel === "top";
            bottomDrawer.shown = activePanel === "bottom";
        }

        anchors.top: true
        implicitWidth: screen.width
        implicitHeight: screen.height
        exclusiveZone: 0
        color: "transparent"

        // this is a very thin strip anchored to the top edge that will handle the sliding in of top curtain
        MultiPointTouchArea {
            id: topEdgeTrigger
            minimumTouchPoints: 1
            maximumTouchPoints: 1
            //for visualising during development. Remove later
            Rectangle {
                anchors.fill: parent
                color: "#ff0000"
                opacity: 0.5
            }

            anchors.top: parent.top
            width: parent.width
            height: 20  // thin strip at top edge

            property real startY: 0

            onPressed: touchPoints => {
                startY = touchPoints[0].y;
            }

            onUpdated: touchPoints => {
                let dragDistance = touchPoints[0].y - startY;
                if (dragDistance > 0) {
                    topCurtain.dragTo(dragDistance);
                }
            }

            onReleased: touchPoints => {
                let dragDistance = touchPoints[0].y - startY;
                topCurtain.finishDrag(dragDistance);
            }
        }

        MultiPointTouchArea {
            id: bottomEdgeTrigger
            minimumTouchPoints: 1
            maximumTouchPoints: 1
            // for visualisation during development
            Rectangle {
                anchors.fill: parent
                color: "#0000ff"
                opacity: 0.5
            }

            anchors.bottom: parent.bottom
            width: parent.width
            height: 20

            property real startY: 0

            onPressed: touchPoints => {
                startY = touchPoints[0].y;
            }

            onUpdated: touchPoints => {
                let dragDistance = startY - touchPoints[0].y;
                // invert because upward drag opens drawer

                if (dragDistance > 0) {
                    bottomDrawer.dragTo(dragDistance);
                }
            }

            onReleased: touchPoints => {
                let dragDistance = startY - touchPoints[0].y;
                bottomDrawer.finishDrag(dragDistance);
            }
        }

        property var inputRegion: Region {
            Region {
                item: topEdgeTrigger
            }
            Region {
                item: bottomEdgeTrigger
            }
        }

        mask: (topCurtain.shown || bottomDrawer.shown) ? null : inputRegion
        // the TopCurtain is the child of this Panel.
        TopCurtain {
            id: topCurtain
            onRequestOpen: {
                bottomDrawer.shown = false;
                topCurtain.shown = true;
            }
            onRequestClose: topCurtain.shown = false
        }

        BottomDrawer {
            id: bottomDrawer
            onRequestOpen: {
                topCurtain.shown = false;
                bottomDrawer.shown = true;
            }
            onRequestClose: bottomDrawer.shown = false
        }
    }
}
