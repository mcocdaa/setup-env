#!/bin/bash
# Common utilities sourced by all env scripts

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info()  { echo -e "${GREEN}[INFO]${NC}  $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# Backup then copy — idempotent: skips backup and copy if dst already matches src.
# If dst exists and differs, copies dst to dst.bac.N before overwriting dst.
# Usage: bac_cp <src> <dst>
bac_cp() {
    local src="$1"
    local dst="$2"

    if [ ! -f "$src" ]; then
        log_error "Source file not found: $src"
        return 1
    fi

    if [ -f "$dst" ]; then
        if cmp -s "$src" "$dst"; then
            log_info "Unchanged '${dst}' (already matches '${src}')"
            return 0
        fi
        # Find next available .bac.N suffix
        local n=0
        while [ -f "${dst}.bac.${n}" ]; do
            n=$((n + 1))
        done
        log_warn "Backing up '${dst}' -> '${dst}.bac.${n}'"
        cp "$dst" "${dst}.bac.${n}"
    fi

    cp "$src" "$dst"
    log_info "Copied '${src}' -> '${dst}'"
}

# Backup then copy as root via positional parameters (safe for spaces/special chars)
# Usage: sudo_bac_cp <src> <dst>
sudo_bac_cp() {
    local src="$1"
    local dst="$2"

    sudo bash -c '
        # shellcheck source=/dev/null
        source "$1"
        bac_cp "$2" "$3"
    ' _ "$ROOT_DIR/lib/common.sh" "$src" "$dst"
}

# Root of the install project
ROOT_DIR="$(cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")/.." && pwd)"
export ROOT_DIR
