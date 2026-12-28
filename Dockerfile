FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    bash git curl wget ca-certificates \
    build-essential python3 python3-pip \
    nodejs npm nano vim \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash cloud \
    && mkdir -p /workspace \
    && chown -R cloud:cloud /workspace

WORKDIR /workspace

# Install the browser-based terminal
RUN ARCH="$(dpkg --print-architecture)" && \
    case "$ARCH" in \
      amd64) TTYD_ARCH="x86_64" ;; \
      arm64) TTYD_ARCH="aarch64" ;; \
      *) exit 1 ;; \
    esac && \
    curl -L "https://github.com/tsl0922/ttyd/releases/latest/download/ttyd.${TTYD_ARCH}" \
      -o /usr/local/bin/ttyd && chmod +x /usr/local/bin/ttyd

EXPOSE 8080

CMD ["sh", "-c", "ttyd -W -p 8080 -c cloud:${TERMINAL_PASSWORD:?Set TERMINAL_PASSWORD in Railway} bash"]
