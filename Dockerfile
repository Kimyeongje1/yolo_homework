FROM ubuntu:latest
ㅓㅏㅓ

ENV DEBIAN_FRONTEND=noninteractive

# 필수 패키지 설치
RUN apt-get update && apt-get install -y \
    build-essential \
    git \
    wget \
    pkg-config \
    libopencv-dev \
    ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# 다크넷  소스 다운로드
WORKDIR /opt
RUN git clone https://github.com/pjreddie/darknet.git

# Darknet 컴파일
WORKDIR /opt/darknet
RUN make

# YOLOv3 weights 다운로드(인증서 문제 있어서 노체크 옵션 사용)
RUN wget --no-check-certificate https://data.pjreddie.com/files/yolov3.weights

# entrypoint 스크립트 생성
RUN printf '%s\n' '#!/bin/bash' \
 'set -e' \
 'cd /opt/darknet' \
 'if [ -z "$1" ]; then' \
 '  echo "Usage: docker run <image_name> <image_url>"' \
 '  exit 1' \
 'fi' \
 'IMG_URL="$1"' \
 'IMG_PATH="input.jpg"' \
 'echo "Downloading image from: $IMG_URL"' \
 'wget --no-check-certificate  -O "$IMG_PATH" "$IMG_URL"' \
 'echo "Running YOLOv3 detection..."' \
 './darknet detector test cfg/coco.data cfg/yolov3.cfg yolov3.weights "$IMG_PATH" -dont_show' \
 > /entrypoint.sh \
 && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
