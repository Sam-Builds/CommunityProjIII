# Container 2 of 3: the Flutter web portal, served under /portal/.
FROM ubuntu:24.04 AS flutter
RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/*
RUN git clone -b stable --depth 1 https://github.com/flutter/flutter.git /flutter \
 && git config --global --add safe.directory /flutter
ENV PATH=/flutter/bin:$PATH
RUN flutter config --no-analytics && flutter precache --web

WORKDIR /src/frontend/web
COPY frontend/shared/pubspec.* /src/frontend/shared/
COPY frontend/web/pubspec.* ./
RUN flutter pub get

WORKDIR /src
COPY frontend/shared ./frontend/shared
COPY frontend/web ./frontend/web
WORKDIR /src/frontend/web
ARG API_BASE_URL
RUN flutter analyze --no-fatal-infos \
 && flutter test \
 && flutter build web --release --no-wasm-dry-run --base-href /portal/ --dart-define=API_BASE_URL=${API_BASE_URL}

FROM nginx:1.27-alpine
COPY deploy/docker/nginx/web.conf /etc/nginx/conf.d/default.conf
COPY --from=flutter /src/frontend/web/build/web /usr/share/nginx/html/portal
