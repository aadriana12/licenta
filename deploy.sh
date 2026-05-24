#!/bin/bash
# ─────────────────────────────────────────────────────────────
# AgriConnect — Platformă B2B Agricolă — Script de Deploy
# ─────────────────────────────────────────────────────────────
# Utilizare: chmod +x deploy.sh && ./deploy.sh
# Cerințe: Docker și Docker Compose instalate pe server
# ─────────────────────────────────────────────────────────────

set -e

echo "══════════════════════════════════════════════════════════"
echo "  AgriConnect — Script de Deploy pentru Server Linux"
echo "══════════════════════════════════════════════════════════"

# ─── Pasul 1: Verificare cerințe ───
echo ""
echo "🔍 Verificare cerințe..."

if ! command -v docker &> /dev/null; then
    echo "Docker nu a fost găsit. Se instalează..."
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/$(. /etc/os-release && echo "$ID")/gpg | sudo gpg --yes --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$(. /etc/os-release && echo "$ID") $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker $USER
    echo "✅ Docker instalat cu succes."
fi

if ! command -v docker compose &> /dev/null; then
    echo "Docker Compose nu a fost găsit. Se instalează..."
    sudo apt-get install -y docker-compose-plugin
fi

echo "✅ Docker: $(docker --version)"
echo "✅ Compose: $(docker compose version)"

# ─── Pasul 2: Creare fișier .env ───
if [ ! -f .env ]; then
    echo ""
    echo "📝 Se creează fișierul .env din șablon..."
    cp .env.example .env
    # Generare cheie JWT aleatoare
    JWT_SECRET=$(openssl rand -hex 32)
    sed -i "s/schimba-acest-string-cu-o-cheie-sigura-in-productie/$JWT_SECRET/" .env
    echo "✅ Fișierul .env a fost creat cu o cheie JWT securizată."
    echo "⚠️  Verifică .env și actualizează credențialele bazei de date dacă este necesar."
fi

# ─── Pasul 3: Construire și pornire containere ───
echo ""
echo "🏗️  Se construiesc imaginile Docker..."
docker compose build --no-cache

echo ""
echo "🚀 Se pornesc serviciile..."
docker compose up -d

# ─── Pasul 4: Așteptare verificări de sănătate ───
echo ""
echo "⏳ Se așteaptă pornirea bazei de date..."
sleep 5

# Verificare stare servicii
echo ""
echo "📊 Starea serviciilor:"
docker compose ps

echo ""
echo "══════════════════════════════════════════════════════════"
echo "  ✅ Deploy-ul a fost finalizat cu succes!"
echo "══════════════════════════════════════════════════════════"
echo ""
echo "  🌐 Frontend:  http://$(hostname -I | awk '{print $1}'):8080"
echo "  🔧 Backend:   http://$(hostname -I | awk '{print $1}'):3000/api/v1"
echo "  🗄️  Baza de date: PostgreSQL pe portul 5432"
echo ""
echo "  Comenzi utile:"
echo "    docker compose logs -f          # Vizualizare loguri"
echo "    docker compose down             # Oprire servicii"
echo "    docker compose up -d --build    # Reconstruire și repornire"
echo ""
