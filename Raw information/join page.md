compose.yml
```yaml
services:
  frontend:
    build: .
    ports:
      - "8000:80"
    restart: unless-stopped
```

Dockerfile
```
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY dist/ /usr/share/nginx/html/
Expose 80
```

nginx.conf
```config
server {
    listen 80;
    server_name _;
    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```
