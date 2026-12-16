# 管理后台镜像：Vite 生产构建 + Nginx 静态托管
# 构建：docker compose build admin-web
FROM node:20-alpine AS build

WORKDIR /app

# 依赖层单独缓存（package-lock 变化时才重新安装）
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund

COPY . .
RUN npm run build

FROM nginx:1.27-alpine

ENV TZ=Asia/Shanghai
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
