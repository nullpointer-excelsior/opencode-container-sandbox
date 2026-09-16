# syntax=docker/dockerfile:1

# ============================================================================
# Stage 1: Builder - Installation of runtimes and tools
# ============================================================================
FROM ubuntu:24.04 AS builder

# Avoid interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Configure working directory
WORKDIR /app

# Update system and install base dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    build-essential \
    ca-certificates \
    gnupg \
    unzip \
    zip \
    && rm -rf /var/lib/apt/lists/*

# ============================================================================
# PYTHON 3.14 + uv + pip
# ============================================================================
RUN apt-get update && apt-get install -y software-properties-common \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && apt-get update && apt-get install -y \
    python3.14 \
    python3.14-venv \
    python3-pip \
    libpython3.14 \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/bin/python3.14 /usr/bin/python \
    && ln -sf /usr/bin/python3.14 /usr/bin/python3

# Install uv (Python package installer)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

# ============================================================================
# NODE.JS (latest) + nvm + npm + nest-cli + angular-cli
# ============================================================================
ENV NVM_DIR=/root/.nvm
ENV NODE_VERSION=23.0.0

RUN curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.0/install.sh | bash \
    && . "$NVM_DIR/nvm.sh" \
    && nvm install ${NODE_VERSION} \
    && nvm alias default ${NODE_VERSION} \
    && nvm use default \
    && npm install -g @nestjs/cli @angular/cli

# Add Node.js to the PATH
ENV NODE_PATH=$NVM_DIR/versions/node/v$NODE_VERSION/lib/node_modules
ENV PATH=$NVM_DIR/versions/node/v$NODE_VERSION/bin:$PATH

# ============================================================================
# GOLANG (latest)
# ============================================================================
ENV GO_VERSION=1.23.4
ENV GOPATH=/go
ENV PATH=$PATH:/usr/local/go/bin:$GOPATH/bin

RUN ARCH=$(dpkg --print-architecture) \
    && wget https://go.dev/dl/go${GO_VERSION}.linux-${ARCH}.tar.gz \
    && tar -C /usr/local -xzf go${GO_VERSION}.linux-${ARCH}.tar.gz \
    && rm go${GO_VERSION}.linux-${ARCH}.tar.gz

# ============================================================================
# JAVA (11, 17, 21, 25) via SDKMAN + Maven + Gradle
# ============================================================================
ENV SDKMAN_DIR=/root/.sdkman

RUN curl -s "https://get.sdkman.io" | bash \
    && bash -c "source $SDKMAN_DIR/bin/sdkman-init.sh \
    && echo 'sdkman_auto_answer=true' > $SDKMAN_DIR/etc/config \
    && sdk install java 11.0.26-tem \
    && sdk install java 17.0.14-tem \
    && sdk install java 21.0.6-tem \
    && sdk install java 25.0.2-tem \
    && sdk default java 21.0.6-tem \
    && sdk install maven \
    && sdk install gradle"

# Set Java 21 as default in the PATH
ENV JAVA_HOME=$SDKMAN_DIR/candidates/java/current
ENV PATH=$JAVA_HOME/bin:$PATH

# ============================================================================
# Stage 2: Runtime - Clean final image
# ============================================================================
FROM ubuntu:24.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Metadata
LABEL maintainer="devops@example.com"
LABEL description="Multi-runtime development environment: Python 3.14, Node.js, Go, Java (11,17,21,25)"
LABEL version="1.0"

# Install minimal runtime dependencies + Python (arch-independent)
RUN apt-get update && apt-get install -y software-properties-common \
    && add-apt-repository -y ppa:deadsnakes/ppa \
    && apt-get update && apt-get install -y \
    curl \
    git \
    ca-certificates \
    bat \
    fontconfig \
    ffmpeg \
    python3.14 \
    python3.14-venv \
    python3-pip \
    unzip \
    wget \
    htop \
    jq \
    lsd \
    libpython3.14 \
    ripgrep \
    yq \
    zsh \
    && rm -rf /var/lib/apt/lists/* \
    && ln -sf /usr/bin/python3.14 /usr/bin/python \
    && ln -sf /usr/bin/python3.14 /usr/bin/python3

# Copy uv
ENV UV_LINK_MODE=copy
COPY --from=builder /usr/local/bin/uv /usr/local/bin/uv
COPY --from=builder /usr/local/bin/uvx /usr/local/bin/uvx

# Copy NVM and Node.js
ENV NVM_DIR=/root/.nvm
ENV NODE_VERSION=23.0.0
COPY --from=builder $NVM_DIR $NVM_DIR
ENV NODE_PATH=$NVM_DIR/versions/node/v$NODE_VERSION/lib/node_modules
ENV PATH=$NVM_DIR/versions/node/v$NODE_VERSION/bin:$PATH

# Copy Go
ENV GO_VERSION=1.23.4
ENV GOPATH=/go
COPY --from=builder /usr/local/go /usr/local/go
ENV PATH=$PATH:/usr/local/go/bin:$GOPATH/bin

# Copy SDKMAN and Java
ENV SDKMAN_DIR=/root/.sdkman
COPY --from=builder $SDKMAN_DIR $SDKMAN_DIR
ENV JAVA_HOME=$SDKMAN_DIR/candidates/java/current
ENV PATH=$JAVA_HOME/bin:$SDKMAN_DIR/candidates/maven/current/bin:$SDKMAN_DIR/candidates/gradle/current/bin:$PATH

# Configure Zsh with Oh My Zsh and plugins
RUN RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
    && git clone https://github.com/zsh-users/zsh-autosuggestions.git /root/.oh-my-zsh/custom/plugins/zsh-autosuggestions \
    && git clone https://github.com/zsh-users/zsh-syntax-highlighting.git /root/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting \
    && sed -i 's/^plugins=(git)$/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' /root/.zshrc

# Install JetBrainsMono Nerd Font
RUN mkdir -p /root/.local/share/fonts \
    && cd /root/.local/share/fonts \
    && curl -fLo JetBrainsMono.zip https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip \
    && unzip JetBrainsMono.zip -d JetBrainsMono \
    && rm JetBrainsMono.zip \
    && fc-cache -fv

# Opencode
ENV SHELL=/bin/zsh
RUN curl -fsSL https://opencode.ai/install | bash
ENV PATH=/root/.opencode/bin:$PATH

# Configure working directory
WORKDIR /workspace

# Example port for web applications
EXPOSE 3000 8080

# Volume for code persistence
VOLUME ["/workspace"]

# Default command
CMD ["/bin/zsh"]
