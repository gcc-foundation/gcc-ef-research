FROM nginxinc/nginx-unprivileged:alpine@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e
ARG RELEASE_TAG=unknown
ARG RELEASE_COMMIT=unknown
USER root
COPY config/nginx/default.conf /etc/nginx/conf.d/default.conf
RUN rm -rf /usr/share/nginx/html/*
COPY dist/ /usr/share/nginx/html/
RUN mkdir -p /etc/eirp \
 && cd /usr/share/nginx/html \
 && find . -type f -print0 | sort -z | xargs -0 sha256sum > /etc/eirp/SHA256SUMS \
 && chown -R 101:101 /usr/share/nginx/html /etc/eirp
USER 101
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=10s --retries=5 \
  CMD wget -qO- http://127.0.0.1:8080/healthz | grep '"status":"ok"' || exit 1
LABEL org.opencontainers.image.title="gcc-ef-research" \
      org.opencontainers.image.version="${RELEASE_TAG}" \
      org.opencontainers.image.revision="${RELEASE_COMMIT}" \
      org.opencontainers.image.source="https://github.com/gcc-foundation/gcc-ef-research"
