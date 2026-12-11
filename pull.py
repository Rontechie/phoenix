#!/usr/bin/env python3
"""Phoenix installer for Arch Linux."""

import itertools
import os
import platform
import shutil
import subprocess
import sys
import tarfile
import tempfile
import termios
import threading
import tty
import urllib.request
from datetime import datetime
from pathlib import Path

ARCHIVE_URL = "https://github.com/Rontechie/phoenix/archive/refs/heads/main.tar.gz"

PACKAGES = [
    "hyprland", "quickshell", "qt6-multimedia",
    "pipewire", "wireplumber", "networkmanager", "bluez", "bluez-utils",
    "upower", "power-profiles-daemon",
    "matugen", "imagemagick", "ffmpeg", "libnotify", "xdg-utils", "gtk3",
    "cava", "easyeffects", "lsp-plugins-lv2", "socat", "iw", "zenity",
    "brightnessctl", "hyprsunset", "hyprpicker",
    # Rofi theme, PulseAudio app support and the shell's icon font
    "rofi", "pipewire-pulse", "ttf-material-symbols-variable",
]

HOME = Path.home()
CONFIG_HOME = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
DATA_HOME = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
PHOENIX_DIR = DATA_HOME / "phoenix"
# Link that lets "qs -c phoenix" and the matugen config find the shell.
PHOENIX_LINK = CONFIG_HOME / "quickshell/phoenix"

# EasyEffects 8 keeps these in the data directory, not the config directory.
EE_DATA_DIRS = {"input", "output", "irs", "rnnoise", "autoload"}

STAMP = datetime.now().strftime("%Y%m%d-%H%M%S-%f")


COMPONENTS = [
    ("packages", "Update system and install dependencies"),
    ("quickshell", "Phoenix shell"),
    ("matugen", "Matugen config"),
    ("easyeffects", "EasyEffects settings"),
    ("hyprland", "Hyprland config (hyprland.lua)"),
    ("rofi", "Rofi theme"),
]


class InstallError(Exception):
    pass


ORANGE, GREEN, RED, YELLOW = "38;5;208", "32", "31", "33"
BOLD, DIM = "1", "2"
FRAMES = "|/-\\" if os.environ.get("TERM") == "linux" else "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
installed = []  # (destination, backup) pairs for the final summary

# Everything is drawn in one column in the middle of the terminal.
COLUMN = 60
PAD = " " * max(2, (shutil.get_terminal_size().columns - COLUMN) // 2)


def short(path):
    text, home = str(path), str(Path.home())
    return "~" + text[len(home):] if text.startswith(home + os.sep) else text


def color(code, text):
    return f"\033[{code}m{text}\033[0m"


def step(number, total, title):
    print(f"\n{PAD}{color(ORANGE, f'[{number}/{total}]')} {color(BOLD, title)}",
          flush=True)


class Spinner:
    """Animate a label while work runs, then mark it done or failed."""

    def __init__(self, label):
        self.label = label
        self.detail = ""
        self.done = threading.Event()
        self.thread = threading.Thread(target=self.spin, daemon=True)

    def spin(self):
        for frame in itertools.cycle(FRAMES):
            print(f"\r\033[K{PAD}{color(ORANGE, frame)} {self.label} "
                  f"{color(DIM, self.detail)}", end="", flush=True)
            if self.done.wait(0.08):
                return

    def __enter__(self):
        print("\033[?25l", end="")
        self.thread.start()
        return self

    def __exit__(self, error, *_):
        self.done.set()
        self.thread.join()
        mark = color(RED, "✖") if error else color(GREEN, "✔")
        print(f"\r\033[K{PAD}{mark} {self.label} {color(DIM, self.detail)}")
        print("\033[?25h", end="", flush=True)


def read_key():
    fd = sys.stdin.fileno()
    key = os.read(fd, 1)
    if key == b"\x1b":
        key += os.read(fd, 2)
    return key


def menu(title, options, multi=False):
    """Inline menu. Returns an index, or a set of indexes when multi is true."""
    cursor, chosen, lines = 0, set(range(len(options))), 0
    hint = "↑↓ move · " + ("space toggle · " if multi else "")
    hint += "enter confirm · q quit"
    fd = sys.stdin.fileno()
    saved = termios.tcgetattr(fd)
    try:
        tty.setcbreak(fd)
        print("\033[?25l", end="")
        while True:
            columns = shutil.get_terminal_size().columns
            width = max(10, min(COLUMN, columns - len(PAD)) - 8)
            rows = [f"{PAD}{color(ORANGE, '◆')} {color(BOLD, title[:width])}"]
            for i, option in enumerate(options):
                pointer = color(ORANGE, "❯") if i == cursor else " "
                mark = ""
                if multi:
                    mark = color(GREEN, "● ") if i in chosen else color(DIM, "○ ")
                text = option[:width]
                if i == cursor:
                    text = color(BOLD, text)
                rows.append(f"{PAD}{color(DIM, '│')} {pointer} {mark}{text}")
            rows.append(f"{PAD}{color(DIM, '└ ' + hint[:width])}")
            if lines:
                print(f"\033[{lines}F\033[J", end="")
            print("\n".join(rows), flush=True)
            lines = len(rows)

            key = read_key()
            if key in (b"\x1b[A", b"\x1bOA", b"k"):
                cursor = (cursor - 1) % len(options)
            elif key in (b"\x1b[B", b"\x1bOB", b"j"):
                cursor = (cursor + 1) % len(options)
            elif key == b" " and multi:
                chosen ^= {cursor}
            elif key in (b"\r", b"\n") and (chosen or not multi):
                break
            elif key == b"q":
                raise KeyboardInterrupt

        # Collapse the menu into a one-line answer.
        picked = sorted(chosen) if multi else [cursor]
        answer = ", ".join(options[i] for i in picked)
        if multi:
            answer = f"{len(picked)} of {len(options)} selected"
        print(f"\033[{lines}F\033[J{PAD}{color(GREEN, '✔')} {title} "
              f"{color(DIM, answer)}")
        return chosen if multi else cursor
    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, saved)
        print("\033[?25h", end="", flush=True)


