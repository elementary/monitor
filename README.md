<p align="center">
    <img align="left" width="64" height="64" src="data/icons/64/io.elementary.monitor.svg">
    <h1 class="rich-diff-level-zero">Monitor</h1>
</p>

<h4 align="left">Manage processes and monitor system resources</h4>

[![](https://img.shields.io/github/release/elementary/monitor.svg)]()
[![GitHub Workflow Status](https://github.com/elementary/monitor/actions/workflows/ci.yml/badge.svg)](https://github.com/elementary/monitor/actions/workflows/ci.yml)
[![Translation status](https://l10n.elementary.io/widget/desktop/monitor/svg-badge.svg)](https://l10n.elementary.io/engage/desktop/)

![Monitor Screenshot](https://github.com/elementary/monitor/raw/main/data/screenshots/monitor-processes.png)
![Monitor Screenshot](https://github.com/elementary/monitor/raw/main/data/screenshots/monitor-system.png)

## Development

### Install dependencies
You'll need the following dependencies:
```
sassc
valac
libgtk-4-dev
libgee-0.8-dev
libgranite-7-dev
libgtop2-dev
libadwaita-1-dev
libudisks2-dev
libjson-glib-dev
libflatpak-dev
libsystemd-dev
libnvidia-ml-dev
liblivechart-2-dev
libpci-dev
libwingpanel-9-dev
meson
```

If you plan to install WITHOUT the Wingpanel extension, you can remove `libwingpanel-9-dev`

If want to install WITHOUT the NVidia GPU resource reading, you can remove `libnvidia-ml-dev`

### Clone, Build & Install

1. Clone:
   ```bash
   git clone https://github.com/elementary/monitor
   cd monitor
   ```

2. To build with the wingpanel indicator:
   ```bash
   meson setup build --prefix=/usr -Dindicator-wingpanel=enabled
   ```
   Alternatively, to build without the wingpanel indicator:
   ```bash
   meson setup build --prefix=/usr
   ```

   If you are building for NVIDIA with NVML version 14 or later, you have to
   add `-Dnvidia-nvml-13-plus=enabled` to be able to compile.
   You can check NVML version using `apt list --installed libnvidia-ml-dev`.

3. Install:
   ```bash
   cd build
   sudo ninja install
   ```

### Debug logging

```bash
G_MESSAGES_DEBUG=all GTK_DEBUG=interactive io.elementary.monitor
```
