pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Tooltip.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property int textPadding: 5
  }
}
