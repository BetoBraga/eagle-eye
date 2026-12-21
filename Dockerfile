FROM python:3.11-slim-bookworm

# Build Detectron2 against the installed CPU PyTorch instead of archived wheels.
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential git libglib2.0-0 \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install --no-cache-dir \
    "setuptools<81" wheel ninja numpy==1.26.4
RUN python -m pip install --no-cache-dir \
    torch==2.7.1 torchvision==0.22.1 \
    --index-url https://download.pytorch.org/whl/cpu

RUN python -m pip install --no-cache-dir \
    streamlit==1.51.0 opencv-python-headless==4.11.0.86 Pillow==11.3.0

# Pin upstream source for reproducibility; limit parallel native compilation.
RUN MAX_JOBS=2 FORCE_CUDA=0 python -m pip install --no-cache-dir --no-build-isolation \
    "detectron2 @ git+https://github.com/facebookresearch/detectron2.git@8b61e102e7708427e039ecd9691bf159f4d34e5d"

WORKDIR /app
COPY . /app
CMD ["streamlit", "run", "app.py"]
