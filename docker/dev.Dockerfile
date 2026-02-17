# Dev container for working with the repo while talking to the Ollama service
FROM ubuntu:22.04

ARG USER=dev
ARG UID=1000
ARG GID=1000
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       ca-certificates \
       curl \
       git \
       build-essential \
       python3 \
       python3-venv \
       python3-pip \
       pkg-config \
       libssl-dev \
       sudo \
       wget \
    && rm -rf /var/lib/apt/lists/*

# Install just (lightweight task runner)
RUN curl -fsSL https://just.systems/install.sh | bash -s -- --to /usr/local/bin

RUN groupadd -g ${GID} ${USER} \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash ${USER} \
    && usermod -aG sudo ${USER} \
    && echo "%${USER} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USER}

USER ${USER}
WORKDIR /workspace
ENV PATH=/home/${USER}/.local/bin:${PATH}

CMD ["sleep", "infinity"]
