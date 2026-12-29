# Builds the web app and serves it with nginx, which also forwards API calls.
# The build context is the code repo. "images" is this repo. See build.sh.
FROM node:26-alpine AS build
WORKDIR /web
COPY src/powerops-web/package.json src/powerops-web/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY src/powerops-web/ ./
RUN npm run build

FROM nginxinc/nginx-unprivileged:stable-alpine
COPY --from=images nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /web/dist /usr/share/nginx/html
HEALTHCHECK --interval=5s --timeout=3s --retries=6 CMD ["wget", "-q", "-O", "/dev/null", "http://127.0.0.1:8080/healthz"]
