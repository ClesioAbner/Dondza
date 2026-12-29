# Dondza: Google Play e App Store

Visto nas páginas oficiais a 29 de Dezembro de 2026, menos as linhas com *, que são de conhecimento geral e tens de confirmar. **As regras mudam: volta a ver tudo antes de enviar.**

## O que o Claude Code faz

| Regra | Loja | Na Dondza |
|---|---|---|
| Feita para o Android 16 (API 36) | Google | `targetSdk 36`; ecrã de ponta a ponta e gesto de voltar testados |
| Bibliotecas com páginas de 16 KB * | Google | confirma com o verificador do Android Studio |
| Feita com o SDK do iOS 26 ou mais recente | Apple | compila com o Xcode 26 |
| Outra forma de entrar que proteja o e-mail, se houver Google ou Facebook | Apple | "Continuar com a Apple" no iPhone |
| Apagar a conta dentro da app | as duas | `7-apagar-conta`; no Google, também o endereço na internet |
| Nome e fotografia vistos por outros: filtrar, denunciar, bloquear e ter contacto | as duas | filtro de nomes no servidor, folha `5-opcoes-da-pessoa`, e-mail de apoio em Ajuda |
| Poder denunciar, dentro da app, o que a IA cria | Google | bandeirinha em cada pergunta, `13-…/3-ha-um-erro` |
| Política de privacidade com responsável, contacto, dados, partilha, segurança e prazos | Google | `legal/privacidade.html` tem todos os pontos; faltam os teus dados a laranja |
| Entrar obrigatório só quando a app precisa de conta | Apple | os passos, as batalhas e os amigos precisam. Explica isto na nota para a revisão |
| Pedir licença antes de mandar dados a uma IA de outra empresa | Apple | `11-…/0-antes-de-enviar`, com o nome do serviço; desliga-se em Privacidade e termos |
| Não pedir dados que a app não precisa | as duas | só o nome é obrigatório; sem localização nem contactos |
| Notificações: a app funciona sem elas | Apple | o lembrete é opcional |
| Manifesto de privacidade e razões das API | Apple | `PrivacyInfo.xcprivacy`, também das bibliotecas |
| Sem identificadores de publicidade * | as duas | tira a permissão `AD_ID`; não há anúncios |

- Confirma que nenhuma biblioteca recolhe dados que a política não diz.
- Nada de "em breve" com ecrãs partidos: o que não está pronto não aparece, ou diz só "Em breve".

## O que o Clésio faz

1. **Começa já o teste fechado do Google.** Uma conta pessoal criada depois de 13 de Novembro de 2023 precisa de **12 pessoas inscritas durante 14 dias seguidos** antes de pedir para lançar. Convida 20, para sobrar.
2. Preenche as falhas a laranja em `legal/`, mete as páginas num endereço teu e dá-as a ler a um jurista.
3. Decide a idade. Os textos dizem **13 anos ou mais**. Se aceitares mais novos, entram as regras do Google para famílias.
4. Google: segurança dos dados, público-alvo, classificação do conteúdo, endereço para apagar a conta.
5. Apple: conta de programador, um Mac ou um serviço que compile para iPhone, etiquetas de privacidade e as perguntas da idade.
6. Conta de teste para as duas lojas, com o passo 3 de Inglês aberto, um amigo e um documento já lido.
7. **Troca as duas fotografias antes de lançar:** `capa_acacias.jpg` e `inicio_turma.jpg` foram geradas por IA. Uma fotografia tua com colegas, no mesmo tamanho e com o mesmo nome, resolve. Pede autorização por escrito a quem aparece e, se for menor, ao encarregado.
8. Capturas verdadeiras da app. Não digas "a melhor" nem uses o nome do Ministério.

**Lança primeiro no Google Play.** O iPhone vem depois, com a mesma app.

## A lei de Moçambique

A Lei de Protecção de Dados Pessoais foi aprovada pelo Parlamento na especialidade a 18 de Dezembro de 2026. Faltam a votação final, a promulgação e a publicação: **ainda não está em vigor.** A proposta diz que quem tem menos de 18 anos precisa da autorização do encarregado de educação, e que os dados só saem do país com condições.

- Para já, nada muda no registo. Pergunta ao jurista quando a lei sair no Boletim da República.
- **Deixa preparado, desligado:** uma constante `pedirAutorizacao = false`. Quando for ligada, depois do nome pergunta o ano de nascimento e, a quem tem menos de 18, o contacto do encarregado, que confirma por mensagem.
- Guarda a data e a versão dos termos que cada pessoa aceitou.
