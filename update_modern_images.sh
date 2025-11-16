#!/bin/bash

# ===============================================
# Modern-Images 一键安全更新脚本
# ===============================================

PROJECT_DIR="/var/www/modern-images"

echo "Step 1: 正在进入项目目录..."
cd "$PROJECT_DIR" || { echo "错误：目录 $PROJECT_DIR 不存在。"; exit 1; }

echo "Step 2: 正在从官方仓库拉取最新的代码..."
git pull
if [ $? -ne 0 ]; then echo "错误：git pull 失败。"; exit 1; fi

echo "Step 3: 正在重新构建 app 镜像 (这可能需要几分钟)..."
docker-compose build --no-cache app
if [ $? -ne 0 ]; then echo "错误：docker-compose build 失败。"; exit 1; fi

echo "Step 4: 正在重启服务以应用更新..."
docker-compose up -d
if [ $? -ne 0 ]; then echo "错误：docker-compose up 失败。"; exit 1; fi

echo "------------------------------------------------------"
echo "🎉 恭喜！Modern-Images 更新完成！"
echo "------------------------------------------------------"