FROM node:20-bookworm-slim

RUN apt-get update && \
    apt-get install -y chromium --no-install-recommends && \
    rm -rf /var/lib/apt/lists/*

ENV PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true
ENV PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium

WORKDIR /challenge
COPY challenge/ .

RUN npm install --production

EXPOSE 1337

CMD ["node", "index.js"]
