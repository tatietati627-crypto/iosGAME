#!/usr/bin/env python3
"""Offline structural validator for ACID & NITROGEN levels, assets, and sounds."""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVEL_FILE = ROOT / "AcidAndNitrogen/Models/LevelCatalog.swift"
ASSETS_DIR = ROOT / "AcidAndNitrogen/Resources/Assets.xcassets"
SOUNDS_DIR = ROOT / "AcidAndNitrogen/Resources/Sounds"

EXPECTED_BG = [
    "bg_menu",
    "bg_acid_lab",
    "bg_nitrogen_factory",
    "bg_crystal_caverns",
    "bg_toxic_jungle",
    "bg_frozen_reactor",
]

EXPECTED_SOUNDS = [
    "jump.wav",
    "land.wav",
    "acid.wav",
    "freeze.wav",
    "switch.wav",
    "crystal.wav",
    "secret.wav",
    "portal.wav",
    "hurt.wav",
    "click.wav",
    "hero_switch.wav",
]

def main() -> int:
    errors = []
    if not LEVEL_FILE.exists():
        errors.append("Missing LevelCatalog.swift")
    else:
        text = LEVEL_FILE.read_text(encoding="utf-8")
        level_ids = re.findall(r"LevelDefinition\(\s*id:\s*(\d+),", text)
        world_ids = re.findall(r"WorldDefinition\(\s*id:\s*(\d+),", text)
        print(f"Found {len(world_ids)} worlds: {world_ids}")
        print(f"Found {len(level_ids)} levels: {level_ids}")
        if len(world_ids) != 5:
            errors.append(f"Expected 5 worlds, found {len(world_ids)}")
        if len(level_ids) != 10:
            errors.append(f"Expected 10 levels, found {len(level_ids)}")
        if [int(x) for x in level_ids] != list(range(1, 11)):
            errors.append(f"Level IDs must be 1..10, got {level_ids}")

        collectibles = re.findall(r"CollectibleSpec\(id:\s*\"([^\"]+)\"", text)
        if len(collectibles) != len(set(collectibles)):
            errors.append("Duplicate collectible IDs detected!")
        print(f"Validated {len(collectibles)} unique collectibles")

        secrets = re.findall(r"SecretZoneSpec\(id:\s*\"([^\"]+)\"", text)
        if len(secrets) < 10:
            errors.append(f"Expected >= 10 secret zones, found {len(secrets)}")
        print(f"Validated {len(secrets)} secret zones")

    # Verify AppIcon
    icon = ASSETS_DIR / "AppIcon.appiconset/AppIcon.png"
    if not icon.exists() or icon.stat().st_size == 0:
        errors.append("Missing or empty AppIcon.png")

    # Verify background imagesets
    for bg in EXPECTED_BG:
        path = ASSETS_DIR / f"{bg}.imageset/{bg}.jpg"
        if not path.exists() or path.stat().st_size == 0:
            errors.append(f"Missing or empty background asset: {path}")

    # Verify WAV sound effects
    for s in EXPECTED_SOUNDS:
        path = SOUNDS_DIR / s
        if not path.exists() or path.stat().st_size == 0:
            errors.append(f"Missing or empty sound effect: {path}")

    if errors:
        for e in errors:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1

    print("ALL LEVEL, ASSET, AND SOUND VALIDATIONS PASSED.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
