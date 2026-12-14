# setup-env — 模块化环境安装工具

项目用固定路由 `main.sh` 分发到 `env/<name>/main.sh`，每个环境自包含。

## 核心约定

- `main.sh` 是路由，保持精简。新增环境 = 新建 `env/<name>/` 目录，路由自动发现，并将剩余参数 `"$@"` 透传给 `env/<name>/main.sh`。
- 每个 `env/<name>/main.sh` 接受 `<command>` 作为第一个参数，`[[ $# -gt 0 ]] && shift` 后 `exec bash "$ENV_DIR/$COMMAND.sh" "$@"`。
- 所有脚本启用 `set -euo pipefail`，支持 `-h` / `--help`，所有错误消息必须输出至 `stderr`（`>&2` 或 `log_error`）。
- `lib/common.sh` 提供幂等 `bac_cp`（`cmp -s` 一致则跳过，不一致则先备份至 `.bac.N`）、`sudo_bac_cp`（通过位置参数安全提权调用 `bac_cp`）和 `log_info/warn/error`。所有配置文件覆盖（含 `apt`/`uv`/`docker`/`k3s`/`kubeadm`）均经 `bac_cp` / `sudo_bac_cp`。
- `env/new-api/install.sh` 必须将含 `SQL_DSN` 的 `0600` `.env` 文件放在挂载卷 `$DATA_DIR` 之外（默认 `${DATA_DIR}.env`），并在日志中脱敏含 `@` 的密码。
- 镜像配置写在文件里（`mirror.conf` / `daemon.json` / `registries.yaml` / `certs.d/*/hosts.toml`），不硬编码在脚本中；CLI 参数可覆盖。
- 每个 `env/<name>/` 有自己的 `.gitignore`，如下载的 `install_docker.sh` 不提交。

## 安装脚本的交互策略

- **Docker**：官方脚本可信，仅对 `apt-get` 行移除 `-qq` 让输出可见（不得全局删除 `>/dev/null`），保留 `-y` 和 `DEBIAN_FRONTEND`。
- **apt 系（`npm`、`pre-commit` 的 apt 回退等）**：不用 `-y` 和 `DEBIAN_FRONTEND=noninteractive`，让用户确认待装包列表。
- **curl | sh 系（`uv`、`k3s`）**：官方安装器保持原样。

## 文件说明

- `lib/common.sh` — 共享工具库（`bac_cp`、`sudo_bac_cp`、`log_info/warn/error`），被各 env 脚本 `source`
- `env/<name>/main.sh` — 入口，解析 command 并分发
- `env/<name>/mirror.conf` — 镜像 URL（apt、uv、npm 用此格式）
- `env/docker/daemon.json` — Docker registry-mirrors 配置
- `env/k3s/registries.yaml` — k3s containerd 镜像配置
- `env/kubeadm/certs.d/<reg>/hosts.toml` — containerd `certs.d` 镜像配置
- `CLAUDE.md` — 指向 `AGENTS.md` 的相对软链接

## 验证命令

```bash
bash tests/smoke_test.sh
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 -n1 bash -n
# 若已安装 shellcheck：
find . -name '*.sh' -not -path './.git/*' -print0 | xargs -0 shellcheck
```
