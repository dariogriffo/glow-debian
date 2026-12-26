FROM debian:bookworm

ARG glow_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG GLOW_RELEASE

RUN mkdir -p /output/usr/bin \
    /output/usr/share/doc/glow \
    /output/usr/share/man/man1 \
    /output/usr/share/bash-completion/completions \
    /output/usr/share/fish/vendor_completions.d \
    /output/usr/share/zsh/vendor-completions \
    /output/DEBIAN

COPY ${GLOW_RELEASE}/glow /output/usr/bin/
COPY ${GLOW_RELEASE}/manpages/glow.1.gz /output/usr/share/man/man1/
COPY ${GLOW_RELEASE}/completions/glow.bash /output/usr/share/bash-completion/completions/glow
COPY ${GLOW_RELEASE}/completions/glow.fish /output/usr/share/fish/vendor_completions.d/glow.fish
COPY ${GLOW_RELEASE}/completions/glow.zsh /output/usr/share/zsh/vendor-completions/_glow
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/glow/
COPY output/changelog.Debian /output/usr/share/doc/glow/
COPY output/README.md /output/usr/share/doc/glow/

RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/glow/changelog.Debian \
 && gzip -9n /output/usr/share/doc/glow/changelog.Debian
RUN sed -i "s/glow_VERSION/$glow_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/bin/glow /output/DEBIAN/postinst \
 && find /output/usr/share -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /glow_${FULL_VERSION}.deb
