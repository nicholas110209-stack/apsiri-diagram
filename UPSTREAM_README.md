# draw.io 二次开发版

完全自主运行、可自由修改的 draw.io 部署方案。基于 [jgraph/drawio](https://github.com/jgraph/drawio) 开源项目（Apache 2.0 许可）。

## 特性

- **完全离线**：不依赖 app.diagrams.net，内网可运行
- **可修改**：从源码构建，支持 Fork 后自定义开发
- **子路径支持**：通过 DRAWIO_SERVER_URL 配置 /drawio 等子路径

## 快速部署

```bash
# 1. 构建（使用官方源码，约 5-10 分钟）
cd /home/ubuntu/drawio-custom
./build.sh

# 2. 停止旧容器并启动新版本
sudo docker stop drawio 2>/dev/null
sudo docker rm drawio 2>/dev/null
sudo docker run -d --name drawio --network drawio-network -p 8080:8080 \
  -e DRAWIO_OFFLINE_MODE=1 \
  -e DRAWIO_SERVER_URL="http://43.138.137.224/drawio/" \
  --restart unless-stopped drawio-custom:latest

# 3. 访问 http://43.138.137.224/drawio/
```

## 二次开发流程

### 方式一：使用自己的 Fork

1. Fork [jgraph/drawio](https://github.com/jgraph/drawio) 到你的 GitHub
2. 在 Fork 中修改源码（如界面、功能、汉化等）
3. 构建时指定你的仓库：

```bash
./build.sh https://github.com/你的用户名/drawio.git dev
```

### 方式二：本地修改后构建

1. 克隆 drawio 到本地：
```bash
git clone https://github.com/jgraph/drawio.git drawio-src
cd drawio-src
```

2. 修改源码（核心在 `src/main/webapp/js/grapheditor/`）
3. 在 Dockerfile 中取消注释并配置：
```dockerfile
# COPY custom/ /build/drawio/
```
将你的 `drawio-src` 复制到 `custom/` 目录

4. 构建：`./build.sh`

## 环境变量

| 变量 | 说明 |
|------|------|
| DRAWIO_OFFLINE_MODE | 1=离线模式，禁用云存储 |
| DRAWIO_SERVER_URL | 部署 URL，如 http://域名/drawio/ |
| DRAWIO_CONFIG | JSON 配置，详见 draw.io 文档 |

## 目录结构

```
drawio-custom/
├── Dockerfile          # 构建配置
├── docker-entrypoint.sh # 启动脚本
├── build.sh            # 构建脚本
├── README.md           # 本说明
└── custom/             # (可选) 自定义源码覆盖
```

## 与官方镜像区别

- 从源码构建，可指定任意 Fork/分支
- 支持通过 `custom/` 目录注入修改
- 其余行为与 jgraph/drawio 一致
