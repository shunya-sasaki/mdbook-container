FROM rust:1.94.1-slim-trixie AS builder

RUN cargo install mdbook mdbook-mermaid

FROM node:25.8.2-slim AS node_builder

RUN npm install -g pnpm && npm cache clean --force

FROM debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends libatomic1 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/local/cargo/bin/mdbook /usr/local/bin/mdbook
COPY --from=builder /usr/local/cargo/bin/mdbook-mermaid /usr/local/bin/mdbook-mermaid
COPY --from=node_builder /usr/local/bin/node /usr/local/bin/node
COPY --from=node_builder /usr/local/include/ /usr/local/include/
COPY --from=node_builder /usr/local/lib/node_modules/ /usr/local/lib/node_modules/
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx \
    && ln -s ../lib/node_modules/pnpm/bin/pnpm.cjs /usr/local/bin/pnpm \
    && ln -s ../lib/node_modules/pnpm/bin/pnpx.cjs /usr/local/bin/pnpx \
    && ln -s ../lib/node_modules/yarn/bin/yarn.js /usr/local/bin/yarn

CMD ["tail", "-f", "/dev/null"]
