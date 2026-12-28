pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Powermenu.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int spacing: 15
    property int width: 260
    property int height: 72
    property real radius: 10
    property int borderWidth: 2
    property int textIconBoxWidth: 36
    property int textIconSize: 28
    property int textSize: 20
    property int fadeDuration: 200
    property real closedScale: 0.85
    property int scaleDuration: 250
  }
}
