FROM docker.io/nikolaik/python-nodejs:python3.11-nodejs23


RUN apt-get update && apt-get install -y \
    ripgrep ffmpeg git nginx lsof build-essential psmisc \
    && rm -rf /var/lib/apt/lists/*

#RUN curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash
RUN pip install --no-cache-dir git+https://github.com/NousResearch/hermes-agent.git
RUN pip3 install --no-cache-dir huggingface_hub python-telegram-bot --break-system-packages

COPY entrypoint.sh /entrypoint.sh
COPY nginx.conf /etc/nginx/nginx.conf
COPY apps.conf /etc/nginx/conf.d/apps.conf

RUN chmod +x /entrypoint.sh

RUN npm install -g pnpm pm2 hermes-web-ui

ENV PATH=/root/.local/bin:$PATH

WORKDIR /app
COPY sync.py .



EXPOSE 5700

ENTRYPOINT ["/entrypoint.sh"]


