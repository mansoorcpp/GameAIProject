FROM python:3.12-slim

ENV DEBIAN_FRONTEND=noninteractive

# -----------------------------
# System dependencies
# -----------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    python3-venv \
    python3-pip \
    swig \
    build-essential \
    xvfb \
    ffmpeg \
    libsm6 \
    libxext6 \
    libgl1 \
    && rm -rf /var/lib/apt/lists/*

# -----------------------------
# Create virtual environment
# -----------------------------
RUN python3 -m venv /opt/venvs/carl
ENV PATH="/opt/venvs/carl/bin:$PATH"

# Upgrade pip & basic tools
RUN pip install --upgrade pip setuptools wheel

# -----------------------------
# Clone CARL
# -----------------------------
WORKDIR /root
RUN git clone --recursive https://github.com/automl/CARL.git

# -----------------------------
# Clone TOAD-GAN
# -----------------------------
RUN git clone https://github.com/Mawiszus/TOAD-GAN.git

# -----------------------------
# Copy TOAD-GAN modules into CARL Mario PCG env
# -----------------------------
RUN mkdir -p /root/CARL/carl/envs/mario/pcg_smb_env/toadgan/generators/v2 && \
    cp -r /root/TOAD-GAN/models /root/CARL/carl/envs/mario/pcg_smb_env/toadgan/generators/v2/models && \
    cp -r /root/TOAD-GAN/mario /root/CARL/carl/envs/mario/pcg_smb_env/toadgan/generators/v2/mario && \
    cp /root/TOAD-GAN/utils.py /root/TOAD-GAN/config.py /root/CARL/carl/envs/mario/pcg_smb_env/toadgan/generators/v2/ && \
    cp /root/TOAD-GAN/train.py /root/TOAD-GAN/train_single_scale.py /root/CARL/carl/envs/mario/pcg_smb_env/toadgan/generators/v2/

# -----------------------------
# Copy your requirements (optional)
# -----------------------------
COPY requirements.txt /root/CARL/requirements.txt

# -----------------------------
# Install CARL + extras
# -----------------------------
WORKDIR /root/CARL
RUN pip install --no-cache-dir -r requirements.txt || true
RUN pip install -e ".[box2d,brax,dm_control,mario,rna]"
RUN pip install pyvirtualdisplay opencv-python

# -----------------------------
# Default working directory
# -----------------------------
WORKDIR /root/CARL/examples

# -----------------------------
# Default command (runs headless demo)
# -----------------------------
CMD ["python", "demo_carracing.py"]
