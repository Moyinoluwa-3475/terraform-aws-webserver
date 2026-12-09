# Minimal web image serving index.html (used for the ECR / Docker Hub workflow).
# Build from the repository root:  docker build -t startup-web:1.0 .
FROM nginx:1.27-alpine
COPY index.html /usr/share/nginx/html/index.html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://localhost/ >/dev/null || exit 1
