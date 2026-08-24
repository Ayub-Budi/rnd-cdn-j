# Static host untuk bundle web component Jenjang.
# Isi repo ini sudah berupa hasil build (`bun run build:wc` di project recuitment),
# jadi image cukup menyalin file + menyiapkan versi .gz-nya.

FROM alpine:3.20 AS assets

WORKDIR /src

COPY . .

# File infra tidak ikut di-host
RUN rm -rf docker Dockerfile docker-compose.yml .dockerignore .git .gitignore

# Pre-compress sekali saat build; nginx tinggal menyajikannya lewat gzip_static.
# woff/woff2 sengaja dilewat: formatnya sudah ter-kompresi.
RUN find . -type f \
      \( -name '*.js' -o -name '*.css' -o -name '*.svg' -o -name '*.json' -o -name '*.map' \
         -o -name '*.ttf' -o -name '*.otf' -o -name '*.eot' \) \
      -exec sh -c 'gzip -9 -c "$1" > "$1.gz"' _ {} \;

FROM nginx:1.29.1-alpine

COPY --from=assets /src /usr/share/nginx/html

COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY docker/entrypoint.sh /entrypoint.sh

RUN chmod +x /entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
