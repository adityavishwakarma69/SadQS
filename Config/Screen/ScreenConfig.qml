pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Screen.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int columnSpacing: 30
    property int padding: 30
  }
}
