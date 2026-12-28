pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./NotificationWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int iconSize: 15
    property int badgeSize: 16
    property int badgeMaxCount: 9
  }
}
