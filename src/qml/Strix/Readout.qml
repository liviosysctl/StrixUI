// What a chart says about the place one is on: the figure, and under it what it is of. A small plate that stands
// out of the card; it takes no presses. GlowLine and Bars bring their own.
//   Readout { x: at - width / 2; text: "2 kB/s"; note: "now" }
import QtQuick

Surface {
    id: root

    property string text
    property string note

    elevation: "window"
    radius: Theme.radiusMd
    // It lies over a line that moves, so it is a plate and not glass
    tint: Theme.mix(Theme.surface, Theme.text, 0.17)
    implicitWidth: Math.max(figure.implicitWidth, words.visible ? words.implicitWidth : 0) + 2 * Theme.space3
    implicitHeight: words.y + (words.visible ? words.height : 0) + Theme.space1 + 1
    width: implicitWidth
    height: implicitHeight

    Label { id: figure; x: Theme.space3; y: Theme.space1; text: root.text; textStyle: "heading"; lineHeight: 21 }
    Label { id: words; visible: root.note !== ""; x: Theme.space3; y: figure.y + figure.height; text: root.note; textStyle: "micro"; font.weight: Font.Normal; color: Theme.mix(Theme.textMuted, Theme.text, 0.5) }
}
