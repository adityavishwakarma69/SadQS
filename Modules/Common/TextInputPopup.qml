import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Modules.Common
import Theme
import Config as C

Overlay {
  id: root
  implicitWidth: Math.max(1, container.width)
  implicitHeight: Math.max(1, container.height)
  color: "transparent"

  property string title: ""
  required property string placeholderText
  property var echoMode: TextInput.Normal
  signal returnValue(value: string)
  signal cancel()

  Rectangle {
    id: container
    color: Colors.adapter.cSurface
    border.width: C.TextInputPopupConfig.adapter.borderWidth
    border.color: Colors.adapter.cOutline
    radius: C.TextInputPopupConfig.adapter.radius
    implicitWidth: cols.width + cols.anchors.margins * 2
    implicitHeight: cols.height + cols.anchors.margins * 2
    ColumnLayout {
      id: cols
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.margins: C.TextInputPopupConfig.adapter.contentMargin
      spacing: anchors.margins
      StyledText {
        visible: !(root.labelText === "")
        text: root.title
        font.pixelSize: TypographyConfig.adapter.size.normal
        Layout.maximumWidth: (Screen.width - C.TextInputPopupConfig.adapter.maxMargins)
        wrapMode: Text.Wrap
      }
      TextField {
        id: inputField
        focus: root.visible
        echoMode: root.echoMode
        Layout.fillWidth: true
        placeholderText: root.placeholderText
        font.pixelSize: TypographyConfig.adapter.size.normal
        color: Colors.adapter.cOnSurface
        background: Rectangle {
          color: Colors.adapter.cSurfaceContainer
          radius: C.TextInputPopupConfig.adapter.fieldRadius
        }
        Keys.onEscapePressed: {
          clear()
          root.cancel()
        }
        Keys.onReturnPressed: {
          root.returnValue(this.text)
          clear()
        }
      }
    }
  }
}
