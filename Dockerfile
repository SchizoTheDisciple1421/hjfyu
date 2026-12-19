FROM node:22-bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY ["dreammakers-super-api(6).zip","/tmp/source.zip"]
RUN unzip -q /tmp/source.zip -x '.env.local' '.gitignore' && rm /tmp/source.zip
ENV NEXT_TELEMETRY_DISABLED=1
RUN npm pkg set 'dependencies.@google/genai=1.38.0'
RUN npm install --no-audit --no-fund && npm run build && npm prune --omit=dev --no-audit --no-fund
FROM node:22-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1
COPY --from=build --chown=node:node /app /app
USER node
CMD ["npm","start","--","-H","0.0.0.0"]
