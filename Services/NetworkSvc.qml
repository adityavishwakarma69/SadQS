pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import Config as C

Singleton {
  id: root
  property string primaryInterface: ""
  property var primaryDevice: Networking.devices.values.find(d => d.name === primaryInterface)
  property bool pending: false

  function refresh() {
    if (fetchPrimary.running) pending = true
    else fetchPrimary.running = true
  }

  Process {
    running: true
    command: ["ip", "monitor", "route"]
    // start(), not restart(): a stream of events can't keep postponing it
    stdout: SplitParser { onRead: debounce.start() }
  }

  Timer {
    id: debounce
    interval: C.BarConfig.adapter.network.routePollInterval
    onTriggered: root.refresh()
  }

  Process {
    id: fetchPrimary
    running: true
    command: ["ip", "route", "get", "1.1.1.1"]
    stdout: StdioCollector {
      onStreamFinished: root.primaryInterface = this.text.match(/\bdev (\S+)/)?.[1] ?? ""
    }
    onRunningChanged: {
      if (root.pending) {
        root.pending = false
        Qt.callLater(root.refresh)
      }
    }
  }
}
