import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Modules.Common
import Services
import Theme
import Config as C

Variants {
  model: Quickshell.screens

  PanelWindow {
    id: window
    required property var modelData
    screen: modelData
    visible: (!NotificationSvc.centerOpen && NotificationSvc.popups.length > 0) || cards.opacity > 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    anchors {
      top: C.NotificationConfig.adapter.card.anchor.startsWith("top")
      right: C.NotificationConfig.adapter.card.anchor.endsWith("right")
      bottom: C.NotificationConfig.adapter.card.anchor.startsWith("bottom")
      left: C.NotificationConfig.adapter.card.anchor.endsWith("left")
    }
    margins {
      top: C.NotificationConfig.adapter.card.anchor.startsWith("top") ? C.NotificationConfig.adapter.card.popupMargin : 0
      right: C.NotificationConfig.adapter.card.anchor.endsWith("right") ? C.NotificationConfig.adapter.card.popupMargin : 0
      bottom: C.NotificationConfig.adapter.card.anchor.startsWith("bottom") ? C.NotificationConfig.adapter.card.popupMargin : 0
      left: C.NotificationConfig.adapter.card.anchor.endsWith("left") ? C.NotificationConfig.adapter.card.popupMargin : 0
    }
    implicitWidth: C.NotificationConfig.adapter.card.width
    implicitHeight: cards.implicitHeight

    Column {
      id: cards
      width: parent.width
      spacing: C.NotificationConfig.adapter.card.popupSpacing
      opacity: !NotificationSvc.centerOpen && NotificationSvc.popups.length > 0 ? 1 : 0
      Behavior on opacity {
        NumberAnimation { duration: !NotificationSvc.centerOpen && NotificationSvc.popups.length > 0 ? C.NotificationConfig.adapter.card.enterDuration : C.NotificationConfig.adapter.card.exitDuration }
      }

      Repeater {
        model: NotificationSvc.popups

        delegate: Rectangle {
          id: card
          required property var modelData
          property bool entered: false
          property bool closing: false
          width: cards.width
          implicitHeight: content.implicitHeight + C.NotificationConfig.adapter.card.padding * 2
          opacity: entered && !closing ? 1 : 0
          scale: entered && !closing ? 1 : C.NotificationConfig.adapter.card.closedScale
          radius: C.NotificationConfig.adapter.card.radius
          color: Colors.fromJson(Colors.adapter.cSurfaceAlpha)
          border.width: C.NotificationConfig.adapter.card.borderWidth
          border.color: Colors.adapter.cOutlineVariant

          Timer {
            id: popupTimer
            interval: C.NotificationConfig.adapter.card.popupDuration
            running: true
            onTriggered: card.closePopup(false)
          }

          Timer {
            id: exitTimer
            interval: C.NotificationConfig.adapter.card.exitDuration
            onTriggered: NotificationSvc.dismissPopup(card.modelData)
          }

          Component.onCompleted: entered = true

          Behavior on opacity {
            NumberAnimation { duration: card.closing ? C.NotificationConfig.adapter.card.exitDuration : C.NotificationConfig.adapter.card.enterDuration }
          }
          Behavior on scale {
            NumberAnimation { duration: card.closing ? C.NotificationConfig.adapter.card.exitDuration : C.NotificationConfig.adapter.card.enterDuration; easing.type: Easing.OutCubic }
          }

          transform: Translate {
            y: card.closing || !card.entered ? -C.NotificationConfig.adapter.card.closedYOffset : 0
            Behavior on y {
              NumberAnimation { duration: card.closing ? C.NotificationConfig.adapter.card.exitDuration : C.NotificationConfig.adapter.card.enterDuration; easing.type: Easing.OutCubic }
            }
          }

          function closePopup(dismissNotification: bool): void {
            if (closing) return
            popupTimer.stop()
            if (dismissNotification) modelData.dismiss()
            closing = true
            exitTimer.start()
          }

          Column {
            id: content
            anchors.fill: parent
            anchors.margins: C.NotificationConfig.adapter.card.padding
            spacing: C.NotificationConfig.adapter.card.contentSpacing

            Row {
              width: parent.width
              spacing: C.NotificationConfig.adapter.card.spacing

              IconImage {
                source: card.modelData.appIcon || "image://icon/application-x-executable"
                implicitSize: C.NotificationConfig.adapter.card.iconSize
              }

              Column {
                width: parent.width - C.NotificationConfig.adapter.card.iconSize - C.NotificationConfig.adapter.card.spacing * 2 - dismiss.width
                spacing: C.NotificationConfig.adapter.card.textSpacing

                Text {
                  width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
                  text: card.modelData.appName || card.modelData.desktopEntry || "Notification"
                  color: Colors.adapter.cOnSurfaceVariant
                  font.family: TypographyConfig.adapter.family
                  font.pixelSize: TypographyConfig.adapter.size.small
                  elide: Text.ElideRight
                }

                Text {
                  width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
                  text: card.modelData.summary
                  color: Colors.adapter.cOnSurface
                  font.family: TypographyConfig.adapter.family
                  font.pixelSize: TypographyConfig.adapter.size.normal
                  font.bold: true
                  wrapMode: Text.Wrap
                }
              }

              StyledText {
                id: dismiss
                text: "×"
                color: closeArea.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cOnSurfaceVariant
                MouseArea {
                  id: closeArea
                  anchors.fill: parent
                  hoverEnabled: true
                  onClicked: {
                    card.closePopup(true)
                  }
                }
              }
            }

            Text {
              width: Math.min(parent.width, C.NotificationConfig.adapter.card.maxTextWidth)
              visible: card.modelData.body !== ""
              text: card.modelData.body
              textFormat: Text.PlainText
              color: Colors.adapter.cOnSurfaceVariant
              font.family: TypographyConfig.adapter.family
              font.pixelSize: TypographyConfig.adapter.size.small
              wrapMode: Text.Wrap
            }

            Row {
              spacing: C.NotificationConfig.adapter.card.spacing
              Repeater {
                model: card.modelData.actions
                delegate: Rectangle {
                  required property var modelData
                  width: actionText.implicitWidth + C.NotificationConfig.adapter.card.action.padding * 2
                  height: actionText.implicitHeight + C.NotificationConfig.adapter.card.action.padding * 2
                  radius: C.NotificationConfig.adapter.card.action.radius
                  color: actionArea.containsMouse ? Colors.adapter.cPrimary : Colors.adapter.cSurfaceVariant

                  Text {
                    id: actionText
                    anchors.centerIn: parent
                    text: parent.modelData.text
                    color: actionArea.containsMouse ? Colors.adapter.cOnPrimary : Colors.adapter.cOnSurface
                    font.family: TypographyConfig.adapter.family
                    font.pixelSize: TypographyConfig.adapter.size.small
                  }

                  MouseArea {
                    id: actionArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                      parent.modelData.invoke()
                      card.closePopup(false)
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
