#!/bin/bash
# 部署 draw.io 二次开发版（替换现有 drawio 容器）

set -e
cd "$(dirname "$0")"

echo "=== 部署 draw.io 二次开发版 ==="

# 若镜像不存在则构建
if ! sudo docker images drawio-custom:latest -q | grep -q .; then
  echo "构建镜像..."
  ./build.sh
fi

# 停止并移除旧容器
sudo docker stop drawio 2>/dev/null || true
sudo docker rm drawio 2>/dev/null || true

# 启动新容器
sudo docker run -d --name drawio --network drawio-network -p 8080:8080 \
  -e DRAWIO_OFFLINE_MODE=1 \
  -e DRAWIO_SERVER_URL="http://43.138.137.224/drawio/" \
  --restart unless-stopped drawio-custom:latest

echo ""
echo "部署完成。访问: http://43.138.137.224/drawio/"
