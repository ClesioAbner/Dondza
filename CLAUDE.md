# Dondza

Desde 2026-12-24 o design de referência é o fluxo novo, em `dondza-fluxo/dondza-fluxo/`:

@dondza-fluxo/dondza-fluxo/CLAUDE.md

## Decisões provisórias (o utilizador ainda não escolheu)
- App em Flutter, na pasta `app/`.
- Sem servidor: dados de exemplo (`Fake…`/`…Falso`) até se escolher o backend.
- Entrar por SMS, como hoje, até se decidir Google ou Facebook.
- Serviço de IA dos documentos: por decidir (etapa 5).

## Regras técnicas da app
Continuam as de `dondza-design/CLAUDE.md` (Riverpod, go_router, pacotes permitidos, acessibilidade, forma de trabalhar), com estas mudanças:
- As referências visuais são `ecras/png`, `ecras/html` e `design/tokens.json` do fluxo, não as de `dondza-design`.
- O código do design novo vive em `app/lib/design/` (cores, letra, medidas, componentes). Os ecrãs novos usam só isso.
- Os ecrãs antigos ficam até a etapa deles os substituir; no fim apagam-se com `lib/core/widgets` e `lib/app/tokens.dart`.

@dondza-design/CLAUDE.md
