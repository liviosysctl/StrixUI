// Chips that belong together in the top bar: they stand side by side on the frame, without a plate of
// their own (`plate: false`). A chip that is hidden takes its place with it.
//   ChipGroup {
//       Chip { plate: false; iconName: "wifi"; text: "eduroam" }
//       Chip { plate: false; iconName: "volume-2"; text: "40%" }
//   }
import QtQuick

Item {
    default property alias chips: row.data

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.control

    Row {
        id: row
        height: parent.height
    }
}
