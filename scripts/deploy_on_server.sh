#!/usr/bin/env bash

#!/usr/bin/env bash
set -euo pipefail

cd /opt/mini-python-service
export PATH="$HOME/.local/bin:$PATH"

# 显式创建/确保 .venv 存在
uv venv

# 推荐仍然用 sync 来装依赖（项目模式）
uv sync

sudo systemctl restart mini-python-service
sudo systemctl status mini-python-service

for i in {1..20}; do
  if curl -sf http://127.0.0.1:8000/healthz >/dev/null; then
    echo "healthz ok"
    exit 0
  fi
  echo "waiting service... ($i/20)"
  sleep 1
done

echo "healthz failed"
sudo /bin/systemctl status mini-python-service --no-pager || true
sudo /bin/journalctl -u mini-python-service -n 50 --no-pager || true
echo "deploy ok"