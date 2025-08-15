FROM debian:bullseye

# Installer les dépendances nécessaires + certificats SSL
RUN apt-get update && apt-get install -y \
    build-essential \
    libreadline-dev \
    curl \
    git \
    ca-certificates \
    cmake \
    g++ \
    libjson-c-dev \
    libwebsockets-dev \
    --no-install-recommends && \
    update-ca-certificates && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Créer un utilisateur non privilégié
RUN useradd -m -s /bin/bash minishelluser

# Copier le minishell
COPY minishell /home/minishelluser/minishell
RUN chown minishelluser:minishelluser /home/minishelluser/minishell && \
    chmod +x /home/minishelluser/minishell

# Cloner ttyd depuis GitHub et le compiler
RUN git clone https://github.com/tsl0922/ttyd.git && \
    cd ttyd && \
    mkdir build && cd build && \
    cmake .. && make && make install && \
    cd ../.. && rm -rf ttyd

# Passer à l'utilisateur non privilégié
USER minishelluser

# Lancer ttyd avec authentification
# CMD ["ttyd", "-c", "user:securepassword", "-W", "-p", "7681", "bash"]
CMD ["ttyd", "-c", "user:securepassword", "-W" , "-p", "7681", "/home/minishelluser/minishell"]
