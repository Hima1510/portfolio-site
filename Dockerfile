# Personal portfolio site for testing the Predictive Auto Deployment Platform.
# Build:  docker build -t portfolio-site .
# Run:    docker run --rm -p 8080:8080 portfolio-site     (then open http://localhost:8080)

# --- Build stage: test the site and stamp its release metadata. ---
FROM python:3.12-alpine AS build
WORKDIR /src
COPY site ./site
COPY tests ./tests
ARG APP_VERSION=1.0.0
ARG GIT_SHA=unknown
ARG BUILD_TIME=unknown
RUN python -m unittest discover -s tests -v \
 && printf '{"version":"%s","git_sha":"%s","built_at":"%s"}\n' \
      "$APP_VERSION" "$GIT_SHA" "$BUILD_TIME" > site/version.json

# --- Runtime image: only nginx and the static site. ---
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/site /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
