# Container 3 of 3: the showcase site. Plain files served by nginx.
FROM nginx:1.27-alpine
COPY deploy/docker/nginx/site.conf /etc/nginx/conf.d/default.conf
COPY site /usr/share/nginx/html
