# syntax=docker/dockerfile:1
# 为什么不用 Nixpacks: 它的 nixpkgs 太旧(Node 22.11、pnpm 9),且每次构建都要重新下载工具链。
# 这里 Node 来自基础镜像,pnpm 装在单独一层,两者只在版本变化时重做; 依赖层只在锁文件变化时重做。
FROM node:24-bookworm-slim AS build
ARG PNPM_VERSION=12.18.0
RUN npm install -g pnpm@${PNPM_VERSION}
WORKDIR /app

# 依赖层: 只复制清单文件,源码变化不会使它失效。包缓存放在 BuildKit 缓存卷里,跨构建保留。
COPY package.json pnpm-lock.yaml ./
RUN --mount=type=cache,id=pnpm-store,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile

COPY . .
# 构建脚本名。本项目的 build:nd 把 SITE_BASE 设为 /(站点在域名根路径提供),默认就用它。
ARG BUILD_SCRIPT=build:nd
RUN pnpm run ${BUILD_SCRIPT}

FROM nginx:alpine
# 输出目录默认 dist。
ARG DIST_DIR=dist
COPY --from=build /app/${DIST_DIR} /usr/share/nginx/html
EXPOSE 80
