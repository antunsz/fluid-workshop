# Use Python 3.14 base image
FROM python:3.14-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Install uv for faster package management
RUN pip install uv

# Copy requirements file
COPY requirements.txt .

# Install Python dependencies
RUN uv pip install -r requirements.txt --system

# Copy application code
COPY main.py .

# Create data directory for SQLite database
RUN mkdir -p /app/data

# Expose port
EXPOSE 8000

# Set environment variables
ENV PYTHONPATH=/app
ENV AGNO_TELEMETRY=false

# Run the application
CMD ["python", "main.py"]
