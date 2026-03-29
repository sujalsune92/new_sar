# syntax=docker/dockerfile:1
# Frontend image: static HTML/CSS/JS served by Nginx.
FROM nginx:1.27-alpine

# Reverse proxy config routes /api to backend service in docker-compose/k8s.
COPY frontend/nginx/default.conf /etc/nginx/conf.d/default.conf

# Copy frontend assets.
COPY frontend /usr/share/nginx/html

# Keep image clean (the Dockerfile itself is not needed inside container).
RUN rm -f /usr/share/nginx/html/Dockerfile

EXPOSE 80
