import QtQuick
import Quickshell.Services.Mpris
import Theme
import Config as C

Item {
    id: win

    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    visible: player !== null
    implicitWidth: C.MprisWidgetConfig.adapter.width
    implicitHeight: C.MprisWidgetConfig.adapter.height

    Timer {
        interval: C.MprisWidgetConfig.adapter.positionUpdateInterval
        repeat: true
        running: win.player?.isPlaying ?? false
        onTriggered: win.player.positionChanged()
    }

    component Button: Text {
        id: btn
        signal clicked
        width: C.MprisWidgetConfig.adapter.buttonWidth
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: C.MprisWidgetConfig.adapter.buttonFontSize
        color: enabled ? Colors.adapter.cOnSurface : Colors.adapter.cOutline

        MouseArea {
            anchors.fill: parent
            anchors.margins: C.MprisWidgetConfig.adapter.buttonHitMargin
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: C.MprisWidgetConfig.adapter.radius
        color: Colors.fromJson(Colors.adapter.cSurfaceContainerAlpha)
        border.width: C.MprisWidgetConfig.adapter.borderWidth
        border.color: Colors.adapter.cOutlineVariant

        Rectangle {
            id: cover
            x: C.MprisWidgetConfig.adapter.coverX
            y: C.MprisWidgetConfig.adapter.coverY
            width: C.MprisWidgetConfig.adapter.coverSize
            height: C.MprisWidgetConfig.adapter.coverSize
            color: Colors.adapter.cSurfaceContainerHighest

            Image {
                anchors.fill: parent
                source: win.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(C.MprisWidgetConfig.adapter.coverSourceSize, C.MprisWidgetConfig.adapter.coverSourceSize)
                asynchronous: true
            }
        }

        Column {
            anchors {
                left: cover.right
                right: parent.right
                verticalCenter: parent.verticalCenter
                margins: C.MprisWidgetConfig.adapter.detailsMargin
            }
            spacing: C.MprisWidgetConfig.adapter.columnSpacing

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: win.player?.trackTitle || "Unknown title"
                color: Colors.adapter.cOnSurface
                font.pixelSize: C.MprisWidgetConfig.adapter.titleFontSize
                font.bold: true
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: win.player?.trackArtist || "Unknown artist"
                color: Colors.adapter.cOnSurfaceVariant
                font.pixelSize: C.MprisWidgetConfig.adapter.artistFontSize
            }

            Item {
                id: seek
                width: parent.width
                height: C.MprisWidgetConfig.adapter.seekHeight   // taller than the track so it's easy to grab

                property real dragValue: 0
                readonly property real progress: seekArea.pressed ? dragValue : win.player && win.player.length > 0 ? Math.max(0, Math.min(1, win.player.position / win.player.length)) : 0

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: C.MprisWidgetConfig.adapter.trackHeight
                    radius: C.MprisWidgetConfig.adapter.trackRadius
                    color: Colors.adapter.cSurfaceVariant

                    Rectangle {
                        height: parent.height
                        radius: C.MprisWidgetConfig.adapter.trackRadius
                        color: Colors.adapter.cPrimary
                        width: parent.width * seek.progress
                    }
                }

                // handle
                Rectangle {
                    width: C.MprisWidgetConfig.adapter.handleSize
                    height: C.MprisWidgetConfig.adapter.handleSize
                    radius: C.MprisWidgetConfig.adapter.handleRadius
                    color: Colors.adapter.cPrimary
                    anchors.verticalCenter: parent.verticalCenter
                    x: seek.progress * (seek.width - width)
                    visible: seekArea.enabled
                }

                MouseArea {
                    id: seekArea
                    anchors.fill: parent
                    enabled: (win.player?.canSeek ?? false) && win.player.positionSupported && win.player.length > 0
                    cursorShape: Qt.PointingHandCursor

                    function update(x) {
                        seek.dragValue = Math.max(0, Math.min(1, x / width));
                    }

                    onPressed: mouse => update(mouse.x)
                    onPositionChanged: mouse => update(mouse.x)
                    onReleased: win.player.position = seek.dragValue * win.player.length
                }
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: C.MprisWidgetConfig.adapter.controlsSpacing

                Button {
                    text: "\uf048"
                    enabled: win.player?.canGoPrevious ?? false
                    onClicked: win.player.previous()
                }
                Button {
                    text: win.player?.isPlaying ? "\uf04c" : "\uf04b"
                    enabled: win.player?.canTogglePlaying ?? false
                    onClicked: win.player.togglePlaying()
                }
                Button {
                    text: "\uf051"
                    enabled: win.player?.canGoNext ?? false
                    onClicked: win.player.next()
                }
            }
        }
    }
}
