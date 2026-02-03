##PCSX2 AppImage Installer - Manual Completo
📋 Descrição
Instalador automático do PCSX2 (emulador de PlayStation 2) para Linux (Ubuntu/Debian e derivados). Resolve conflitos com Snap e configura tudo automaticamente.

Links Oficiais:

🌐 Site: https://pcsx2.net

🐙 GitHub: https://github.com/PCSX2/pcsx2

📦 Releases: https://github.com/PCSX2/pcsx2/releases

📚 Documentação: https://pcsx2.net/docs

🚀 Instalação Rápida em 2 Passos
Passo 1: Dar Permissão de Execução
bash
# Opção A: Permissão básica (recomendado)
chmod +x pcsx2-installer.sh

# Opção B: Permissão completa
chmod 755 pcsx2-installer.sh

# Opção C: Se der erro "Permission denied"
bash pcsx2-installer.sh
Passo 2: Executar a Instalação
bash
# Executar normalmente
./pcsx2-installer.sh

# Se pedir senha sudo, digite sua senha de usuário
# Siga as instruções na tela
🛠️ Solução de Problemas
Erro: "Permission denied"
bash
# Solução 1: Dar permissão
chmod +x pcsx2-installer.sh

# Solução 2: Executar com bash
bash pcsx2-installer.sh

# Solução 3: Usar sudo no chmod
sudo chmod +x pcsx2-installer.sh
Erro: "Command not found"
bash
# Verificar localização
pwd
ls -la pcsx2-installer.sh

# Executar com caminho completo
./Downloads/pcsx2-installer.sh
# ou
bash ~/Downloads/pcsx2-installer.sh
Erro: Download falhou
bash
# 1. Verificar internet
ping -c 2 github.com

# 2. Verificar versão manualmente
# Acesse: https://github.com/PCSX2/pcsx2/releases
# Atualize VERSION no script

# 3. Baixar manualmente e colocar em:
# ~/Applications/PCSX2/
📁 Estrutura de Arquivos Criada
text
~/Applications/PCSX2/
├── pcsx2-v2.7.91-linux-appimage-x64-Qt.AppImage
└── pcsx2-run.sh (wrapper para isolar do Snap)

~/.config/PCSX2/
├── bios/       # ← COLOCAR BIOS AQUI (.bin, .rom)
├── saves/
├── memcards/
└── PCSX2.ini

~/.local/share/applications/
└── PlayStation_2.desktop (atalho no menu)
🔄 Atualização
Atualizar para Nova Versão
bash
# 1. Verificar versão atual em:
#    https://github.com/PCSX2/pcsx2/releases

# 2. Editar script (se necessário)
nano pcsx2-installer.sh

# 3. Alterar a versão (linha ~15):
#    VERSION="v2.7.91" → VERSION="vX.X.X"

# 4. Executar novamente
./pcsx2-installer.sh
Atualização Automática
Para buscar sempre a última versão, altere no script:

bash
# Mude de:
VERSION="v2.7.91"

# Para:
VERSION="latest"
🎮 Pós-Instalação
1. Adicionar BIOS (OBRIGATÓRIO)
bash
# Os arquivos de BIOS (.bin, .rom) devem ser colocados em:
~/.config/PCSX2/bios/

# Nota: Você precisa fornecer seus próprios arquivos de BIOS
# Consulte: https://pcsx2.net/bios.html para informações
2. Primeira Execução
bash
# Método A: Pelo menu de aplicativos ✓
# Busque por "PlayStation 2" no menu

# Método B: Pelo terminal
~/Applications/PCSX2/pcsx2-run.sh

# Método C: Atalho direto (raro)
~/.local/share/applications/PlayStation_2.desktop
3. Configuração Inicial
Na primeira execução do PCSX2:

Siga o assistente de configuração inicial

Configure os controles (gamepad/teclado)

Aponte para a pasta BIOS (já configurada automaticamente)

Ajuste configurações gráficas conforme seu hardware

⚠️ Informações Importantes
Requisitos do Sistema
Sistema Operacional: Ubuntu 20.04+, Debian 11+, ou derivados

Processador: CPU x86-64 com suporte a AVX2 (recomendado)

Memória RAM: Mínimo 4GB (8GB recomendado)

Placa de Vídeo: OpenGL 4.6 ou Vulkan 1.1

Espaço em Disco: ~200MB para instalação + espaço para jogos

Conflito com Snap (Ubuntu)
O script resolve automaticamente conflitos com o ambiente Snap do Ubuntu criando um wrapper que isola o PCSX2.

BIOS - Aviso Legal
Você deve possuir uma cópia legítima da BIOS do PlayStation 2

Distribuir BIOS é violação de direitos autorais

Consulte o site oficial para orientações: https://pcsx2.net/bios.html

🔗 Links de Suporte
Suporte Técnico
Fórum Oficial: https://forums.pcsx2.net

GitHub Issues: https://github.com/PCSX2/pcsx2/issues

Lista de Compatibilidade: https://pcsx2.net/compatibility-list.html

Recursos Úteis
Wiki: https://wiki.pcsx2.net

FAQ: https://pcsx2.net/faq.html

Requisitos Detalhados: https://pcsx2.net/requirements.html

Guias de Configuração: https://pcsx2.net/docs

📊 Verificação da Instalação
Comandos para Verificar
bash
# Verificar se os arquivos foram criados
ls -la ~/Applications/PCSX2/
ls -la ~/.config/PCSX2/
ls -la ~/.local/share/applications/ | grep PlayStation

# Verificar versão instalada
ls ~/Applications/PCSX2/ | grep -o 'pcsx2-v[0-9].*'

# Testar execução rápida
timeout 2 ~/Applications/PCSX2/pcsx2-run.sh --version 2>&1 | head -5
Desinstalação (se necessário)
bash
# Remover completamente
rm -rf ~/Applications/PCSX2
rm -f ~/.local/share/applications/PlayStation_2.desktop
rm -rf ~/.config/PCSX2

# Manter apenas configurações/saves
# rm -rf ~/Applications/PCSX2 ~/.local/share/applications/PlayStation_2.desktop
📌 Dica: Sempre verifique https://pcsx2.net para atualizações e notícias!
Última verificação: $(date +%d/%m/%Y)
Script compatível com: Ubuntu 20.04+, Debian 11+, Linux Mint, Pop!_OS, etc.

