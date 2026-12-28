# SadQS

SadQS is a personal desktop shell built with [Quickshell](https://quickshell.org/) for [Niri](https://github.com/YaLTeR/niri).

## Features

- **Bar:** Niri workspaces and focused window, clock, system tray, notification center toggle, network status, audio volume, backlight, and battery.
- **Launcher:** searchable desktop applications with keyboard navigation.
- **Screen widgets:** clock, system information, media controls, audio mixer, and a sticky note shared across displays.
- **Overlays:** polkit authentication, media popup, notification cards and center, wallpaper picker, and power menu.
- **Visualizer:** audio spectrum bars driven by Cava.
- **Theme:** shared colors and typography, with module settings in JSON under `Config/`.

## Niri integration

`Services/NiriSvc.qml` is a singleton wrapper around [qml-niri](https://github.com/imiric/qml-niri). It connects to Niri and supplies workspace and focused-window state to the bar. The shell also exposes Quickshell IPC targets for `shell reload`, `launcher toggle`, `notification-center toggle`, `wallpaper toggle`, and `powermenu toggle`.

## Services

- `NiriSvc` uses qml-niri for Niri state and workspace actions.
- `NetworkSvc` tracks the interface used by the default route and binds to Quickshell Networking devices.
- `BrightnessSvc` reads and changes brightness with `brightnessctl`.
- `SystemStatisticsSvc` gathers CPU, memory, disk, temperature, and package update information for the dashboard.
- `NotificationSvc` receives desktop notifications and keeps the notification center and popup cards in sync.
- `PolkitSvc` provides the polkit authentication agent.

The shell entry point is `shell.qml`. UI modules are grouped under `Modules/`, service singletons under `Services/`, runtime configuration under `Config/`, and shared palette and typography under `Theme/`.
