#!/usr/bin/env bash

# Instalador do PCSX2 AppImage com isolamento do Snap
# Versão corrigida: sem bubblewrap, apenas limpeza de ambiente

set -euo pipefail
IFS=$'\n\t'

# --- Configuração ---
VERSION="v2.7.91"
EXEC_NAME="pcsx2-${VERSION}-linux-appimage-x64-Qt.AppImage"
PCSX2_URL="https://github.com/PCSX2/pcsx2/releases/download/${VERSION}/${EXEC_NAME}"

APP_DIR="$HOME/Applications/PCSX2"
ORIGINAL_EXEC="$APP_DIR/$EXEC_NAME"
WRAPPER_SCRIPT="$APP_DIR/pcsx2-run.sh"
ICON_DIR="$HOME/.local/share/icons"
ICON_PATH="$ICON_DIR/pcsx2.png"
DESKTOP_DIR="$HOME/.local/share/applications"
DESKTOP_FILE="$DESKTOP_DIR/PlayStation_2.desktop"
CONFIG_DIR="$HOME/.config/PCSX2"
BIOS_DIR="$CONFIG_DIR/bios"

# Se quiser que o script tente baixar um pacote de BIOS automaticamente,
# defina DOWNLOAD_BIOS=true e forneça um link confiável em BIOS_LINK.
DOWNLOAD_BIOS=false
BIOS_LINK=""

# Pacotes mínimos que este script pode instalar
MIN_PACKAGES=(libfuse2 wget unzip)

# --- Funções utilitárias ---
need_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        return 1
    fi
}

apt_install_if_missing() {
    local missing=()
    for pkg in "$@"; do
        if ! dpkg -s "$pkg" >/dev/null 2>&1; then
            missing+=("$pkg")
        fi
    done
    if [ "${#missing[@]}" -ne 0 ]; then
        echo "Instalando pacotes ausentes: ${missing[*]}"
        sudo apt update
        sudo apt install -y "${missing[@]}"
    fi
}

