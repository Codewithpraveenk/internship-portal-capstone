FROM node:24-bookworm-slim

ENV NODE_ENV=production HOST=0.0.0.0 PORT=3000 DB_PATH=/data/internships.sqlite
WORKDIR /app
COPY package.json package-lock.json ./
RUN apt-get update && apt-get install --no-install-recommends -y util-linux \
    && rm -rf /var/lib/apt/lists/* && npm ci --omit=dev && npm cache clean --force \
    && mkdir /data && chown node:node /data
COPY server.js internships.json index.html app.js styles.css ./
USER node
EXPOSE 3000
VOLUME ["/data"]
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD ["node","-e","fetch('http://127.0.0.1:'+process.env.PORT+'/readyz').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"]
ENTRYPOINT ["/bin/sh","-c","if [ \"$(id -u)\" = 0 ]; then chown node:node /data && exec setpriv --reuid=node --regid=node --init-groups \"$@\"; exit 1; fi; exec \"$@\"","entrypoint"]
CMD ["node","--no-warnings=ExperimentalWarning","server.js"]
