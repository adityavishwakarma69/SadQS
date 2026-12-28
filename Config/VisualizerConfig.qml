pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Visualizer.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int barRadius: 3
    property int barSpacing: 5
    property int retryInterval: 2000
    property int height: 300
    property int minimumBarHeight: 1
    property int inputScale: 1000
  }
}