def wizard():
    """Ask every question up front. Returns (components, elevate)."""
    if not sys.stdin.isatty():
        raise InstallError("An interactive terminal is required.")
    print()
    picked = menu("What should be installed?",
                  [label for _, label in COMPONENTS], True)
    selected = [key for i, (key, _) in enumerate(COMPONENTS) if i in picked]

    elevate = None
    if "packages" in selected:
        tools = [tool for tool in ("sudo", "run0") if shutil.which(tool)]
        if not tools:
            raise InstallError("Neither sudo nor run0 is available.")
        elevate = tools[menu("Install packages using", tools)]

    if menu("Ready? Existing configs are backed up first",
            ["Install", "Cancel"]):
        raise KeyboardInterrupt
    return selected, elevate


def check_system():
    print(f"\n{PAD}{color(ORANGE, '→')} {color(BOLD, 'Checking system')}", flush=True)
    if sys.version_info < (3, 12):
        raise InstallError("Python 3.12 or newer is required.")
    if os.geteuid() == 0:
        raise InstallError("Run as your normal user, not as root.")
    try:
        info = platform.freedesktop_os_release()
    except OSError as error:
        raise InstallError(f"Cannot identify this system: {error}") from error
    if info.get("ID") != "arch":
        if "arch" not in info.get("ID_LIKE", "").split():
            raise InstallError("Unsupported system: Phoenix requires Arch Linux.")
        print(f"{PAD}Warning: {info.get('NAME')} is Arch-based but untested.")
    if not shutil.which("pacman"):
        raise InstallError("Missing command: pacman")


def install_packages(elevate):
    # pacman stays visible: it has its own progress bars and prompts.
    for label, flags in (("Updating the system", ["-Syu"]),
                         ("Installing dependencies",
                          ["-S", "--needed", *PACKAGES])):
        print(f"{PAD}{color(ORANGE, '→')} {label}\n", flush=True)
        if subprocess.run([elevate, "pacman", *flags]).returncode != 0:
            raise InstallError(f"{label} failed or was cancelled.")
        print(f"\n{PAD}{color(GREEN, '✔')} {label}")


def download_dots(work_dir, spinner):
    archive = work_dir / "phoenix.tar.gz"
    with urllib.request.urlopen(ARCHIVE_URL, timeout=60) as response:
        with archive.open("wb") as file:
            size = 0
            while chunk := response.read(65536):
                file.write(chunk)
                size += len(chunk)
                spinner.detail = f"{size / 1048576:.1f} MB"

    extract_dir = work_dir / "repo"
    with tarfile.open(archive) as tar:
        tar.extractall(extract_dir, filter="data")

    found = list(extract_dir.glob("*/dots"))
    if len(found) != 1:
        raise InstallError("No dots/ directory found in the archive.")
    dots = found[0]

    # Validate everything before touching the user's files.
    for name in ("easyeffects", "matugen", "quickshell"):
        folder = dots / name
        if not folder.is_dir() or not any(folder.iterdir()):
            raise InstallError(f"dots/{name}/ is missing or empty.")
    if not (dots / "quickshell/shell.qml").is_file():
        raise InstallError("dots/quickshell/shell.qml is missing.")
    return dots


