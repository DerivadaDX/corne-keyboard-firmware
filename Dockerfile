FROM ghcr.io/qmk/qmk_cli@sha256:b7d7fa8fb4432b569931de5ad59098cb788f440ed61a62c5126746b71aee0f4a

ARG VIAL_QMK_REF
RUN test -n "$VIAL_QMK_REF"

WORKDIR /vial-qmk
RUN git init --quiet . \
  && git remote add origin https://github.com/vial-kb/vial-qmk.git \
  && git fetch --quiet --depth 1 origin "$VIAL_QMK_REF" \
  && git checkout --quiet FETCH_HEAD \
  && make git-submodules

# Sin userspace: evita que QMK intente copiar el firmware a /qmk_userspace.
ENV QMK_USERSPACE=
