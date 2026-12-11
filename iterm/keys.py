"""Sync iTerm key bindings with iterm/keys.plist.

  keys.py apply   write the bindings from keys.plist into iTerm's settings
  keys.py save    copy the current iTerm bindings into keys.plist

Synced: the global key map (Settings > Keys > Key Bindings), the key map of
the default profile (Profiles > Keys), the hotkey that shows or hides all
windows, and the default profile's settings in PROFILE (new tabs, windows and
panes open in the directory of the current session). Other iTerm settings are
not changed.
"""

import os
import plistlib
import subprocess
import sys

DOMAIN = "com.googlecode.iterm2"
HERE = os.path.dirname(os.path.abspath(__file__))
FILE = os.path.join(HERE, "keys.plist")
HOTKEY = ["Hotkey", "HotkeyChar", "HotkeyCode", "HotkeyModifiers", "ClosingHotkeySwitchesSpaces"]
# Default profile settings. Custom Directory "Recycle" is General > Working
# Directory > "Reuse previous session's directory".
PROFILE = ["Custom Directory"]


def read_settings():
    out = subprocess.run(["defaults", "export", DOMAIN, "-"], capture_output=True)
    return plistlib.loads(out.stdout) if out.returncode == 0 and out.stdout else {}


def default_profile(settings):
    guid = settings.get("Default Bookmark Guid")
    profiles = settings.get("New Bookmarks", [])
    return next((p for p in profiles if p.get("Guid") == guid), None) or next(
        (p for p in profiles if p.get("Name") == "Default"), None
    )


def current(settings):
    profile = default_profile(settings)
    return {
        "GlobalKeyMap": settings.get("GlobalKeyMap", {}),
        "DefaultProfileKeyboardMap": profile.get("Keyboard Map", {}) if profile else None,
        "Hotkey": {k: settings[k] for k in HOTKEY if k in settings},
        "DefaultProfile": {k: profile[k] for k in PROFILE if k in profile} if profile else None,
    }


def save():
    keys = current(read_settings())
    if keys["DefaultProfileKeyboardMap"] is None:
        sys.exit("iTerm has no default profile yet: open iTerm once first")
    with open(FILE, "wb") as f:
        plistlib.dump(keys, f, sort_keys=True)
    print(f"› saved the iTerm key bindings and profile settings to {FILE}")


def iterm_running():
    # ps, not pgrep: pgrep does not see iTerm from some sandboxed shells.
    ps = subprocess.run(["ps", "-axo", "comm"], capture_output=True, text=True).stdout
    return any(line == "iTerm2" or line.endswith("/MacOS/iTerm2") for line in ps.splitlines())


def apply():
    with open(FILE, "rb") as f:
        want = plistlib.load(f)
    settings = read_settings()
    have = current(settings)
    if have == want:
        return
    if iterm_running():
        print("! iTerm settings differ from iterm/keys.plist. iTerm saves its own")
        print("  settings when it quits, so quit iTerm, then run iterm/install.sh in Terminal.")
        print("  To keep the current settings instead: iterm/install.sh --save")
        return

    settings["GlobalKeyMap"] = want["GlobalKeyMap"]
    settings.update(want["Hotkey"])
    profile = default_profile(settings)
    if profile is not None:
        profile["Keyboard Map"] = want["DefaultProfileKeyboardMap"]
        profile.update(want.get("DefaultProfile") or {})
    proc = subprocess.run(["defaults", "import", DOMAIN, "-"], input=plistlib.dumps(settings))
    if proc.returncode != 0:
        sys.exit("could not write the iTerm settings")
    print("› iTerm key bindings and profile settings: applied from iterm/keys.plist")
    if profile is None:
        print("! iTerm has no default profile yet, so its key map is not set.")
        print("  Open iTerm once, quit it, then run iterm/install.sh again.")


if __name__ == "__main__":
    {"apply": apply, "save": save}.get(sys.argv[1] if len(sys.argv) > 1 else "", lambda: sys.exit(__doc__))()
