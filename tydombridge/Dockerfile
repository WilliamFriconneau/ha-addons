ARG BUILD_FROM
FROM ${BUILD_FROM}
ARG BUILD_ARCH
# Set in build.yaml, and kept equal to `version` in config.yaml.
ARG TYDOMBRIDGE_VERSION
# The static (musl) program of the release of this version, checked against the SHA256SUMS published with it.
RUN apk add --no-cache curl jq \
 && case "${BUILD_ARCH}" in \
      amd64) SHORT=linux-x64 ;; \
      aarch64) SHORT=linux-arm64 ;; \
      *) echo "unsupported architecture ${BUILD_ARCH}" >&2; exit 1 ;; \
    esac \
 && base="https://github.com/WilliamFriconneau/tydom-mqtt-bridge/releases/download/v${TYDOMBRIDGE_VERSION}" \
 && cd /tmp && curl -fsSLO "${base}/SHA256SUMS" && curl -fsSLO "${base}/tydombridge-${SHORT}" \
 && grep " tydombridge-${SHORT}\$" SHA256SUMS | sha256sum -c - \
 && install -m 0755 "tydombridge-${SHORT}" /usr/bin/tydombridge \
 && rm -f /tmp/*
COPY run.sh /run.sh
RUN chmod a+x /run.sh
CMD [ "/run.sh" ]
