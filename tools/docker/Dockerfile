FROM crops/poky:ubuntu-22.04

USER root
RUN apt-get update && apt-get install -y --no-install-recommends repo \
    && rm -rf /var/lib/apt/lists/*
USER usersetup
