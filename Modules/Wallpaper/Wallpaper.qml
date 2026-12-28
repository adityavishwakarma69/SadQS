import QtQuick
import Quickshell.Io
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Config as C
import Theme

PanelWindow {
  id: win
  property bool open: false

  function apply(path) {
    open = false
    //Quickshell.execDetached(["awww", "img", path, "--transition-type", "simple"])
    Quickshell.execDetached(["matugen", "image", path, "--opacity", String(C.WallpaperConfig.adapter.matugenOpacity), "--source-color-index", String(C.WallpaperConfig.adapter.matugenSourceColorIndex)])
  }

  visible: open
  WlrLayershell.layer: WlrLayer.Overlay
  WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
  exclusionMode: ExclusionMode.Ignore
  anchors { top: true; bottom: true; left: true; right: true }
  color: Colors.fromJson(Colors.adapter.cBackgroundAlpha)

  onOpenChanged: if (open) grid.forceActiveFocus()

  FolderListModel {
    id: folder
    folder: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers"
    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
    caseSensitive: false
    showDirs: false
  }

  MouseArea { anchors.fill: parent; onClicked: win.open = false }

  GridView {
    id: grid
    anchors.centerIn: parent
    width: Math.floor(parent.width * C.WallpaperConfig.adapter.previewWidthRatio / cellWidth) * cellWidth
    height: parent.height * C.WallpaperConfig.adapter.previewHeightRatio
    cellWidth: C.WallpaperConfig.adapter.cellWidth
    cellHeight: C.WallpaperConfig.adapter.cellHeight
    clip: true
    focus: true
    model: folder
    keyNavigationEnabled: true

    Keys.onEscapePressed: win.open = false
    Keys.onReturnPressed: if (currentIndex >= 0 && count > 0) win.apply(folder.get(currentIndex, "filePath"))

    delegate: Rectangle {
      id: tile
      required property int index
      required property string filePath
      required property url fileUrl

      width: grid.cellWidth - C.WallpaperConfig.adapter.tileInset
      height: grid.cellHeight - C.WallpaperConfig.adapter.tileInset
      color: Colors.adapter.cSurfaceContainer
      border.width: C.WallpaperConfig.adapter.borderWidth
      border.color: GridView.isCurrentItem ? Colors.adapter.cPrimary : "transparent"

      Image {
        anchors.fill: parent
        anchors.margins: C.WallpaperConfig.adapter.imageMargin
        source: tile.fileUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: C.WallpaperConfig.adapter.sourceWidth
        asynchronous: true
      }

      MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: grid.currentIndex = tile.index
        onClicked: win.apply(tile.filePath)
      }
    }
  }

  Text {
    anchors.centerIn: parent
    visible: folder.count === 0
    text: "No images in ~/Pictures/Wallpapers"
    color: Colors.adapter.cOnSurface
    font.pixelSize: C.WallpaperConfig.adapter.emptyFontSize
  }
}
