docker run -d --name nginx-tls \
  -v /etc/letsencrypt/live/your.domain.com/fullchain.pem:/etc/nginx/cert.pem:ro \
  -v /etc/letsencrypt/live/your.domain.com/privkey.pem:/etc/nginx/key.pem:ro \
  -v $(pwd)/default.conf:/etc/nginx/conf.d/default.conf:ro \
  -p 443:443 \
  nginx:alpine@sha256:7fc0fb4af7bf006aeb31aea88069976060f8f0a0a86b667126742cc17f4e31ae
