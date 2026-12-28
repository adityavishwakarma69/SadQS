pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import QtQuick
import Theme
import Config as C

Row {
  id: root
  leftPadding: C.BarConfig.adapter.widget.padding.x
  rightPadding: C.BarConfig.adapter.widget.padding.x
  topPadding: C.BarConfig.adapter.widget.padding.y
  bottomPadding: C.BarConfig.adapter.widget.padding.y
  spacing: C.BarConfig.adapter.widget.innerMargin.x
  visible: SystemTray.items.values.length > 0
  Repeater {
    id: repeater
    model: SystemTray.items
    IconImage {
      id: icon
      required property var modelData
      source: modelData.icon
      implicitSize: C.CommonConfig.adapter.iconSizeSmall
      QsMenuAnchor {
        id: menu
        menu: icon.modelData.menu
        anchor.window: QsWindow.window
      }
      MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
          if (mouse.button === Qt.RightButton) {
            menu.anchor.rect.x = mapToItem(null, 0, 0).x
            menu.anchor.rect.y = mapToItem(null, 0, 0).y + icon.height
            menu.open()
          }
          else {
            icon.modelData.activate()
          }
        }
      }
    }
  }
}
