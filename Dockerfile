# Rust + vanity (CUDA build), ready to grind on Vast.ai.
# CUDA 12.8 is the minimum toolkit that can emit sm_120 (RTX 5090).
#
# Targets:
#   dev     full CUDA toolkit + Rust (~5 GB), for rebuilding/tweaking vanity on the box
#   (final) just the vanity binary on the CUDA base image (~100 MB)

FROM nvidia/cuda:12.8.1-devel-ubuntu22.04 AS dev

ARG VANITY_VERSION=0.10.1
# Native SASS for Turing, Ampere, Ada, Hopper, Blackwell. Trim to one arch for a faster build.
ARG VANITY_CUDA_ARCH=75,80,86,89,90,120

ENV DEBIAN_FRONTEND=noninteractive \
    RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH \
    CUDA_HOME=/usr/local/cuda

RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential pkg-config libssl-dev curl ca-certificates tmux \
 && rm -rf /var/lib/apt/lists/*

RUN curl -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable \
 && chmod -R a+w $RUSTUP_HOME $CARGO_HOME

RUN VANITY_CUDA_ARCH=$VANITY_CUDA_ARCH cargo install vanity --version $VANITY_VERSION --features=gpu --locked \
 && rm -rf $CARGO_HOME/registry $CARGO_HOME/git

WORKDIR /root

FROM nvidia/cuda:12.8.1-base-ubuntu22.04

LABEL org.opencontainers.image.source=https://github.com/blueshift-gg/vanity-vast \
      org.opencontainers.image.description="cavemanloverboy/vanity (CUDA) for Vast.ai"

RUN apt-get update \
 && apt-get install -y --no-install-recommends tmux \
 && rm -rf /var/lib/apt/lists/*

COPY --from=dev /usr/local/cargo/bin/vanity /usr/local/bin/vanity

# Fail the build if anything other than the driver-provided libcuda is missing.
RUN ! ldd /usr/local/bin/vanity | grep 'not found' | grep -v 'libcuda\.so'

WORKDIR /root
