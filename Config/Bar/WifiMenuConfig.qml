pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./WifiMenu.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 150
    property int height: 200
    property int itemSpacing: 5
    property int contentMargin: 10
    property real radius: 5
    property real borderWidth: 1.5
  }
}
