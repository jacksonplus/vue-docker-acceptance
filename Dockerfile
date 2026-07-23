# 第一阶段：使用 Node.js 安装依赖并构建 Vue 项目
FROM node:lts-alpine AS builder
# 设置容器内工作目录
WORKDIR /app
# 启用 pnpm，Corepack 根据 package.json 中的配置使用指定 pnpm 版本：这样本地和 Docker 使用相同版本，减少锁文件版本差异。
RUN corepack enable
# 先复制依赖清单，源码修改时可以复用依赖安装缓存
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
# 严格按照 pnpm-lock.yaml 安装依赖(--frozen-lockfile 表示：锁文件不匹配就失败，而不是在镜像构建过程中偷偷修改依赖版本。)
RUN pnpm install --frozen-lockfile
# 复制其余项目文件
COPY . .
# 生成 /app/dist
RUN pnpm build

# 第二阶段：使用 Nginx 提供静态文件
FROM nginx:alpine
# 替换 Nginx 默认配置，处理 Vue Router history 模式
COPY nginx.conf /etc/nginx/conf.d/default.conf
# 只从 builder 阶段复制构建产物
COPY --from=builder /app/dist /usr/share/nginx/html
# 声明容器提供 80 端口
EXPOSE 80 