# Copyright (c) 2026 randymu
# Executed by dmgbuild; inputs are supplied by package-dmg.command.
from pathlib import Path

app = Path(defines["app"])
documents = Path(defines["documents"])
files = [str(app), str(documents)]
symlinks = {"Applications": "/Applications"}
format = "UDZO"
filesystem = "HFS+"
icon = str(Path(defines["icon"]))
background = str(Path(defines["background"]))
window_rect = ((180, 100), (760, 620))
default_view = "icon-view"
show_toolbar = False
show_sidebar = False
show_status_bar = False
show_tab_view = False
show_pathbar = False
arrange_by = None
icon_size = 92
text_size = 13
icon_locations = {
    "UnplugCue.app": (190, 225),
    "Applications": (570, 225),
    documents.name: (380, 385),
    # Keep support artwork outside the install area even when Finder shows hidden files.
    ".background.tiff": (1200, 40),
    ".VolumeIcon.icns": (1400, 40),
}
hide = [".background.tiff", ".VolumeIcon.icns"]
# Do not use SetFile on the signed app: FinderInfo xattrs fail strict signature validation after copying.
hide_extensions = []
