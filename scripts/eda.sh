#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
set -e
xhost +local:docker >/dev/null 2>&1 || true
exec docker run -it --rm \
  --name neelshin_eda \
  -e PDK=ihp-sg13g2 \
  -e DISPLAY="${DISPLAY:-:0}" \
  -e QT_X11_NO_MITSHM=1 \
  -v /tmp/.X11-unix:/tmp/.X11-unix:rw \
  -v "$HOME/Projects/neelshin-130:/foss/designs/neelshin-130" \
  --workdir /foss/designs/neelshin-130 \
  hpretl/iic-osic-tools:latest \
  --skip bash
