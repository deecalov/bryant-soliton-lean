FROM debian:trixie-slim@sha256:3a39a0592364683e6bab97937b72cad5a8fa6dcbbee90edb3bb48c7f8e94f258

RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      g++=4:14.2.0-1 \
      gzip=1.13-1 \
      libgmp-dev=2:6.3.0+dfsg-3 \
      libmpfi-dev=1.5.4+ds-4 \
      libmpfr-dev=4.2.2-1 \
      python3=3.13.5-1 \
      python3-numpy=1:2.2.4+ds-1 \
      python3-pandas=2.2.3+dfsg-9 \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /work
