pragma Singleton

import Quickshell.Io

FileView {
  path: Qt.resolvedUrl("./Typography.json")
  blockLoading: true
  watchChanges: true
  onFileChanged: reload()

  adapter: JsonAdapter {
    property string family: "JetBrains Mono Nerd Font"
    property JsonObject size: JsonObject {
      property int small: 10
      property int normal: 13
      property int large: 15
      property int huge: 24
    }
  }
}
