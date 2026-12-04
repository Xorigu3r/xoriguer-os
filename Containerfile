# Xoriguer OS — imatge de sistema basada en Bazzite (Fedora Atomic, pensada per jugar)
#
# Es construeix a GitHub Actions (.github/workflows/construeix.yml) en tres variants,
# segons la targeta gràfica, i es publiquen a ghcr.io/xorigu3r/<variant>:
#   xoriguer-os                → AMD i Intel                       (base: bazzite)
#   xoriguer-os-nvidia         → NVIDIA GTX 16xx, RTX i posteriors (base: bazzite-nvidia-open)
#   xoriguer-os-nvidia-antiga  → NVIDIA GTX 900 i GTX 10xx         (base: bazzite-nvidia)
# Els ordinadors s'hi passen amb:  sudo bootc switch ghcr.io/xorigu3r/<variant>:latest

# Han d'anar abans del primer FROM perquè es puguin fer servir al FROM
ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite-nvidia:stable
ARG IMATGE=xoriguer-os-nvidia-antiga

# Context de construcció: només hi entren els fitxers de build_files/
FROM scratch AS ctx
COPY build_files /

FROM ${BASE_IMAGE}
ARG IMATGE

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    IMATGE="${IMATGE}" bash /ctx/build.sh

# Comprova que la imatge és un sistema bootc vàlid
RUN bootc container lint
