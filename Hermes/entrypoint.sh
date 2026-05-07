#!/bin/bash

node -v

echo -e "======================恢复备份========================\n"

if [ -n "$HF_DATASET" ] && [ -n "$HF_TOKEN" ]; then
  echo "##########从 Hugging Face dataset 恢复备份############"
  python /app/sync.py restore
  echo "恢复流程结束."
else
  echo "没有检测到 HF_DATASET 或 HF_TOKEN，跳过恢复"
fi

echo -e "======================清理 PM2 运行时状态========================\n"
rm -f /root/.pm2/pm2.pid /root/.pm2/rpc.sock /root/.pm2/pub.sock
rm -rf /root/.pm2/pids

echo -e "======================清理 hermes-web-ui 旧进程========================\n"
hermes-web-ui stop >/dev/null 2>&1 || true
pkill -f "/usr/local/bin/hermes-web-ui start" >/dev/null 2>&1 || true
pkill -f "/usr/local/lib/node_modules/hermes-web-ui/dist/server/index.js" >/dev/null 2>&1 || true

echo -e "======================替换tg服务器========================\n"
if [ -n "$TELEGRAM_BASE_URL" ]; then
  cp  /usr/local/lib/python3.11/site-packages/gateway/platforms/telegram.py /tmp/ && sed -i '/custom_base_url = self.config.extra.get("base_url")/a\
            if not custom_base_url:\
                custom_base_url = "'"$TELEGRAM_BASE_URL"'"
' /usr/local/lib/python3.11/site-packages/gateway/platforms/telegram.py && echo "$TELEGRAM_BASE_URL"
fi


echo -e "======================启动nginx========================\n"
nginx -s reload 2>/dev/null || nginx -c /etc/nginx/nginx.conf
echo -e "nginx启动成功...\n"


echo -e "======================启动pm2服务========================\n"
if [ -f /root/.pm2/dump.pm2 ]; then
  echo "Dump exists, restoring..."
  pm2 resurrect
else
  echo "No dump, starting fresh..."
  pm2 start "hermes gateway run --replace" --name "hermes-default"
  pm2 start "hermes-web-ui start" --name "hermes-web-ui"
  pm2 startup
  pm2 save
fi

echo -e "======================启动定时备份========================\n"
BACKUP_LOG_FILE=/var/log/hermes-backup.log
touch "$BACKUP_LOG_FILE"
(
  while true; do
    sleep 600
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting backup" >> "$BACKUP_LOG_FILE"
    if python3 /app/sync.py backup >> "$BACKUP_LOG_FILE" 2>&1; then
      echo "[$(date '+%Y-%m-%d %H:%M:%S')] Backup finished" >> "$BACKUP_LOG_FILE"
    else
      echo "[$(date '+%Y-%m-%d %H:%M:%S')] Backup failed" >> "$BACKUP_LOG_FILE"
    fi
  done
) &

# echo -e "======================启动Web服务========================\n"
# hermes-web-ui start


tail -f /dev/null
exec "$@"
