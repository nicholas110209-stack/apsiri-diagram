#!/bin/bash
# draw.io 二次开发版 - 构建脚本
# 用法: ./build.sh [你的drawio fork地址]
# 或:   ./build.sh local  # 使用本地 drawio-src 目录（需先 git clone）

set -e
cd "$(dirname "$0")"

if [ "$1" = "local" ]; then
  echo "=== 使用本地源码构建 ==="
  if [ ! -d "drawio-src" ]; then
    echo "请先克隆: git clone https://github.com/jgraph/drawio.git drawio-src"
    exit 1
  fi
  sudo docker build -f Dockerfile.local -t drawio-custom:latest .
else
  REPO="${1:-https://github.com/jgraph/drawio.git}"
  BRANCH="${2:-dev}"
  echo "=== draw.io 二次开发版构建 ==="
  echo "源码仓库: $REPO"
  echo "分支: $BRANCH"
  echo ""
  sudo docker build \
    --build-arg DRAWIO_REPO="$REPO" \
    --build-arg DRAWIO_BRANCH="$BRANCH" \
    -t drawio-custom:latest .
fi

echo ""
echo "构建完成。启动命令:"
echo "  sudo docker run -d --name drawio --network drawio-network -p 8080:8080 \\"
echo "    -e DRAWIO_OFFLINE_MODE=1 \\"
echo "    -e DRAWIO_SERVER_URL=\"http://43.138.137.224/drawio/\" \\"
echo "    --restart unless-stopped drawio-custom:latest"
