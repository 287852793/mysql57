#!/bin/bash
cd `dirname $0`

# ==========================================
# MySQL 5.7 Docker 启动脚本
# 适用镜像: mysql:5.7.44
# ==========================================

# --- 配置区域 (可根据需要修改) ---
CONTAINER_NAME="mysql"       # 容器名称
HOST_PORT=3306                      # 宿主机端口 (如被占用可改为 33060 等)
CONTAINER_PORT=3306                 # 容器内部端口 (固定为 3306)
ROOT_PASSWORD="123456"          # 设置 root 密码
DATA_DIR="./volumes/data"             # 数据存放目录 (相对路径)
CONF_DIR="./volumes/conf"             # 配置文件目录 (可选)

# --- 自动创建目录 ---
mkdir -p "$DATA_DIR"
mkdir -p "$CONF_DIR"

echo "👉 [INFO] 正在检查并清理旧容器..."
# 停止并删除同名旧容器，避免冲突
docker stop "$CONTAINER_NAME" &>/dev/null || true
docker rm "$CONTAINER_NAME" &>/dev/null || true

echo "👉 [INFO] 正在启动 MySQL 容器..."
# --- 核心启动命令 ---
docker run -d \
  --name "$CONTAINER_NAME" \
  --privileged=true \
  -p "$HOST_PORT":"$CONTAINER_PORT" \
  -e MYSQL_ROOT_PASSWORD="$ROOT_PASSWORD" \
  -v "$DATA_DIR:/var/lib/mysql" \
  -v /etc/localtime:/etc/localtime:ro \
  --restart=always \
  mysql:5.7.44 \
  --character-set-server=utf8mb4 \
  --collation-server=utf8mb4_general_ci \
  --default-authentication-plugin=mysql_native_password

# --- 结果反馈 ---
if [ $? -eq 0 ]; then
    echo "✅ [SUCCESS] 容器启动成功！"
    echo "----------------------------------------"
    echo "   容器名称: $CONTAINER_NAME"
    echo "   访问端口: $HOST_PORT"
    echo "   Root密码: $ROOT_PASSWORD"
    echo "   数据目录: $(pwd)/$DATA_DIR"
    echo "----------------------------------------"
else
    echo "❌ [ERROR] 容器启动失败，请检查 Docker 日志。"
fi