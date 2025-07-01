# Utilise une image de base Ubuntu
FROM ubuntu:22.04

# Définir les variables d’environnement pour éviter les questions interactives
ENV DEBIAN_FRONTEND=noninteractive

# Mise à jour du système et installation des dépendances
RUN apt update && \
    apt install -y build-essential git curl sudo

# Création d’un utilisateur non-root
RUN useradd -m dockeruser && echo "dockeruser ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Passage à l'utilisateur non-root
USER dockeruser
WORKDIR /home/dockeruser

# Installation de Homebrew
RUN /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" && \
    echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> /home/dockeruser/.bashrc

ENV PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:$PATH"
RUN eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)" && \
    brew install cncf/landscape2/landscape2

# Création du projet landscape
RUN landscape2 new --output-dir my-landscape

# Copie des fichiers nécessaires dans l'image (à fournir dans le même dossier que le Dockerfile)
# Copie des fichiers personnalisés
COPY landscape/data.yml landscape/settings.yml landscape/guide.yml landscape/games.yml landscape/logos/ /home/dockeruser/my-landscape/

WORKDIR /home/dockeruser/my-landscape
RUN landscape2 build --data-file data.yml --settings-file settings.yml --guide-file guide.yml --games-file games.yml --logos-path logos --output-dir build

# Exposition du port 8000
EXPOSE 8000

# Commande de démarrage
CMD ["landscape2", "serve", "--landscape-dir", "build", "--addr", "0.0.0.0:8000"]



