# Image-Lock
Utilitário local, leve e sem dependências externas para assinatura criptográfica (ECDSA) e verificação de integridade de imagens digitais no momento da captura.
## Princípios
- **Código Aberto (GNU GPLv3):** Livre para auditoria, uso e melhoria comunitária.
- **Processamento Local:** A verificação e a assinatura criptográfica acontecem diretamente no dispositivo, sem depender de servidores externos.
## ObjetivoDetetar qualquer alteração, edição ou adulteração posterior à captura original, garantindo prova matemática da autenticidade dos metadados e dos píxeis.
## Estrutura do Projeto- `src/signer.py` — Geração de hash SHA-256 e assinatura digital ECDSA da imagem.- `src/verifier.py` — Verificação offline da assinatura e deteção de adulteração.- `src/cli.py` — Interface simples de linha de comandos para assinar e verificar ficheiros
