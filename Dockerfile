FROM node:22-alpine

WORKDIR /app

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 6006

# Give first-run scaffolding + npm install plenty of time before the
# healthcheck starts counting failures against the container.
HEALTHCHECK --interval=30s --timeout=5s --start-period=180s --retries=5 \
  CMD wget -q --spider http://localhost:6006 || exit 1

ENTRYPOINT ["entrypoint.sh"]
