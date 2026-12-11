FROM crystallang/crystal:1.21.0 AS build
WORKDIR /marble
RUN apt-get update && apt-get install -y --no-install-recommends curl xz-utils zstd perl
COPY scripts/mingw.sh scripts/
RUN bash scripts/mingw.sh
COPY shard.yml .
RUN shards install --without-development
COPY configs/config.example.yaml configs/
COPY src src
COPY VERSION .
COPY scripts/windows* scripts/
ARG ARCH
RUN mkdir /out && bash scripts/windows.sh "$ARCH" /out/server.exe

FROM scratch
COPY --from=build /out/ /
