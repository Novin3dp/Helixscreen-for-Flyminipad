#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Mellow FLY Mini Pad (FlyOS-Fast, ARMv7, 480x320 ST7796 + Goodix).
# The device-specific installer owns touch configuration, KlipperScreen handoff,
# and device-tree/SPI changes. This hook only supplies HelixScreen defaults.

platform_pre_start() {
    export HELIX_CACHE_DIR="${HELIX_CACHE_DIR:-/data/helixscreen-state/cache}"
    export HELIX_DISPLAY_BACKEND="${HELIX_DISPLAY_BACKEND:-fbdev}"
    export HELIX_FB_DEVICE="${HELIX_FB_DEVICE:-/dev/fb0}"
    export HELIX_SCREEN_SIZE="${HELIX_SCREEN_SIZE:-tiny}"
    mkdir -p "$HELIX_CACHE_DIR" 2>/dev/null || true
    return 0
}
