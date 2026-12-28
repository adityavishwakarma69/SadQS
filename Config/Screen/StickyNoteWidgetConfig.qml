pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./StickyNoteWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 300
    property int height: 220
    property real radius: 16
    property int borderWidth: 2
    property int titleX: 14
    property int titleY: 12
    property int titleFontSize: 14
    property int contentMargin: 14
    property int fontSize: 14
    property int saveDelay: 500
  }
}
