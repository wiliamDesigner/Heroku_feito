# Base image
FROM python:3.13.1-slim AS python-base

# Environment variables
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=off \
    PIP_DISABLE_PIP_VERSION_CHECK=on \
    PIP_DEFAULT_TIMEOUT=100 \
    POETRY_VERSION=2.1.4 \
    POETRY_HOME="/opt/poetry" \
    POETRY_VIRTUALENVS_IN_PROJECT=true \
    POETRY_NO_INTERACTION=1 \
    PYSETUP_PATH="/opt/pysetup" \
    VENV_PATH="/opt/pysetup/.venv"

ENV PATH="$POETRY_HOME/bin:$VENV_PATH/bin:$PATH"

# System dependencies
RUN apt-get update \
    && apt-get install --no-install-recommends -y \
        curl \
        build-essential \
        libpq-dev gcc \
    && rm -rf /var/lib/apt/lists/*

# Install Poetry
RUN curl -sSL https://install.python-poetry.org | python3 -

# Set workdir for dependencies
WORKDIR $PYSETUP_PATH

# Copy dependency files
COPY poetry.lock pyproject.toml ./

# Install dependencies
RUN poetry install --no-root

# Set app directory
WORKDIR /app

# Copy project
COPY . /app/

# Expose port
EXPOSE 8000

# 🚀 COMANDO CORRETO PARA HEROKU
CMD ["gunicorn", "book_store.wsgi:application", "--bind", "0.0.0.0:8000"]