def backup_path(dest):
    return dest.with_name(f"{dest.name}.backup-{STAMP}")


def replace(source, dest):
    """Move the old config aside and install a clean copy."""
    dest.parent.mkdir(parents=True, exist_ok=True)
    backup = None
    # Copy to a staging directory first, so a failed copy changes nothing.
    with tempfile.TemporaryDirectory(dir=dest.parent) as staging:
        staged = Path(staging) / dest.name
        shutil.copytree(source, staged, symlinks=True)
        if os.path.lexists(dest):
            backup = backup_path(dest)
            dest.rename(backup)
        try:
            staged.rename(dest)
        except OSError:
            if backup:
                backup.rename(dest)
            raise
    return backup


def merge(source, dest, skip=(), only=None):
    """Back up dest, then add Phoenix files without removing the user's own."""
    names = [
        p.name for p in source.iterdir()
        if p.name not in skip and (only is None or p.name in only)
    ]
    if not names:
        return False, None
    backup = None
    if os.path.lexists(dest):
        backup = backup_path(dest)
        shutil.copytree(dest, backup, ignore_dangling_symlinks=True)
    dest.mkdir(parents=True, exist_ok=True)
    for name in names:
        item = source / name
        if item.is_dir():
            shutil.copytree(item, dest / name, dirs_exist_ok=True)
        else:
            shutil.copy2(item, dest / name)
    return True, backup


def report(dest, backup):
    installed.append((dest, backup))


def create_folders():
    """Make the folders the shell uses. Existing ones are left untouched."""
    for folder in (HOME / "Pictures/Wallpapers",
                   HOME / ".local/state/phoenix",
                   HOME / ".cache/phoenix"):
        folder.mkdir(parents=True, exist_ok=True)


def link_config():
    """Point ~/.config/quickshell/phoenix at the installed shell."""
    if PHOENIX_LINK.is_symlink() and PHOENIX_LINK.resolve() == PHOENIX_DIR.resolve():
        return
    PHOENIX_LINK.parent.mkdir(parents=True, exist_ok=True)
    backup = None
    if os.path.lexists(PHOENIX_LINK):
        backup = backup_path(PHOENIX_LINK)
        PHOENIX_LINK.rename(backup)
    PHOENIX_LINK.symlink_to(PHOENIX_DIR, target_is_directory=True)
    report(PHOENIX_LINK, backup)


def install_hyprland(dots):
    source = dots / "hypr"
    dest = CONFIG_HOME / "hypr"
    if not (source / "hyprland.lua").is_file():
        print(f"\r\033[K{PAD}{color(YELLOW, '! Skipped: dots/hypr/hyprland.lua is not in the repo')}")
        return
    # Adds or replaces only what dots/hypr holds; other files stay.
    _, backup = merge(source, dest)
    report(dest, backup)


def install_configs(dots, selected):
    if "hyprland" in selected:
        install_hyprland(dots)

    if "easyeffects" in selected:
        ee = dots / "easyeffects"
        for dest, options in (
            (CONFIG_HOME / "easyeffects", {"skip": EE_DATA_DIRS}),
            (DATA_HOME / "easyeffects", {"only": EE_DATA_DIRS}),
        ):
            installed, backup = merge(ee, dest, **options)
            if installed:
                report(dest, backup)

    if "matugen" in selected:
        # config.toml is backed up and replaced; other matugen files stay.
        _, backup = merge(dots / "matugen", CONFIG_HOME / "matugen")
        report(CONFIG_HOME / "matugen", backup)

    if "quickshell" in selected:
        # The shell loads its colour templates from inside its own folder.
        shutil.copytree(dots / "matugen", dots / "quickshell/matugen",
                        dirs_exist_ok=True)
        report(PHOENIX_DIR, replace(dots / "quickshell", PHOENIX_DIR))
        link_config()
        create_folders()


