#!/bin/bash
# npm env — Node.js + npm
set -euo pipefail
ENV_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"

show_help() {
    cat <<EOF
Usage: main.sh npm <command> [args...]

Commands:
  install     Install Node.js + npm via apt
              Optionally configure apt mirror first: APT_MIRROR=<url> main.sh npm install

  mirror      Configure npm registry mirror
              Default: https://registry.npmmirror.com
              Usage: main.sh npm mirror [registry_url]

  -h, --help  Show this help message

Examples:
  main.sh npm install
  APT_MIRROR=https://mirrors.tuna.tsinghua.edu.cn main.sh npm install
  main.sh npm mirror
  main.sh npm mirror https://registry.npmjs.org
  main.sh npm install -h       (show install help)
EOF
}

COMMAND="${1:-install}"

if [ "$COMMAND" = "-h" ] || [ "$COMMAND" = "--help" ]; then
    show_help
    exit 0
fi

[[ $# -gt 0 ]] && shift

case "$COMMAND" in
    install|mirror)
        exec bash "$ENV_DIR/$COMMAND.sh" "$@"
        ;;
    *)
        echo "Unknown command: $COMMAND" >&2
        echo "Run 'main.sh npm -h' for usage." >&2
        exit 1
        ;;
esac
