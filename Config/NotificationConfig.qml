pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Notification.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property JsonObject card: JsonObject {
      property int maxTextWidth: 300
      property int padding: 8
      property int spacing: 8
      property real radius: 5
      property real borderWidth: 1.5
      property int contentSpacing: 8
      property JsonObject action: JsonObject {
        property int padding: 5
        property int radius: 5
      }
    }
  }
}
