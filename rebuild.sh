#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${NIXOS_CONFIG_DIR:-$HOME/.config/nixos}"
NIXOS_LOG_FILE="$CONFIG_DIR/rebuild.log"

die() { echo "error: $*" >&2; exit 1; }

usage() {
    cat <<EOF
Usage: $(basename "$0") <target> [-h] [-u] [-v] [-b] [--no-push]

Options:
  -h, --help            Show this help
  -u, --update          Update flake inputs 
  -v, --verbose         Show build logs 
  -b, --boot            Apply rebuild after boot 
  -t, --target-host     HOST  Deploy to remote host over SSH (e.g. user@example)
      --no-push         Commit but do not push
EOF
}

[[ $# -eq 0 ]] && { usage; exit 1; }

TARGET="$1"; shift

UPDATE_FLAKES=false
VERBOSE=false
PUSH=true
BOOT=false
TARGET_HOST=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)     usage; exit 0 ;;
        -u|--update)   UPDATE_FLAKES=true ;;
        -v|--verbose)  VERBOSE=true ;;
        -b|--boot)     BOOT=true ;;
        -t|--target-host)
            [[ $# -ge 2 ]] || die "--target-host needs a value"
            TARGET_HOST="$2"; shift ;;
        --no-push)     PUSH=false ;;
        -*) die "unknown option: $1" ;;
        *)  die "unexpected argument: $1" ;;
    esac
    shift
done

[[ -d "$CONFIG_DIR" ]] || die "config dir not found: $CONFIG_DIR"

sudo -v || die "sudo auth failed"
while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done &
SUDO_KEEPALIVE_PID=$!

pushd "$CONFIG_DIR" > /dev/null

trap 'popd > /dev/null; kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

git pull --rebase --autostash

git diff -U0 --color=always -- '*.nix' || true

if [[ "$UPDATE_FLAKES" == true ]]; then
    echo "Updating flake inputs..."
    nix flake update --accept-flake-config
fi

if [[ -n "$TARGET_HOST" ]]; then
    REBUILD_CMD=(nixos-rebuild $( $BOOT && echo boot || echo switch ) --target-host "$TARGET_HOST" --sudo --install-bootloader)
else
    REBUILD_CMD=(sudo nixos-rebuild $( $BOOT && echo boot || echo switch ))
fi
REBUILD_CMD+=(--option allowed-uris "https:// http://")
REBUILD_CMD+=(--flake "${CONFIG_DIR}#${TARGET}" --accept-flake-config)

echo "NixOS Rebuilding for $TARGET..."

if [[ "$VERBOSE" == true ]]; then
    REBUILD_CMD+=(-L --show-trace)
    "${REBUILD_CMD[@]}" 2>&1 | tee "$NIXOS_LOG_FILE"
    REBUILD_EXIT_STATUS=${PIPESTATUS[0]}
else
    "${REBUILD_CMD[@]}" &> "$NIXOS_LOG_FILE"
    REBUILD_EXIT_STATUS=$?
fi

if [[ $REBUILD_EXIT_STATUS -ne 0 ]]; then
    echo "Rebuild failed." >&2
    if [[ "$VERBOSE" != true ]]; then
        echo "--- Errors ---" >&2
        grep --color=always -i -A3 "error" "$NIXOS_LOG_FILE" \
            || cat "$NIXOS_LOG_FILE"
    fi
    exit "$REBUILD_EXIT_STATUS"
fi

git add -A

if ! git diff --cached --quiet; then
        if [[ -n "$TARGET_HOST" ]]; then
        git commit -m "nixos: ${TARGET} deployed to ${TARGET_HOST}"
    else
        gen=$(nixos-rebuild list-generations | awk 'NR>1 && /True/{print $1}')
        git commit -m "nixos: ${TARGET} generation ${gen}"
    fi

    if [[ "$PUSH" == true ]]; then
        git push
        echo "Changes pushed!"
    else
        echo "Committed, not pushed."
    fi
else
    echo "No changes to commit."
    if [[ "$PUSH" == true ]] \
        && git rev-list HEAD@{upstream}..HEAD 2>/dev/null | grep -q .; then
        git push
        echo "Pushed existing unpushed commits."
    fi
fi
 
echo "Rebuild successful!"
