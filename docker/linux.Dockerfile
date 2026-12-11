FROM crystallang/crystal:1.21.0-alpine AS build
WORKDIR /marble
COPY shard.yml .
RUN shards install --without-development
COPY configs/config.example.yaml configs/
COPY src src
COPY VERSION .
RUN crystal build src/apps/server/main.cr --release --no-debug --static -o /server

FROM scratch
COPY --from=build /server /
