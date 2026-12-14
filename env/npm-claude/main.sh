#!/bin/bash
# npm-claude env — @anthropic-ai/claude-code
set -euo pipefail
ENV_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"

show_help() {
    cat <<EOF
Usage: main.sh npm-claude <command>

Commands:
  install     Install @anthropic-ai/claude-code globally via npm
              Requires npm to be installed first (main.sh npm install).

  -h, --help  Show this help message

Examples:
  main.sh npm-claude install
  main.sh npm-claude install -h (show install help)
EOF
}

COMMAND="${1:-install}"

if [ "$COMMAND" = "-h" ] || [ "$COMMAND" = "--help" ]; then
    show_help
    exit 0
fi

[[ $# -gt 0 ]] && shift

case "$COMMAND" in
    install)
        exec bash "$ENV_DIR/install.sh" "$@"
        ;;
    *)
        echo "Unknown command: $COMMAND" >&2
        echo "Run 'main.sh npm-claude -h' for usage." >&2
        exit 1
        ;;
esac
