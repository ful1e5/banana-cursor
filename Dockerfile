# syntax=docker/dockerfile:1
# Reproducible build for Banana Cursor themes.
#
#   docker build --output type=local,dest=./bin .
#
# produces the same artifacts as `yarn generate` on a native host:
# bin/{Banana,Banana-Green,Banana-Blue,Banana-Red}.tar.xz,
# bin/banana-all.tar.xz, bin/*-Windows.zip and bin/bitmaps.zip.
#
# Without BuildKit artifact export (--target build selects the builder
# stage; a plain build would target the scratch export stage):
#
#   docker build --target build -t banana-cursor .
#   docker run --rm -v "$PWD/bin:/app/bin" banana-cursor

ARG CLICKGEN_VERSION=2.2.5
ARG NODE_VERSION=20

FROM node:${NODE_VERSION}-bookworm-slim AS build

ARG CLICKGEN_VERSION

ENV DEBIAN_FRONTEND=noninteractive \
    PATH="/opt/venv/bin:$PATH" \
    # cbmp renders with resvg-js by default; no Chromium download needed.
    PUPPETEER_SKIP_DOWNLOAD=1

# Python (for ctgen/clickgen), zip + xz (used by build.sh to pack artifacts).
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        python3 \
        python3-venv \
        zip \
        xz-utils \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir "clickgen==${CLICKGEN_VERSION}" \
    && ctgen --version

# Yarn classic, to honour the committed yarn.lock (v1) exactly as-is.
RUN corepack enable && corepack prepare yarn@1.22.22 --activate

WORKDIR /app

# Install Node dependencies first so this layer stays cached.
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

# Everything the build touches: SVG sources, ctgen configs, render/build scripts.
COPY render.json build.sh LICENSE ./
COPY svg ./svg
COPY configs ./configs

# `yarn generate` = `npx cbmp render.json && bash build.sh`
RUN yarn generate

CMD ["yarn", "generate"]

# Artifact-only stage for BuildKit export:
#   docker build --output type=local,dest=./bin .
FROM scratch AS export
COPY --from=build /app/bin/ /
