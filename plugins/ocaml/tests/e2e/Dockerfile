FROM rust:1.94-bookworm

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/root/.proto/bin:/usr/local/cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

SHELL ["/bin/bash", "-lc"]

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    bubblewrap \
    build-essential \
    ca-certificates \
    curl \
    git \
    m4 \
    patch \
    pkg-config \
    unzip \
    xz-utils \
 && rm -rf /var/lib/apt/lists/*

RUN /usr/local/cargo/bin/rustup target add wasm32-wasip1
RUN --mount=type=bind,source=.prototools,target=/tmp/.prototools \
    PROTO_VERSION="$(sed -n 's/^proto[[:space:]]*=[[:space:]]*"\([^"]*\)".*/\1/p' /tmp/.prototools)" \
    && test -n "${PROTO_VERSION}" \
    && set -o pipefail \
    && curl -fsSL https://raw.githubusercontent.com/titon/website/refs/heads/master/web/public/install/proto.sh | bash -s -- "${PROTO_VERSION}" --yes

WORKDIR /workspace
COPY . .
