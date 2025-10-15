FROM python:3.13.8-slim

# Create virtual environment
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Upgrade pip
RUN pip install --upgrade pip

# Set python environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Install OS dependencies
RUN apt-get update && apt-get install -y \
    libpq-dev \
    libjpeg-dev \
    libcairo2 \
    gcc \
    && rm -rf /var/lib/apt/lists/*

# Create vm code directory
RUN mkdir -p /code

# Set working directory
WORKDIR /code

# Copy requirements file and install dependencies
COPY requirements.txt /tmp/requirements.txt

# Copy project files
COPY ./src /code

# Install python project requirements
RUN pip install -r /tmp/requirements.txt

# make bash script executable
COPY ./boot/docker-run.sh /opt/run.sh
RUN chmod +x /opt/run.sh

# Clean up apt cache
RUN apt-get remove --purge -y \
    && apt-get autoremove -y \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

CMD [ "/opt/run.sh" ]