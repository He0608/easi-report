#!/bin/bash
# 保持HTTP服务器和SSH隧道运行的守护脚本

LOG="/tmp/easi-watchdog.log"

# 确保HTTP服务器在跑
if ! pgrep -f "http.server 8080" > /dev/null; then
  cd /root/.openclaw/workspace/easi_report
  nohup python3 -m http.server 8080 > /dev/null 2>&1 &
  echo "$(date) HTTP server restarted" >> $LOG
fi

# 确保SSH隧道在跑
if ! pgrep -f "localhost.run" > /dev/null; then
  nohup ssh -o StrictHostKeyChecking=no -o ServerAliveInterval=30 -o ServerAliveCountMax=3 -N -R 80:localhost:8080 nokey@localhost.run > /tmp/tunnel.log 2>&1 &
  echo "$(date) Tunnel restarted" >> $LOG
  # 等待新URL生成
  sleep 10
fi

# 提取当前URL保存到文件
URL=$(grep -oP 'https://[a-z0-9]+\.lhr\.life' /tmp/tunnel.log 2>/dev/null | tail -1)
if [ -n "$URL" ]; then
  echo "$URL" > /tmp/easi-current-url.txt
fi