def setup_rofi():
    script = PHOENIX_DIR / "rofi/install.sh"
    if not script.is_file():
        raise InstallError(f"{script} was not found. Install the shell first.")
    theme = HOME / ".config/rofi/phoenix.rasi"
    backup = None
    if theme.is_file():
        backup = backup_path(theme)
        shutil.copy2(theme, backup)
    result = subprocess.run(["bash", str(script)], capture_output=True,
                            text=True)
    if result.returncode != 0:
        raise InstallError(f"Rofi setup failed:\n{result.stderr.strip()}")
    report(theme, backup)


def check_conflicts():
    root_config = CONFIG_HOME / "quickshell/shell.qml"
    if root_config.exists():
        print(color(YELLOW, f"\n{PAD}! {short(root_config)} exists, so Quickshell ignores"))
        print(color(YELLOW, f"{PAD}  named configs. Move it before launching Phoenix."))


def summary(selected):
    print(f"\n{PAD}{color(GREEN, '✔ All done')}")
    for dest, backup in installed:
        print(f"{PAD}{color(DIM, '│')} {short(dest)}")
        if backup:
            print(f"{PAD}{color(DIM, '│   ↳ ' + short(backup))}")
    if "quickshell" in selected:
        print(f"\n{PAD}Launch with {color(ORANGE, 'qs -c ' + short(PHOENIX_DIR))}\n")


def dry_run(selected, elevate):
    """Show what an install would do. Nothing is installed or changed."""
    def line(text):
        print(f"{PAD}{color(DIM, '│')} {text}")

    def target(path):
        note = " (existing one is backed up)" if os.path.lexists(path) else " (new)"
        line(short(path) + color(DIM, note))

    print(f"\n{PAD}{color(YELLOW, 'DRY RUN: nothing will be changed')}")
    if "packages" in selected:
        line(f"{elevate} pacman -Syu")
        line(f"{elevate} pacman -S --needed, {len(PACKAGES)} packages:")
        for i in range(0, len(PACKAGES), 3):
            line("  " + " ".join(PACKAGES[i:i + 3]))

    if {"quickshell", "matugen", "easyeffects", "hyprland"} & set(selected):
        # The temporary download is deleted again, and validates the repo.
        with tempfile.TemporaryDirectory(prefix="phoenix-") as work_dir:
            with Spinner("Downloading and checking Phoenix") as spinner:
                dots = download_dots(Path(work_dir), spinner)
            if "quickshell" in selected:
                target(PHOENIX_DIR)
                target(PHOENIX_LINK)
            if "matugen" in selected:
                target(CONFIG_HOME / "matugen")
            if "hyprland" in selected:
                if (dots / "hypr/hyprland.lua").is_file():
                    target(CONFIG_HOME / "hypr")
                else:
                    line("Skipped: dots/hypr/hyprland.lua is not in the repo")
            if "easyeffects" in selected:
                target(CONFIG_HOME / "easyeffects")
                if any((dots / "easyeffects" / d).exists() for d in EE_DATA_DIRS):
                    target(DATA_HOME / "easyeffects")
    if "rofi" in selected:
        target(HOME / ".config/rofi/phoenix.rasi")


def main():
    try:
        check_system()
        selected, elevate = wizard()
        if "--dry-run" in sys.argv[1:]:
            dry_run(selected, elevate)
            return 0
        configs = {"quickshell", "matugen", "easyeffects", "hyprland"} & set(selected)
        total = sum(("packages" in selected, bool(configs), "rofi" in selected))
        number = itertools.count(1)

        if "packages" in selected:
            step(next(number), total, "Packages")
            install_packages(elevate)
        if configs:
            step(next(number), total, "Configurations")
            with tempfile.TemporaryDirectory(prefix="phoenix-") as work_dir:
                with Spinner("Downloading Phoenix") as spinner:
                    dots = download_dots(Path(work_dir), spinner)
                with Spinner("Backing up and installing"):
                    install_configs(dots, selected)
        if "rofi" in selected:
            step(next(number), total, "Rofi theme")
            with Spinner("Setting up Rofi"):
                setup_rofi()
        summary(selected)
        check_conflicts()
    except KeyboardInterrupt:
        print(color(YELLOW, f"\n{PAD}Installation cancelled."), file=sys.stderr)
        return 130
    except (InstallError, OSError, tarfile.TarError, shutil.Error,
            termios.error) as error:
        print(color(RED, f"\n{PAD}✖ {error}"), file=sys.stderr)
        for dest, backup in installed:
            if backup:
                print(f"{PAD}  backup: {short(backup)}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