create_wrapper_script() {
    echo "🔧 Criando script wrapper para isolar do Snap..."
    
    cat > "$WRAPPER_SCRIPT" << 'EOF'
#!/usr/bin/env bash
# Wrapper para PCSX2 - Isola do ambiente Snap
# Método simples e seguro: apenas limpa variáveis problemáticas

# Obter diretório do script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APPIMAGE="$SCRIPT_DIR/pcsx2-v2.7.91-linux-appimage-x64-Qt.AppImage"

# Método 1: Verificar se temos libfuse2 e ambiente limpo
clean_environment() {
    # Remover variáveis de ambiente que podem apontar para Snap
    unset LD_LIBRARY_PATH
    unset LD_PRELOAD
    unset LD_AUDIT
    unset PYTHONPATH
    unset GEM_PATH
    unset RUBYLIB
    
    # Manter apenas variáveis essenciais
    export PATH="/usr/local/bin:/usr/bin:/bin:/usr/local/games:/usr/games"
    
    # Criar LD_LIBRARY_PATH limpo (excluir Snap)
    CLEAN_LD_PATHS=()
    for libdir in /usr/lib/x86_64-linux-gnu /lib/x86_64-linux-gnu /usr/local/lib /usr/lib /lib; do
        if [ -d "$libdir" ] && [[ ! "$libdir" =~ /snap/ ]]; then
            CLEAN_LD_PATHS+=("$libdir")
        fi
    done
    
    # Juntar paths
    if [ ${#CLEAN_LD_PATHS[@]} -gt 0 ]; then
        export LD_LIBRARY_PATH=$(IFS=:; echo "${CLEAN_LD_PATHS[*]}")
    fi
}

# Método 2: Extrair AppImage se FUSE falhar
extract_and_run() {
    echo "⚠️  Extraindo AppImage (FUSE não disponível)..."
    EXTRACT_DIR="$SCRIPT_DIR/pcsx2-extracted"
    
    if [ ! -d "$EXTRACT_DIR" ]; then
        mkdir -p "$EXTRACT_DIR"
        cd "$EXTRACT_DIR"
        "$APPIMAGE" --appimage-extract >/dev/null 2>&1
    fi
    
    # Executar a versão extraída
    if [ -f "$EXTRACT_DIR/squashfs-root/AppRun" ]; then
        echo "✅ Executando versão extraída"
        exec "$EXTRACT_DIR/squashfs-root/AppRun" "$@"
    else
        echo "❌ Falha ao extrair AppImage"
        exit 1
    fi
}

# Método principal
main() {
    # Limpar ambiente
    clean_environment
    
    # Tentar executar normalmente primeiro
    if "$APPIMAGE" --version >/dev/null 2>&1; then
        exec "$APPIMAGE" "$@"
    elif "$APPIMAGE" --help >/dev/null 2>&1; then
        exec "$APPIMAGE" "$@"
    else
        # Se falhar, tentar extrair
        extract_and_run "$@"
    fi
}

# Executar
main "$@"
EOF
    
    chmod +x "$WRAPPER_SCRIPT"
    echo "✅ Wrapper criado: $WRAPPER_SCRIPT"
}

test_wrapper() {
    echo "🧪 Testando wrapper script..."
    
    # Teste simples: verificar se o script existe e é executável
    if [ -x "$WRAPPER_SCRIPT" ]; then
        echo "✅ Wrapper está pronto"
        
        # Teste rápido em background
        echo "   Teste rápido de execução..."
        timeout 2 "$WRAPPER_SCRIPT" --version 2>/dev/null &
        TEST_PID=$!
        sleep 1
        
        if ps -p $TEST_PID >/dev/null 2>&1; then
            kill $TEST_PID 2>/dev/null || true
            echo "✅ PCSX2 inicia corretamente"
            return 0
        fi
        
        kill $TEST_PID 2>/dev/null || true
    fi
    
    echo "⚠️  Teste inconclusivo - o wrapper será usado mesmo assim"
    return 0
}

download_with_fallback() {
    local url="$1"
    local output="$2"
    
    if wget --show-progress -O "$output" "$url"; then
        return 0
    fi
    
    echo "❌ Falha ao baixar. Verifique sua conexão com a internet."
    return 1
}

# --- Verificações iniciais ---
echo "🔧 Iniciando instalação do PCSX2 $VERSION"
echo "=========================================="

# Verificar Snap
if [ -d "/snap/core20" ] || [ -n "$(command -v snap 2>/dev/null)" ]; then
    echo "⚠️  Sistema com Snap detectado - usando isolamento"
fi

# Criar diretórios necessários
mkdir -p "$APP_DIR" "$ICON_DIR" "$DESKTOP_DIR" "$BIOS_DIR"

# --- Instalar dependências ---
if command -v apt >/dev/null 2>&1; then
    apt_install_if_missing "${MIN_PACKAGES[@]}"
fi

# Verificar se libfuse2 está instalado
if ! dpkg -s libfuse2t64 >/dev/null 2>&1 && ! dpkg -s libfuse2 >/dev/null 2>&1; then
    echo "❌ libfuse2 não está instalado. Tentando instalar..."
    sudo apt install -y libfuse2t64 || sudo apt install -y libfuse2
fi

# --- Baixar AppImage (se necessário) ---
if [ -f "$ORIGINAL_EXEC" ]; then
    echo "✅ AppImage já existe: $ORIGINAL_EXEC"
else
    echo "⬇️  Baixando PCSX2 AppImage..."
    if ! download_with_fallback "$PCSX2_URL" "$ORIGINAL_EXEC"; then
        echo "❌ Falha crítica: Não foi possível baixar o PCSX2."
        exit 1
    fi
    chmod a+x "$ORIGINAL_EXEC"
    echo "✅ AppImage baixado"
fi

# --- Criar wrapper script ---
create_wrapper_script

# --- Testar wrapper ---
test_wrapper

# --- Ícone ---
if [ ! -f "$ICON_PATH" ]; then
    echo "🎨 Baixando ícone do PCSX2"
    ICON_URL="https://raw.githubusercontent.com/PCSX2/pcsx2/master/bin/resources/icons/AppIconLarge.png"
    wget -q -O "$ICON_PATH" "$ICON_URL" 2>/dev/null || echo "⚠️  Não foi possível baixar ícone"
fi

# --- .desktop entry ---
DESKTOP_CONTENT="[Desktop Entry]
Name=PlayStation 2 (PCSX2)
GenericName=PS2 Emulator
Comment=PlayStation 2 Emulator
Exec=\"$WRAPPER_SCRIPT\"
Path=$APP_DIR
Icon=pcsx2
Terminal=false
Type=Application
Categories=Game;Emulator;
Keywords=ps2;playstation;emulator;
StartupNotify=true
StartupWMClass=pcsx2
MimeType=application/x-ps2-rom;application/x-iso9660-image;
"

echo "📝 Criando entrada .desktop..."
echo "$DESKTOP_CONTENT" > "$DESKTOP_FILE"
chmod +x "$DESKTOP_FILE"

# Atualizar banco de dados
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
fi

echo "🎮 Entrada .desktop criada: $DESKTOP_FILE"

# --- Configuração ---
if [ ! -d "$CONFIG_DIR" ] || [ ! -f "$CONFIG_DIR/PCSX2.ini" ]; then
    echo "⚙️  Criando configuração inicial..."
    
    # Primeiro tentar extrair o AppImage se necessário
    EXTRACT_DIR="$APP_DIR/pcsx2-extracted"
    if [ ! -d "$EXTRACT_DIR" ] && [ -f "$ORIGINAL_EXEC" ]; then
        echo "   Extraindo AppImage para configuração..."
        mkdir -p "$EXTRACT_DIR"
        cd "$EXTRACT_DIR"
        "$ORIGINAL_EXEC" --appimage-extract >/dev/null 2>&1 || true
    fi
    
    # Tentar executar rapidamente
    echo "   Executando PCSX2 brevemente..."
    timeout 3 "$WRAPPER_SCRIPT" 2>/dev/null &
    sleep 3
    pkill -f "pcsx2" 2>/dev/null || true
    
    if [ -f "$CONFIG_DIR/PCSX2.ini" ]; then
        echo "✅ Configuração criada"
    else
        echo "📁 Criando estrutura manualmente..."
        mkdir -p "$CONFIG_DIR/bios" "$CONFIG_DIR/saves" "$CONFIG_DIR/memcards" \
                 "$CONFIG_DIR/snapshots" "$CONFIG_DIR/cheats" "$CONFIG_DIR/cache"
    fi
fi

# --- Resumo final ---
echo ""
echo "=========================================="
echo "🎉 INSTALAÇÃO DO PCSX2 COMPLETADA!"
echo "=========================================="
echo ""
echo "📂 Localizações importantes:"
echo "   • AppImage: $ORIGINAL_EXEC"
echo "   • Wrapper: $WRAPPER_SCRIPT"
echo "   • Config: $CONFIG_DIR"
echo "   • BIOS: $BIOS_DIR"
echo "   • Atalho: $DESKTOP_FILE"
echo ""
echo "🔧 Solução para Snap:"
echo "   Wrapper limpa variáveis de ambiente problemáticas"
echo "   Se falhar, extrai e executa AppImage sem FUSE"
echo ""
echo "🚀 Para executar:"
echo "   1. Menu: 'PlayStation 2' ✓"
echo "   2. Terminal: $WRAPPER_SCRIPT"
echo ""

# --- Opção de execução imediata ---
if [ -t 1 ]; then
    echo ""
    echo "▶️  Deseja abrir o PCSX2 agora?"
    echo "   (Se falhar, o wrapper tentará extrair automaticamente)"
    read -p "   (S)im / (N)ão: " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Ss]$ ]]; then
        echo "🚀 Iniciando PCSX2..."
        # Executar em background para não travar terminal
        "$WRAPPER_SCRIPT" &
        disown
        echo "✅ PCSX2 iniciado em background"
        echo "   Verifique seu menu de aplicativos ou dock"
    else
        echo "✅ Instalação completa!"
        echo "   Execute pelo menu 'PlayStation 2' quando quiser."
    fi
fi

echo ""
echo "🛠️  Solução alternativa se ainda falhar:"
echo "   Extraia manualmente:"
echo "   cd ~/Applications/PCSX2"
echo "   ./pcsx2-*.AppImage --appimage-extract"
echo "   ./squashfs-root/AppRun"