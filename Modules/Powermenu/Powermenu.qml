pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import Theme

PanelWindow {
  id: win

  property bool open: false
  property int current: 0
  readonly property var actions: [
    { name: "Lock",      icon: "\uf023", cmd: ["/home/aditya/.local/share/scripts/lock/launch-gtklock"] },
    { name: "Logout",    icon: "\uf08b", cmd: ["loginctl", "terminate-session", Quickshell.env("XDG_SESSION_ID")] },
    { name: "Suspend",   icon: "\uf186", cmd: ["loginctl", "suspend"] },
    { name: "Reboot",    icon: "\uf021", cmd: ["loginctl", "reboot"] },
    { name: "Shutdown",  icon: "\uf011", cmd: ["loginctl", "poweroff"] }
  ]

  visible: open || content.opacity > 0
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore
  anchors { top: true; bottom: true; left: true; right: true }
  color: "transparent"

  function run(i) {
    open = false
    Quickshell.execDetached(actions[i].cmd)
  }

  function move(step) {
    current = (current + step + actions.length) % actions.length
  }

  onOpenChanged: if (open) { current = 0; keys.forceActiveFocus() }

  Rectangle {
    id: content
    anchors.fill: parent
    color: Colors.cBackgroundAlpha
    enabled: win.open
    opacity: win.open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    // click outside the tiles to close
    MouseArea { anchors.fill: parent; onClicked: win.open = false }

    Item {
      id: keys
      focus: true
      Keys.onEscapePressed: win.open = false
      Keys.onReturnPressed: win.run(win.current)
      Keys.onUpPressed: win.move(-1)
      Keys.onDownPressed: win.move(1)
    }

    Column {
      anchors.centerIn: parent
      spacing: Metrics.powermenu.spacing
      scale: win.open ? 1 : 0.85
      Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

      Repeater {
        model: win.actions

        Rectangle {
          id: tile
          required property var modelData
          required property int index
          readonly property color fg: win.current === index ? Colors.cSurface : Colors.cPrimary

          width: Metrics.powermenu.width
          height: Metrics.powermenu.height
          radius: Metrics.powermenu.radius
          color: win.current === index ? Colors.cPrimary : Colors.cSurfaceAlpha
          border.width: Metrics.powermenu.borderWidth
          border.color: Colors.cPrimary

          Row {
            anchors.verticalCenter: parent.verticalCenter
            x: Metrics.powermenu.textIconBoxWidth / 2
            spacing: Metrics.powermenu.spacing

            Text {
              width: Metrics.powermenu.textIconBoxWidth
              anchors.verticalCenter: parent.verticalCenter
              horizontalAlignment: Text.AlignHCenter
              text: tile.modelData.icon
              //font.family: "Symbols Nerd Font"
              font.pixelSize: Metrics.powermenu.textIconSize
              color: tile.fg
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              text: tile.modelData.name
              font.pixelSize: Metrics.powermenu.textSize
              color: tile.fg
            }
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: win.current = tile.index
            onClicked: win.run(tile.index)
          }
        }
      }
    }
  }
}
