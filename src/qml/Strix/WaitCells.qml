// After an effect From Uiverse.io by JkHuger - https://uiverse.io/JkHuger/ugly-shrimp-50
// MIT License, Copyright (c) JkHuger (JkHuger)
// Waiting in a small place: nine cells the light goes through. In a row, a field or a button it takes the place of
// the symbol, at 16 pixels it is still clear. Its cells lie on whole pixels.
//   WaitCells { width: Theme.icon; running: row.checking }
//   WaitCells { width: Theme.icon; ink: Theme.inkOnLight }      // on a primary button
import QtQuick
import QtQuick.Window

Item {
    id: root

    /// Off, it ends its round and stands
    property bool running: true
    property color ink: Theme.light

    implicitWidth: 52
    implicitHeight: implicitWidth
    Accessible.role: Accessible.Animation
    Accessible.name: "Loading"

    Loop { id: loop; running: root.running; duration: Theme.durLoop }
    ShaderEffect {
        // Worked out in the pixels of the screen. The smaller it is, the less air there is between the cells
        readonly property real dots: Math.max(1, Screen.devicePixelRatio)
        readonly property real room: Math.min(root.width, root.height) * dots
        readonly property real gap: Math.max(1, Math.round(room * Math.min(0.175, 0.115 + room / dots * 0.0012)))
        readonly property real edge: Math.max(1, Math.floor((room - 2 * gap) / 3))
        x: Math.round((root.width - width) / 2 * dots) / dots
        y: Math.round((root.height - height) / 2 * dots) / dots
        width: (3 * edge + 2 * gap) / dots
        height: width
        property real side: 3 * edge + 2 * gap
        property real cell: edge
        property real pitch: edge + gap
        property real radius: Math.min(0.27 * edge, 5 * dots)
        property real way: loop.way
        property color ink: root.ink
        fragmentShader: Qt.resolvedUrl("waitcells.frag.qsb")
    }
}
