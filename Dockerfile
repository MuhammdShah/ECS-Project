FROM oven/bun:1.4.5-debian@sha256:3dddea58e1f8f2240eca906b023fedb944f9a8352515a35309fd0c879fe00aaa AS builder
WORKDIR /app
COPY app/package.json app/bun.lock ./
RUN --mount=type=cache,target=/root/.bun/install/cache bun install --frozen-lockfile
COPY app/ ./
RUN bun run build

FROM oven/bun:1.4.5-debian@sha256:3dddea58e1f8f2240eca906b023fedb944f9a8352515a35309fd0c879fe00aaa AS production-dependencies
WORKDIR /app
COPY app/package.json app/bun.lock ./
RUN --mount=type=cache,target=/root/.bun/install/cache bun install --frozen-lockfile --production 

FROM dhi.io/node:22.24.0-debian13@sha256:79529c90a85be4f1804a6d80e5d5651410c0c1f834d3b2899e4deb57975690d3 AS runtime
WORKDIR /app
ARG VERSION
ARG REVISION
LABEL org.opencontainers.image.title="AirTrail" \
    org.opencontainers.image.description="Flight tracking application" \
    org.opencontainers.image.source="https://github.com/MuhammdShah/ECS-Project" \
    org.opencontainers.image.version="${VERSION}" \
    org.opencontainers.image.revision="${REVISION}"
COPY --from=builder /app/build ./build
COPY --from=builder /app/package.json ./
COPY --from=production-dependencies /app/node_modules ./node_modules
HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 CMD ["node", "-e", "fetch('http://127.0.0.1:3000/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]
CMD ["node","build"]
