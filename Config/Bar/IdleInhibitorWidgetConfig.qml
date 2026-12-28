pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./IdleInhibitorWidget.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int iconSize: 15
  }
}
