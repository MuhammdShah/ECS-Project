FROM oven/bun:1.4.5-debian@sha256:3dddea58e1f8f2240eca906b023fedb944f9a8352515a35309fd0c879fe00aaa AS builder
WORKDIR /app
COPY app/package.json app/bun.lock ./
RUN bun install --frozen-lockfile
COPY app/ ./
RUN bun run build

FROM oven/bun:1.4.5-debian@sha256:3dddea58e1f8f2240eca906b023fedb944f9a8352515a35309fd0c879fe00aaa AS production-dependencies
WORKDIR /app
COPY app/package.json app/bun.lock ./
RUN bun install --frozen-lockfile --production 

FROM dhi.io/node:22.24.0-debian13@sha256:f7e9f7a71867ae07d40249ac303aa6950945ba61efb4d8a89c4c99d047dfb440 AS runtime
WORKDIR /app
COPY --from=builder /app/build ./build
COPY --from=builder /app/package.json ./
COPY --from=production-dependencies /app/node_modules ./node_modules
CMD ["node","build"]
