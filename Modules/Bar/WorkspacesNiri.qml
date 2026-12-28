import QtQuick
import Modules.Common
import Services
import Theme
import Config as C

Row {
  leftPadding: C.BarConfig.adapter.widget.padding.x
  rightPadding: C.BarConfig.adapter.widget.padding.x
  topPadding: C.BarConfig.adapter.widget.padding.y
  bottomPadding: C.BarConfig.adapter.widget.padding.y
  Repeater {
    model: NiriSvc.workspaces
    StyledText {
      id: delegateRoot
      required property var model
      text: model.index
      //visible: model.index < NiriSvc.workspaces.count
      color: model.isFocused ? Colors.adapter.cPrimary : Colors.adapter.cOnSurface
      font.pixelSize: TypographyConfig.adapter.size.normal
      leftPadding: C.BarConfig.adapter.widget.innerMargin.x
      rightPadding: C.BarConfig.adapter.widget.innerMargin.x
      horizontalAlignment: Text.AlignHCenter

      MouseArea {
        anchors.fill: parent
        onClicked: NiriSvc.focusWorkspaceById(delegateRoot.model.id)
      }
    }
  }
}
