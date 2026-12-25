#!/usr/bin/env python3
"""Prepare generated artwork into AcidAndNitrogen/Resources/Assets.xcassets."""
import json
from pathlib import Path
from PIL import Image

ARTIFACT_DIR = Path(
    "/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/3d5164d5-af16-4200-b638-0d0a043b833b"
)
ASSETS_DIR = Path("AcidAndNitrogen/Resources/Assets.xcassets")

ASSETS_DIR.mkdir(parents=True, exist_ok=True)

# Root Contents.json
(ASSETS_DIR / "Contents.json").write_text(
    json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n"
)

# AccentColor
accent_dir = ASSETS_DIR / "AccentColor.colorset"
accent_dir.mkdir(exist_ok=True)
(accent_dir / "Contents.json").write_text(
    json.dumps(
        {
            "colors": [
                {
                    "color": {
                        "color-space": "srgb",
                        "components": {
                            "alpha": "1.000",
                            "blue": "0.950",
                            "green": "0.420",
                            "red": "0.680",
                        },
                    },
                    "idiom": "universal",
                }
            ],
            "info": {"author": "xcode", "version": 1},
        },
        indent=2,
    )
    + "\n"
)

# AppIcon (1024x1024 opaque RGB PNG)
icon_dir = ASSETS_DIR / "AppIcon.appiconset"
icon_dir.mkdir(exist_ok=True)
icon_src = sorted(ARTIFACT_DIR.glob("app_icon_*.jpg"))[-1]
img = Image.open(icon_src).convert("RGB").resize((1024, 1024), Image.Resampling.LANCZOS)
img.save(icon_dir / "AppIcon.png", "PNG", optimize=True)
(icon_dir / "Contents.json").write_text(
    json.dumps(
        {
            "images": [
                {
                    "filename": "AppIcon.png",
                    "idiom": "universal",
                    "platform": "ios",
                    "size": "1024x1024",
                }
            ],
            "info": {"author": "xcode", "version": 1},
        },
        indent=2,
    )
    + "\n"
)
print(f"Prepared AppIcon.png from {icon_src.name}")

# Landscape backgrounds
BACKGROUNDS = [
    ("bg_menu", "bg_menu_*.jpg"),
    ("bg_acid_lab", "bg_acid_lab_*.jpg"),
    ("bg_nitrogen_factory", "bg_nitrogen_factory_*.jpg"),
    ("bg_crystal_caverns", "bg_crystal_caverns_*.jpg"),
    ("bg_toxic_jungle", "bg_toxic_jungle_*.jpg"),
    ("bg_frozen_reactor", "bg_frozen_reactor_*.jpg"),
]

for asset_name, pattern in BACKGROUNDS:
    matches = sorted(ARTIFACT_DIR.glob(pattern))
    if not matches:
        raise FileNotFoundError(f"Missing generated asset matching {pattern}")
    src = matches[-1]
    out_dir = ASSETS_DIR / f"{asset_name}.imageset"
    out_dir.mkdir(exist_ok=True)
    im = Image.open(src).convert("RGB")
    # Crop/fit nicely to 1600x900 for crisp retina look with compact IPA size
    im = im.resize((1600, 900), Image.Resampling.LANCZOS)
    im.save(out_dir / f"{asset_name}.jpg", "JPEG", quality=86, optimize=True)
    (out_dir / "Contents.json").write_text(
        json.dumps(
            {
                "images": [
                    {
                        "filename": f"{asset_name}.jpg",
                        "idiom": "universal",
                        "scale": "1x",
                    },
                    {"idiom": "universal", "scale": "2x"},
                    {"idiom": "universal", "scale": "3x"},
                ],
                "info": {"author": "xcode", "version": 1},
            },
            indent=2,
        )
        + "\n"
    )
    print(f"Prepared {asset_name}.jpg from {src.name}")
