pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Common.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int radius: 12
    property int spacing: 8
    property int padding: 2
    property int iconSizeSmall: 15
    property JsonObject overlay: JsonObject {
      property int width: 400
      property int height: 600
    }
    property JsonObject slider: JsonObject {
      property int width: 60
      property int height: 4
    }
  }
}
