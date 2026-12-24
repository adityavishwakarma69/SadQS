import QtQuick
import Quickshell.Services.Mpris
import Theme

Item {
    id: win

    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    visible: player !== null
    implicitWidth: 380
    implicitHeight: 140

    Timer {
        interval: 1000
        repeat: true
        running: win.player?.isPlaying ?? false
        onTriggered: win.player.positionChanged()
    }

    component Button: Text {
        id: btn
        signal clicked
        width: 24
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: 18
        color: enabled ? Colors.cOnSurface : Colors.cOutline

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Colors.cSurfaceContainerAlpha
        border.width: 2
        border.color: Colors.cOutlineVariant

        Rectangle {
            id: cover
            x: 14
            y: 14
            width: 112
            height: 112
            color: Colors.cSurfaceContainerHighest

            Image {
                anchors.fill: parent
                source: win.player?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(224, 224)
                asynchronous: true
            }
        }

        Column {
            anchors {
                left: cover.right
                right: parent.right
                verticalCenter: parent.verticalCenter
                margins: 14
            }
            spacing: 10

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: win.player?.trackTitle || "Unknown title"
                color: Colors.cOnSurface
                font.pixelSize: 16
                font.bold: true
            }

            Text {
                width: parent.width
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: win.player?.trackArtist || "Unknown artist"
                color: Colors.cOnSurfaceVariant
                font.pixelSize: 13
            }

            Item {
                id: seek
                width: parent.width
                height: 14   // taller than the track so it's easy to grab

                property real dragValue: 0
                readonly property real progress: seekArea.pressed ? dragValue : win.player && win.player.length > 0 ? Math.max(0, Math.min(1, win.player.position / win.player.length)) : 0

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Colors.cSurfaceVariant

                    Rectangle {
                        height: parent.height
                        radius: 2
                        color: Colors.cPrimary
                        width: parent.width * seek.progress
                    }
                }

                // handle
                Rectangle {
                    width: 12
                    height: 12
                    radius: 6
                    color: Colors.cPrimary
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
                spacing: 28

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
