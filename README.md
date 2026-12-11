# phoenix

welcome to my shell! it's phoenix and has been continuously written for 5 months from ne9wszo21's neuclonize.

<p align="center">
  <img src="assets/screenshot-20261211-155949-222034367.png" alt="phoenix desktop" width="80%">
</p>

<table>
  <tr>
    <td width="50%"><img src="assets/screenshot-20261211-160337-636314707.png" alt="notch"></td>
    <td width="50%"><img src="assets/screenshot-20261211-160641-701498818.png" alt="hugging bar"></td>
  </tr>
  <tr>
    <td align="center"><sub>notch</sub></td>
    <td align="center"><sub>hugging bar</sub></td>
  </tr>
</table>

## install

run the installation command:

```sh
curl -fsSL https://raw.githubusercontent.com/Rontechie/phoenix/main/pull.sh | bash
```


## requirements

<table>
  <tr>
    <td width="50%" valign="top">

**system**

- linux
- wayland compositor

    </td>
    <td width="50%" valign="top">

**dependencies**

- quickshell
- qt 6
- python 3

    </td>
  </tr>
</table>

## key bindings

| shortcut | action |
|---|---|
| `super + d` | launcher |
| `super + n` | right sidebar |
| `super + w` | wallpaper picker |
| `super + comma` | settings |
| `super + return` | terminal |
| `super + e` | file manager |

## ipc reference

```sh
qs -c phoenix ipc call <target> <function> [argument]
```

| target | functions |
|---|---|
| `launcher` | `toggle`, `open`, `close`, `apps`, `run`, `windows` |
| `sidebarRight` | `toggle`, `open`, `close` |
| `dashboard` | `toggle`, `open`, `close` |
| `settings` | `toggle`, `open`, `close`, `page` |
| `wallpaper` | `toggle`, `open`, `close`, `next`, `prev`, `random`, `set` |
| `bar` | `style`, `cycle`, `layout`, `resetLayout`, `widgetSize` |
| `dock` | `toggle`, `show`, `hide`, `position`, `importConfig` |
| `osd` | `volume`, `mic`, `brightness`, `show` |
| `display` | `night`, `temperature`, `gamma`, `profile` |
| `apps` | `terminal`, `files`, `launcher` |

## where things are saved

what are the configs?

| file | holds |
|---|---|
| `settings.json` | settings window preferences |
| `bar.json` | bar style and layout |
| `wallpaper.json` | wallpaper preferences |
| `colors.json` | generated colour palette |
| `todo.json` | sidebar to-do list |


## credits
- sidebar, slider and shape components adapted from [end-4's dots-hyprland](https://github.com/end-4/dots-hyprland).
- fonts: material symbols rounded, rubik and gabarito.
- ne9wszo21's deprecated neuclonize.

 anyways happy ricing! :D
