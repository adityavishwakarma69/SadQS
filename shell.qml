//@ pragma UseQApplication
import Quickshell
import Quickshell.Io
import QtQuick
import "Modules/Visualizer"
import "Modules/Powermenu"
import "Modules/Bar"
import "Modules/Launcher"
import "Modules/Polkit"
import "Modules/Screen"
import "Modules/MprisPopup"
import "Modules/Wallpaper"

ShellRoot{
  IpcHandler {
    target: "shell"
    function reload(): void { Quickshell.reload(false) }
  }
  Bar{}
  Launcher{
    id: launcher
  }
  IpcHandler{
    target: "launcher"
    function toggle():void{
      launcher.toggle()
    }
  }

  Polkit{}
  Visualizer{}
  Screen{}
  MprisPopup {}
  Wallpaper { id: wallpapers }

  IpcHandler {
    target: "wallpaper"
    function toggle(): void { wallpapers.open = !wallpapers.open }
  }
  Powermenu{
    id: powermenu
  }

  IpcHandler {
    target: "powermenu"
    function toggle(): void { powermenu.open = !powermenu.open }
  }
}
