#!/bin/bash

# ===============================================
# Modern-Images 一键自动部署脚本
# ===============================================

# --- 1. 定义变量 ---
PROJECT_DIR="/var/www/modern-images"
REPO_URL="https://github.com/1keji/modern-images.git"

# --- 2. 检查依赖 ---
echo "Step 1: 检查依赖 (git, docker, docker-compose)..."
if ! command -v git &> /dev/null; then echo "错误：git 未安装。"; exit 1; fi
if ! command -v docker &> /dev/null; then echo "错误：docker 未安装。"; exit 1; fi
if ! command -v docker-compose &> /dev/null; then echo "错误：docker-compose 未安装。"; exit 1; fi
echo "依赖检查通过。"

# --- 3. 清理旧目录 (如果存在) ---
if [ -d "$PROJECT_DIR" ]; then
    echo "Step 2: 发现旧目录，正在删除 $PROJECT_DIR..."
    rm -rf "$PROJECT_DIR"
fi

# --- 4. 克隆项目 (从作者的官方仓库) ---
echo "Step 3: 正在从 $REPO_URL 克隆项目..."
git clone "$REPO_URL" "$PROJECT_DIR"
if [ $? -ne 0 ]; then echo "错误：git clone 失败。"; exit 1; fi

# --- 5. 进入目录并创建 .env ---
cd "$PROJECT_DIR"
echo "Step 4: 正在创建 .env 配置文件..."
cp env.example .env
if [ $? -ne 0 ]; then echo "错误：复制 env.example 失败。"; exit 1; fi

# --- 6. 自动生成密码并配置 .env ---
echo "Step 5: 正在自动生成随机密码..."
DB_PASS=$(openssl rand -hex 32)
REDIS_PASS=$(openssl rand -hex 32)
SESSION_SECRET=$(openssl rand -hex 64)

sed -i "s/DB_PASSWORD=your_strong_password_here/DB_PASSWORD=${DB_PASS}/" .env
sed -i "s/REDIS_PASSWORD=/REDIS_PASSWORD=${REDIS_PASS}/" .env
sed -i "s/SESSION_SECRET=your_secure_session_secret_here/SESSION_SECRET=${SESSION_SECRET}/" .env
echo ".env 文件配置完毕。"

# --- 7. 启动服务 ---
echo "Step 6: 正在使用 docker-compose 启动所有服务 (这可能需要几分钟)..."
docker-compose up -d
if [ $? -ne 0 ]; then echo "错误：docker-compose up 失败。"; exit 1; fi

# --- 8. 显示最终结果 ---
IP_ADDR=$(hostname -I | awk '{print $1}')
echo "------------------------------------------------------"
echo "🎉 恭喜！Modern-Images 部署成功！"
echo "------------------------------------------------------"
echo ""
echo "请在浏览器中访问："
echo "http://${IP_ADDR}:3000"
echo ""
echo "重要提示：请立即访问该地址注册您的账号，第一个注册的账号将自动成为管理员。"
echo ""