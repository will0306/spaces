# will0306-spaces

[中文](#中文说明) | [English](#english)

---

## 中文说明

### 项目简介

`will0306-spaces` 是一个用于托管 **Hugging Face Spaces** 部署项目的仓库。  
当前仓库仅包含一个已部署项目：**Hermes**。

该项目采用 **Docker Space** 方式运行，围绕 Hermes 的启动、Web UI 暴露、运行状态恢复以及自动备份进行配置，适合作为在 Hugging Face Spaces 上部署 Hermes 的基础模板。

### 当前状态

- 部署平台：Hugging Face Spaces
- 当前可用项目：Hermes
- Space 类型：Docker
- 对外服务端口：`5700`
- 核心运行组件：`nginx`、`pm2`、`hermes gateway`、`hermes-web-ui`

### 仓库结构

```text
.
├── README.md
└── Hermes/
    ├── README.md
    ├── Dockerfile
    ├── entrypoint.sh
    ├── nginx.conf
    ├── apps.conf
    ├── sync.py
    └── sync-dataset.py
```

### Hermes 项目说明

`Hermes/` 是当前实际用于 Hugging Face Space 部署的目录，主要负责以下工作：

- 基于 Docker 构建运行环境
- 安装并启动 `hermes-agent`
- 启动 `hermes-web-ui`
- 通过 `nginx` 对外提供统一访问入口
- 启动时自动尝试从 Hugging Face Dataset 恢复历史备份
- 运行期间定时将关键数据回传到 Hugging Face Dataset

### 启动流程

容器启动后，当前实现会按以下顺序执行：

1. 输出基础运行信息
2. 检查 `HF_DATASET` 与 `HF_TOKEN` 是否已配置
3. 若已配置，则执行自动恢复
4. 清理旧的 PM2 状态文件与历史进程
5. 启动 `nginx`
6. 通过 `pm2` 启动 `hermes gateway` 与 `hermes-web-ui`
7. 在后台启动定时备份任务（每 10 分钟执行一次）

### 备份与恢复机制

当前项目使用 `Hermes/sync.py` 进行备份与恢复。

#### 需要配置的 Secrets

在 Hugging Face Space 中建议配置以下 Secrets：

- `HF_DATASET`：用于存放备份文件的 Hugging Face Dataset 仓库名
- `HF_TOKEN`：具有访问对应 Dataset 权限的 Hugging Face Token
- `HF_BACKUP_FILENAME`：可选，备份文件名，默认值为 `latest_backup.tar.gz`

#### 默认备份内容

当前脚本默认同步以下路径：

- `/root/.hermes`
- `/root/.pm2/dump.pm2`
- `/root/hermes-web-ui`

#### 手动命令

备份：

```bash
python /app/sync.py backup
```

恢复：

```bash
python /app/sync.py restore
```

### 运行环境

根据当前 `Dockerfile`，项目运行环境包含：

- Python 3.11
- Node.js 23
- nginx
- pm2
- `hermes-agent`
- `hermes-web-ui`
- `huggingface_hub`

### 适用场景

该仓库目前适用于以下场景：

- 在 Hugging Face Spaces 中快速部署 Hermes
- 使用 Hugging Face Dataset 进行轻量级状态持久化
- 在容器重启后快速恢复 Hermes 的运行环境与配置

### 维护建议

如果后续会在同一仓库中加入更多 Hugging Face Spaces 项目，建议采用以下组织方式：

- 每个 Space 单独使用一个目录
- 每个目录维护自己的说明文档
- 根目录 `README.md` 用于统一展示项目列表、用途与状态

---

## English

### Overview

`will0306-spaces` is a repository for hosting projects deployed on **Hugging Face Spaces**.  
At the moment, the repository contains only one active project: **Hermes**.

This project is built as a **Docker Space** and provides a practical deployment setup for running Hermes with a web interface, reverse proxying, state restoration, and scheduled backup support.

### Current Status

- Deployment platform: Hugging Face Spaces
- Current available project: Hermes
- Space type: Docker
- Public service port: `5700`
- Core runtime components: `nginx`, `pm2`, `hermes gateway`, `hermes-web-ui`

### Repository Structure

```text
.
├── README.md
└── Hermes/
    ├── README.md
    ├── Dockerfile
    ├── entrypoint.sh
    ├── nginx.conf
    ├── apps.conf
    ├── sync.py
    └── sync-dataset.py
```

### About Hermes

The `Hermes/` directory contains the actual Hugging Face Space deployment files. Its responsibilities include:

- Building the runtime environment with Docker
- Installing and starting `hermes-agent`
- Launching `hermes-web-ui`
- Exposing the application through `nginx`
- Restoring previous runtime state from a Hugging Face Dataset at startup
- Periodically backing up important runtime data to a Hugging Face Dataset

### Startup Flow

When the container starts, the current implementation performs the following steps:

1. Print basic runtime information
2. Check whether `HF_DATASET` and `HF_TOKEN` are configured
3. Run automatic restore if backup settings are available
4. Clean old PM2 state files and stale processes
5. Start `nginx`
6. Launch `hermes gateway` and `hermes-web-ui` through `pm2`
7. Start a background scheduled backup loop running every 10 minutes

### Backup and Restore

The project currently uses `Hermes/sync.py` to handle backup and restore operations.

#### Required Secrets

The following Secrets are recommended in the Hugging Face Space settings:

- `HF_DATASET`: the Hugging Face Dataset repository used to store backups
- `HF_TOKEN`: a Hugging Face token with permission to access that Dataset
- `HF_BACKUP_FILENAME`: optional custom backup filename, default is `latest_backup.tar.gz`

#### Default Backup Paths

The current script backs up these paths by default:

- `/root/.hermes`
- `/root/.pm2/dump.pm2`
- `/root/hermes-web-ui`

#### Manual Commands

Backup:

```bash
python /app/sync.py backup
```

Restore:

```bash
python /app/sync.py restore
```

### Runtime Environment

According to the current `Dockerfile`, the runtime environment includes:

- Python 3.11
- Node.js 23
- nginx
- pm2
- `hermes-agent`
- `hermes-web-ui`
- `huggingface_hub`

### Use Cases

This repository is currently suitable for:

- Deploying Hermes quickly on Hugging Face Spaces
- Using a Hugging Face Dataset for lightweight persistence
- Restoring Hermes state and configuration after container restarts

### Maintenance Recommendation

If more Hugging Face Spaces projects are added in the future, a recommended repository structure would be:

- one directory per Space
- one local README per project
- one root-level `README.md` for overall project presentation and navigation

---

## Notes

- At present, this repository contains only the `Hermes` project.
- `Hermes/README.md` mainly serves as the Space-level configuration and runtime note.
- This root `README.md` is intended to document the repository at the project level.
