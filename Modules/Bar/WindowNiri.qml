import QtQuick
import Modules.Common
import Quickshell.Widgets
import Services
import Theme
import Config as C

Row {
  leftPadding: C.BarConfig.adapter.widget.padding.x
  rightPadding: C.BarConfig.adapter.widget.padding.x
  topPadding: C.BarConfig.adapter.widget.padding.y
  bottomPadding: C.BarConfig.adapter.widget.padding.y
  spacing: C.BarConfig.adapter.widget.innerMargin.x
  IconImage {
    source: NiriSvc.focusedWindow?.iconPath ? "image://icon/" + NiriSvc.focusedWindow.iconPath : ""
    visible: source !== ""
    implicitSize: C.CommonConfig.adapter.iconSizeSmall

  }
  StyledText {
    text: NiriSvc.focusedWindow?.title?? ""
    width: Math.min(implicitWidth, C.BarConfig.adapter.windowTitleMaxWidth)
    elide: Text.ElideRight
  }
}
