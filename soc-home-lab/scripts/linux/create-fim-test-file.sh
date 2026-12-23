#!/usr/bin/env bash
# Creates or updates a harmless marker file in the dedicated SOC lab FIM directory.
set -euo pipefail

WATCH_DIR="${SOC_LAB_FIM_DIR:-/var/tmp/soc-lab-watch}"
mkdir -p "$WATCH_DIR"
FILE="$WATCH_DIR/fim-validation.txt"
printf 'SOC-LAB FIM validation\nUpdated: %s\n' "$(date --iso-8601=seconds)" > "$FILE"
printf 'Created/updated: %s\n' "$FILE"
printf 'Now check the Wazuh FIM events for this endpoint.\n'
