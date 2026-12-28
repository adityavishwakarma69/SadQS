import QtQuick
import Quickshell
import Quickshell.Io
import Theme
import Config as C

Rectangle {
  id: root
  implicitWidth: C.StickyNoteWidgetConfig.adapter.width
  implicitHeight: C.StickyNoteWidgetConfig.adapter.height
  radius: C.StickyNoteWidgetConfig.adapter.radius
  color: Colors.fromJson(Colors.adapter.cTertiaryContainerAlpha)
  border.width: C.StickyNoteWidgetConfig.adapter.borderWidth
  border.color: edit.activeFocus ? Colors.adapter.cTertiary : Colors.adapter.cOutlineVariant

  property bool ready: false

  FileView {
    id: file
    path: Quickshell.env("HOME") + "/.cache/quickshell/sticky-note.txt"
    watchChanges: true          // keeps notes on other monitors in sync
    printErrors: false
    onFileChanged: reload()
    onLoaded: {
      if (!edit.activeFocus || !root.ready) edit.text = text()
      root.ready = true
    }
    onLoadFailed: root.ready = true   // no note saved yet
  }

  Timer {
    id: save
    interval: C.StickyNoteWidgetConfig.adapter.saveDelay
    onTriggered: file.setText(edit.text)
  }

  Text {
    id: title
    x: C.StickyNoteWidgetConfig.adapter.titleX
    y: C.StickyNoteWidgetConfig.adapter.titleY
    text: "Note"
    color: Colors.adapter.cTertiary
    font.pixelSize: C.StickyNoteWidgetConfig.adapter.titleFontSize
    font.bold: true
  }

  Flickable {
    id: view
    anchors { top: title.bottom; left: parent.left; right: parent.right; bottom: parent.bottom; margins: C.StickyNoteWidgetConfig.adapter.contentMargin }
    clip: true
    contentHeight: edit.height

    TextEdit {
      id: edit
      width: view.width
      height: Math.max(view.height, contentHeight)
      wrapMode: TextEdit.Wrap
      textFormat: TextEdit.PlainText
      selectByMouse: true
      color: Colors.adapter.cOnTertiaryContainer
      font.pixelSize: C.StickyNoteWidgetConfig.adapter.fontSize

      onTextChanged: if (root.ready && activeFocus) save.restart()

      // keep the cursor in view
      onCursorRectangleChanged: {
        if (cursorRectangle.y < view.contentY)
          view.contentY = cursorRectangle.y
        else if (cursorRectangle.y + cursorRectangle.height > view.contentY + view.height)
          view.contentY = cursorRectangle.y + cursorRectangle.height - view.height
      }

      Text {
        visible: edit.text === ""
        text: "Write something..."
        font: edit.font
        color: Colors.adapter.cOutline
      }
    }
  }
}
