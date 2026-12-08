# ---------- Étape 1 : build ----------
FROM python:3.12-slim-bookworm AS builder

WORKDIR /build

# Outils de compilation uniquement dans cette étape (jetée ensuite)
RUN apt-get update \
 && apt-get install -y --no-install-recommends gcc libpq-dev \
 && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

# ---------- Étape 2 : runtime ----------
FROM python:3.12-slim-bookworm

# Mise à jour des paquets + seule la lib runtime (pas de gcc)
RUN apt-get update \
 && apt-get upgrade -y \
 && apt-get install -y --no-install-recommends libpq5 \
 && rm -rf /var/lib/apt/lists/*

# Utilisateur non-root
RUN groupadd --system app && useradd --system --gid app --no-create-home app

WORKDIR /app
COPY --from=builder /install /usr/local
COPY --chown=app:app . /app

USER app
EXPOSE 4000
CMD ["python", "main.py"]
