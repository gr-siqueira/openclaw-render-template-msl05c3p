FROM node:22.22.3-slim

RUN apt-get update && apt-get install -y \
    git \
    curl \
    procps \
    python3 \
    make \
    g++ \
    cron \
    tini \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Install Bun
RUN curl -fsSL https://bun.sh/install | bash

ENV PATH="/root/.bun/bin:/app/node_modules/.bin:$PATH"

WORKDIR /app

COPY package.json ./

RUN npm install --omit=dev --prefer-online \
    && npm cache clean --force

# Install GBrain
RUN git clone https://github.com/garrytan/gbrain.git /opt/gbrain \
    && cd /opt/gbrain \
    && bun install \
    && bun link

ENV ALPHACLAW_ROOT_DIR=/data

RUN mkdir -p /data

EXPOSE 3000

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["alphaclaw", "start"]
