FROM python:3.12-slim-bookworm
RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client \
    && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir psycopg2-binary
WORKDIR /app
COPY import.sh import_local.py ./
# Normalize Windows CRLF before executing the Linux shell script.
RUN sed -i 's/\r$//' /app/import.sh
CMD ["bash", "/app/import.sh"]
