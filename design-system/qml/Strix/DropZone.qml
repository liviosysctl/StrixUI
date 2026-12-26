// A place for files: they are pulled into it from any window, or chosen. The light at its lower edge comes
// towards what is pulled over it. While the files are taken they stand in it, each with how far it is.
//   DropZone { onTaken: urls => store.add(urls); onAsked: picker.open()
//              files: store.files; onCleared: store.clear() }       // [{ name: "lease.pdf", share: 0.4 }]
// It opens no window of its own: `asked` says that the person wants to choose.
import QtQuick
import QtQuick.Shapes
import QtQuick.Templates as T

T.AbstractButton {
    id: control

    /// What is taken: { name, share }, share from 0 to 1
    property var files: []
    /// What clears the list again
    property string again: "Once more"
    signal taken(list<url> urls)
    signal asked()
    signal cleared()

    readonly property bool full: files.length > 0
    readonly property bool over: drop.containsDrag
    readonly property bool lit: over || visualFocus || !full && hovered

    text: "Drop files here, or choose them"
    implicitWidth: 420
    implicitHeight: 190
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    onClicked: if (!full) control.asked()

    Accessible.role: Accessible.Button
    Accessible.name: text

    HoverHandler { enabled: !control.full; cursorShape: Qt.PointingHandCursor }

    DropArea {
        id: drop
        anchors.fill: parent
        keys: ["text/uri-list"]
        onDropped: event => {
            event.accept(Qt.CopyAction)
            control.taken(event.urls)
        }
    }

    background: Item {
        // The light: it lies at the lower edge and comes to where the files are held
        Lit {
            id: light
            aimed: false
            answers: false
            radius: Theme.radiusLg
            from: Qt.point(control.over ? drop.drag.x : width / 2, control.over ? drop.drag.y : height + Theme.space1)
            edge: 0
            lies: control.over ? 4.2 : control.lit ? 2.6 : 0.9
            dust: lies
            Behavior on from { enabled: !Theme.reducedMotion; PropertyAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
            Behavior on lies { NumberAnimation { duration: Theme.durSlow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: control.lit ? Theme.accentText : Theme.alpha(Theme.light, 0.38)
                Behavior on strokeColor { ColorAnimation { duration: Theme.durBase; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easeOut } }
                strokeWidth: Theme.lineHair
                strokeStyle: ShapePath.DashLine
                dashPattern: [5, 4]
                fillColor: "transparent"
                PathRectangle { x: 0.5; y: 0.5; width: control.width - 1; height: control.height - 1; radius: Theme.radiusLg }
            }
        }
        FocusRing { target: control; targetRadius: Theme.radiusLg }
    }

    contentItem: Item {
        Column {
            anchors.centerIn: parent
            visible: !control.full
            spacing: Theme.space2
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: "upload"
                size: 2 * Theme.icon
                hovered: control.lit
                color: Theme.textMuted
            }
            Label {
                text: control.text
                color: control.lit ? Theme.text : Theme.textMuted
                Behavior on color { ColorAnimation { duration: Theme.durBase } }
            }
        }
        Column {
            anchors { fill: parent; leftMargin: Theme.space6; rightMargin: Theme.space6; topMargin: Theme.space4; bottomMargin: Theme.space3 }
            visible: control.full
            spacing: Theme.space2
            ListView {
                width: parent.width
                height: parent.height - anew.height - parent.spacing
                clip: contentHeight > height
                // Few stand in the middle
                topMargin: Math.max(0, (height - contentHeight) / 2)
                model: control.files
                reuseItems: true
                delegate: Item {
                    id: file
                    required property var modelData
                    width: ListView.view.width
                    height: Theme.control
                    Icon { id: sign; name: "file"; anchors.verticalCenter: parent.verticalCenter }
                    Label {
                        anchors { left: sign.right; right: far.left; margins: Theme.space3; verticalCenter: parent.verticalCenter }
                        text: file.modelData.name
                        elide: Text.ElideMiddle
                    }
                    Ruler {
                        id: far
                        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                        width: 96
                        height: Theme.space3
                        still: 1
                        high: file.modelData.share
                    }
                }
            }
            Button { id: anew; anchors.horizontalCenter: parent.horizontalCenter; variant: "quiet"; text: control.again; onClicked: control.cleared() }
        }
    }
}
