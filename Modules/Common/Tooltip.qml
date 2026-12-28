pragma ComponentBehavior: Bound
import Modules.Common
import Quickshell
import Quickshell.Networking
import QtQuick
import Services
import Theme
import Config as C

PopupWindow {
  id: root
  implicitWidth: Math.max(1, content.width)
  implicitHeight: Math.max(1, content.height)
  anchor.window: QsWindow.window
  color: "transparent"

  required property string tooltipText

  Rectangle{
    id: content
    implicitHeight: childrenRect.height
    implicitWidth: childrenRect.width
    color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
    StyledText {
      padding: C.TooltipConfig.adapter.textPadding
      text: root.tooltipText?? ""
    }
  }

  function toggle() {visible = !visible}
  function close() {visible = false}
  function open() {visible = true}
} 
