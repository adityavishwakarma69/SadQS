pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import Config as C

Singleton {
  id: root

  property real cpu: 0
  property real memory: 0
  property real disk: 0
  property real temperature: 0
  property var updates: []
  property string updateError: ""
  readonly property bool checkingUpdates: updateCheck.running
  property var lastCpu: null

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: {
      const values = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
      const total = values.reduce((sum, value) => sum + value, 0)
      const idle = values[3] + values[4]
      if (root.lastCpu && total > root.lastCpu.total)
        root.cpu = 1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total)
      root.lastCpu = { total: total, idle: idle }
    }
  }

  FileView {
    id: memoryFile
    path: "/proc/meminfo"
    onLoaded: {
      const get = key => Number(text().match(new RegExp(key + ":\\s+(\\d+)"))?.[1] ?? 0)
      const total = get("MemTotal")
      if (total > 0) root.memory = 1 - get("MemAvailable") / total
    }
  }

  Process {
    id: extraStats
    running: true
    command: ["sh", "-c", `
      df -P / | awk 'NR==2 { print $5 + 0 }'
      for d in /sys/class/hwmon/hwmon*; do
        case $(cat $d/name) in coretemp|k10temp|zenpower) cat $d/temp1_input; break ;; esac
      done
    `]
    stdout: StdioCollector {
      onStreamFinished: {
        const [disk, temperature] = text.trim().split("\n")
        root.disk = Number(disk) / 100
        root.temperature = Number(temperature ?? 0) / 1000
      }
    }
  }

  Process {
    id: updateCheck
    running: true
    command: ["sh", "-c", "xbps-install -Mun || echo FAILED"]
    stdout: StdioCollector {
      onStreamFinished: {
        const output = text.trim().split("\n").filter(line => line)
        const failed = output.includes("FAILED")
        root.updateError = failed ? "Check failed" : ""
        root.updates = failed ? [] : output.map(line => line.split(" ")[0])
      }
    }
  }

  Timer {
    interval: C.SystemStatisticsConfig.adapter.pollInterval
    running: true
    repeat: true
    onTriggered: {
      statFile.reload()
      memoryFile.reload()
      if (!extraStats.running) extraStats.running = true
    }
  }

  Timer {
    interval: C.SystemStatisticsConfig.adapter.updateCheckInterval
    running: true
    repeat: true
    onTriggered: if (!updateCheck.running) updateCheck.running = true
  }

  function refreshUpdates(): void {
    if (!updateCheck.running) updateCheck.running = true
  }
}
