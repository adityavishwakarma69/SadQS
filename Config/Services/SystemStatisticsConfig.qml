pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./SystemStatistics.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int pollInterval: 2000
    property int updateCheckInterval: 3600000
  }
}
