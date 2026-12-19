import QtQuick
import QtQuick.Controls
import ObliqueShell 1.0
ToolButton { id: c; property string accessibleName: text; implicitWidth: 58; implicitHeight: 58; hoverEnabled: true; Accessible.name: accessibleName; Accessible.role: Accessible.Button; contentItem: Text { text:c.text; color:Theme.ink; font.pixelSize:25; horizontalAlignment:Text.AlignHCenter; verticalAlignment:Text.AlignVCenter } background: Rectangle { radius:16; color:c.hovered||c.down?Theme.hover: "transparent" } }
