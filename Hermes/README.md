---
title: Hermes
emoji: 🤖
colorFrom: green
colorTo: blue
sdk: docker
pinned: false
app_port: 5700
short_description: Hermes
---

Check out the configuration reference at https://huggingface.co/docs/hub/spaces-config-reference   
Secrets：   
HF_DATASET:Hugging Face dataset 仓库名    
HF_TOKEN:Hugging Face Token   
TELEGRAM_BASE_URL: Telegram API 基础地址，用于自定义 Telegram 服务器地址   

## 关于备份可以让AI建立定时任务执行以下代码
```
python /app/sync.py backup
```
```
python /app/sync.py restore
```

