// Where the data of a view comes from and how fresh it is, once under its title:
//   Source { service: "Beszel" }                                    live: the mark breathes
//   Source { service: "Forgejo"; status: "stale"; time: "11:32" }    as of 11:32
//   Source { service: "Incus"; status: "offline"; time: "11:32" }    unreachable, as of 11:32
import QtQuick

Row {
    id: root

    property string service
    property string status: "live"
    property string time

    readonly property color ink: status === "offline" ? Theme.warning : Theme.textMuted

    spacing: 6

    Item {
        width: 5
        height: 5
        anchors.verticalCenter: parent.verticalCenter
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: root.status === "live" ? Theme.textMuted : root.status === "offline" ? Theme.warning : "transparent"
            border.width: root.status === "stale" ? Theme.lineHair : 0
            border.color: Theme.textFaint
            property real breath: 1
            opacity: root.status === "live" && !Theme.reducedMotion ? breath : 1
            SequentialAnimation on breath {
                running: root.status === "live" && !Theme.reducedMotion
                loops: Animation.Infinite
                NumberAnimation { from: 1; to: 0.35; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
                NumberAnimation { from: 0.35; to: 1; duration: Theme.durLoop; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeInOut }
            }
        }
    }
    Label { text: root.service; textStyle: "caption"; font.weight: Font.DemiBold; color: root.status === "offline" ? Theme.warning : Theme.text; anchors.verticalCenter: parent.verticalCenter }
    Label {
        text: root.status === "live" ? "live" : root.status === "offline" ? "unreachable, as of" : "as of"
        textStyle: "caption"
        color: root.ink
        anchors.verticalCenter: parent.verticalCenter
    }
    Label { visible: root.status !== "live"; text: root.time; textStyle: "code"; font.pixelSize: 12; color: Theme.textFaint; anchors.verticalCenter: parent.verticalCenter }
}
