import QtQuick
import Quickshell.Io
import Theme

Rectangle {
  id: root
  implicitWidth: 300
  implicitHeight: col.implicitHeight + 28
  radius: 16
  color: Colors.cSurfaceContainerAlpha
  border.width: 2
  border.color: Colors.cOutlineVariant

  property real cpu: 0
  property real mem: 0
  property real disk: 0
  property real temp: 0
  property var updates: []
  property string updateError: ""
  property var lastCpu: null

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: {
      const v = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
      const total = v.reduce((a, b) => a + b, 0)
      const idle = v[3] + v[4]
      if (root.lastCpu && total > root.lastCpu.total)
        root.cpu = 1 - (idle - root.lastCpu.idle) / (total - root.lastCpu.total)
      root.lastCpu = { total: total, idle: idle }
    }
  }

  FileView {
    id: memFile
    path: "/proc/meminfo"
    onLoaded: {
      const get = key => Number(text().match(new RegExp(key + ":\\s+(\\d+)"))?.[1] ?? 0)
      const total = get("MemTotal")
      if (total > 0) root.mem = 1 - get("MemAvailable") / total
    }
  }

  // disk usage and CPU temperature
  Process {
    id: extra
    running: true
    command: ["sh", "-c", `
      df -P / | awk 'NR==2 { print $5 + 0 }'
      for d in /sys/class/hwmon/hwmon*; do
        case $(cat $d/name) in coretemp|k10temp|zenpower) cat $d/temp1_input; break ;; esac
      done
    `]
    stdout: StdioCollector {
      onStreamFinished: {
        const [d, t] = text.trim().split("\n")
        root.disk = Number(d) / 100
        root.temp = Number(t ?? 0) / 1000
      }
    }
  }

  Process {
    id: check
    running: true
    command: ["sh", "-c", "xbps-install -Mun || echo FAILED"]
    stdout: StdioCollector {
      onStreamFinished: {
        const out = text.trim().split("\n").filter(l => l)
        const failed = out.includes("FAILED")
        root.updateError = failed ? "Check failed" : ""
        root.updates = failed ? [] : out.map(l => l.split(" ")[0])
      }
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    onTriggered: {
      statFile.reload()
      memFile.reload()
      extra.running = true
    }
  }

  // check for updates every hour
  Timer {
    interval: 3600000
    running: true
    repeat: true
    onTriggered: check.running = true
  }

  component Stat: Column {
    property string label
    property string valueText
    property real value
    width: parent.width
    spacing: 4

    Item {
      width: parent.width
      height: 18
      Text { text: label; color: Colors.cOnSurface; font.pixelSize: 13 }
      Text { anchors.right: parent.right; text: valueText; color: Colors.cOnSurfaceVariant; font.pixelSize: 13 }
    }

    Rectangle {
      width: parent.width
      height: 6
      radius: 3
      color: Colors.cSurfaceVariant

      Rectangle {
        width: parent.width * Math.max(0, Math.min(1, value))
        height: parent.height
        radius: 3
        color: value > 0.85 ? Colors.cError : Colors.cPrimary
      }
    }
  }

  Column {
    id: col
    x: 14
    y: 14
    width: parent.width - 28
    spacing: 10

    Stat { label: "CPU"; value: root.cpu; valueText: Math.round(root.cpu * 100) + "%" }
    Stat { label: "Memory"; value: root.mem; valueText: Math.round(root.mem * 100) + "%" }
    Stat { label: "Disk /"; value: root.disk; valueText: Math.round(root.disk * 100) + "%" }
    Stat { label: "CPU temp"; value: root.temp / 100; valueText: root.temp ? Math.round(root.temp) + " °C" : "n/a" }

    Text {
      text: check.running ? "Checking for updates..."
        : root.updateError || (root.updates.length ? root.updates.length + " updates available" : "System up to date")
      color: root.updateError ? Colors.cError : Colors.cPrimary
      font.pixelSize: 14
      font.bold: true

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: check.running = true
      }
    }

    Repeater {
      model: root.updates.slice(0, 5)

      Text {
        required property string modelData
        width: col.width
        elide: Text.ElideRight
        text: modelData
        color: Colors.cOnSurfaceVariant
        font.pixelSize: 12
      }
    }
  }
}
