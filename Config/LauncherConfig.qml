pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Launcher.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int width: 300
    property int height: 300
    property real borderWidth: 1.5
    property real closedScale: 0.2
    property int animationDuration: 150
    property JsonObject content: JsonObject {
      property int margin: 5
      property int padding: 5
      property real radius: 5
    }
    property JsonObject field: JsonObject {
      property int padding: 5
      property real radius: 5
    }
    property int iconSize: 25
    property real radius: 10
  }
}
