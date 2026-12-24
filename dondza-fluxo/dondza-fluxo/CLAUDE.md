# DONDZA

App Android de quiz e estudo para alunos moçambicanos. Interface em português de Moçambique.

## Material
- `FLUXO.md`: navegação e regras. Ler primeiro.
- `ecras/png/`: referência visual (393×852). `ecras/html/`: medidas e estilos; protótipos estáticos, não é código de produção.
- `design/tokens.json`, `assets/img/`, `dados/banco_perguntas.json`.

## Antes de escrever código
Perguntar ao utilizador e não assumir: stack da app (Flutter, React Native ou nativo), backend e base de dados, fornecedor de autenticação (Google, Facebook, SMS) e serviço de IA para os documentos.

## Regras
- Login obrigatório.
- Pontuação, respostas certas e duelos validados no servidor. O cliente não recebe a resposta certa de um duelo antes de responder.
- Cada ecrã com dados tem estados de carregamento, vazio, erro e sem rede.
- Eliminação de conta na app e por página web.
- Perguntas geradas por IA têm botão de reportar; pedir consentimento antes de enviar um documento.
- Sem permissões de contactos nem de armazenamento (usar o selector de ficheiros do sistema).
- Perguntas com ID estável e estado de revisão; o banco actual ainda não foi revisto por um professor.
- Bandeiras: flag-icons (MIT), manter a atribuição.

## Ordem sugerida
1. Tokens e componentes. 2. Navegação e autenticação. 3. Disciplinas e motor de quiz. 4. Caminho e progresso. 5. Estudar com documentos. 6. Duelos e salas.
