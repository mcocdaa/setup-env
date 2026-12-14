#!/bin/bash
# apt env — system package manager mirror configuration
set -euo pipefail
ENV_DIR="$(cd "$(dirname "$(realpath "$0")")" && pwd)"

show_help() {
    cat <<EOF
Usage: main.sh apt <command> [args...]

Commands:
  mirror      Configure apt sources mirror
              Backs up /etc/apt/sources.list, then replaces with mirror URLs.
              Mirror URL read from env/apt/mirror.conf (edit to change).

  -h, --help  Show this help message

Examples:
  main.sh apt mirror
  main.sh apt mirror https://mirrors.aliyun.com
  main.sh apt mirror https://mirrors.ustc.edu.cn
EOF
}

COMMAND="${1:-mirror}"

if [ "$COMMAND" = "-h" ] || [ "$COMMAND" = "--help" ]; then
    show_help
    exit 0
fi

[[ $# -gt 0 ]] && shift

case "$COMMAND" in
    mirror)
        exec bash "$ENV_DIR/mirror.sh" "$@"
        ;;
    *)
        echo "Unknown command: $COMMAND" >&2
        echo "Run 'main.sh apt -h' for usage." >&2
        exit 1
        ;;
esac
