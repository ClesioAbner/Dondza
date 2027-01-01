# Dondza: capa e autenticação

Vais mudar a capa e a forma de entrar na app Flutter do Dondza. Vê primeiro `0-fluxo.jpg`. O anel laranja mostra onde se toca; **não faz parte da app**.

**Não mexas em mais nada.** Isto substitui tudo o que os pacotes anteriores dizem sobre a capa, criar conta e entrar. Saem: o painel por cima da fotografia, o número de telemóvel, o código por SMS e as páginas de apresentação.

## Antes de escrever código

1. Procura os ecrãs actuais da capa e da conta. Diz-me que ficheiros vais mudar e espera pelo meu ok.
2. Confirma que pacotes já existem: `firebase_core`, `firebase_auth`, `google_sign_in`, `flutter_facebook_auth`. Só instalas os que faltam, e dizes-me a versão.
3. Se o Firebase ainda não estiver ligado, faz primeiro os ecrãs com uma `AuthService` falsa, atrás de uma interface. Depois ligas a verdadeira sem mexer nos ecrãs.
4. Se faltar alguma coisa, pergunta.

## Quem vê o quê ao abrir

| Situação | Abre |
|---|---|
| Já tem sessão | Início. Nunca lhe peças a password outra vez |
| Terminou a sessão neste telemóvel | Capa; "Já tenho conta" abre `2-ja-usou-este-telemovel` |
| Nunca entrou | Capa; "Criar conta" abre `1-criar-conta` e "Já tenho conta" abre `2-entrar` |
| Tem sessão mas falta o nome | `1-se-faltar-o-nome` |

Ecrãs em `ecras/`. Versão escura em `ecras/escuro/`.

## 0. Capa (`0-capa`)

- Fotografia `capa_acacias.jpg`, encostada ao topo e cortada para as três caras ficarem sempre à vista. Por cima, em baixo, um escuro `#0B1A12` que começa a 42% da altura e fica cheio aos 67%. Em cima, o mesmo a 60%, até aos 20%.
- Em 393 de largura: nome (`nome-branco.svg`) a 24 da esquerda, 56 do topo, altura 26. Sem ícone e sem Dondo.
- "Marrar é maningue nice." em 45/47, peso 800, espaço entre letras −5%. Cabe em duas linhas a partir de 360 de largura; se a pessoa usar letra grande, encolhe a fotografia, nunca cortes a frase.
- "Criar conta" branco cheio; "Já tenho conta" só com contorno branco a 50%.
- É igual no tema claro e no escuro. A animação de abertura não muda.

## As páginas

Um só componente, `PaginaConta`: faixa `#245C3F` em cima, com a seta, o título e o Dondo, e uma folha com raio 28 em cima.

- Faixa: 196 de altura (178 em `1-criar-conta`, 330 em `2-ja-usou-este-telemovel`). O Dondo fica atrás da folha.
- **Com o teclado aberto**, a faixa encolhe para 104, o título passa a uma linha e o Dondo sai (`2-entrar-com-teclado`), em 200 ms. O campo e o botão têm de se ver sempre. Em ecrãs baixos a folha faz scroll.
- Campos de 56, raio 16. O contorno: `#C9D3CA` normal, `#336A4C` activo, `#B3261E` com erro. O nome do campo fica sempre por cima; não uses só texto de exemplo.
- A seta e o botão de voltar do Android vão à Capa. Trocar entre "Entrar" e "Criar conta" não empilha páginas e leva o e-mail já escrito.
- No escuro: folha `#111412`, campos `#1B1F1C` com contorno `#3B433D`, activo `#7CC79E`, botão `#2F7A55`, links `#7CC79E`, erro `#FF8A80`. A faixa não muda. As cores dos símbolos do Google e do Facebook também não.

## 1. Criar conta (`1-criar-conta`)

- Google e Facebook primeiro; depois nome, e-mail e password na mesma página.
- No iPhone, "Continuar com a Apple" fica por cima dos dois, a toda a largura.
- **Nome:** 2 a 40 letras, com acentos e apóstrofo.
- **E-mail:** tira os espaços das pontas. Se o fim parecer engano (`gmial.com`, `gmail.co`, `hotmal.com`), mostra por baixo "Querias dizer gmail.com?" e corrige com um toque. Não impeças.
- **Password:** pelo menos 8 caracteres. Não exijas maiúsculas nem símbolos. Vê-se enquanto se escreve; o olho esconde. Recusa as muito óbvias (`12345678`, `password`, o próprio e-mail): "Essa é fácil de adivinhar. Inventa outra."
- Os erros só aparecem depois de sair do campo ou de tocar no botão.
- Fluxo: `createUserWithEmailAndPassword` → `PUT /v1/eu` com o nome → `setLanguageCode('pt')` e `sendEmailVerification` → Início. Se o `PUT` falhar, tenta outra vez sozinho; não cries a conta duas vezes.
- **Google, Facebook e Apple:** se já houver conta, entra; se não houver, cria. Com nome, segue logo para o Início. Sem nome, abre `1-se-faltar-o-nome`.
- **`1-criar-email-ja-usado`:** "Entrar nela" abre `2-entrar` com o e-mail preenchido. Não digas de que forma a conta foi criada: o Firebase não o revela.

## 2. Entrar

- **`2-entrar`:** e-mail, password, "Entrar" e, por baixo, Google e Facebook. A password vem escondida.
- **`2-entrar-a-espera`:** tudo fica preso e o botão diz "A entrar". Cancelar no Google volta ao formulário, sem mensagem.
- **`2-entrar-password-errada`:** o Firebase dá o mesmo erro para e-mail e para password. **Nunca digas qual dos dois está errado.** O e-mail fica escrito; a password apaga-se ao voltar a escrever.
- Muitas tentativas: "Tentaste muitas vezes. Espera um pouco ou cria outra password."
- Conta suspensa: "Esta conta está parada. Escreve-nos." com o endereço de ajuda.
- **`2-entrar-sem-internet`:** o que foi escrito não se perde.
- **`2-ja-usou-este-telemovel`:** guarda no telemóvel só o primeiro nome, o avatar e a forma de entrar da última pessoa. **Nunca a password.** Se foi com e-mail, em vez do botão do Google mostra o campo da password. "Usar outra conta" apaga isto e abre `2-entrar`. Apagar a conta também apaga isto.
- Deixa o telemóvel guardar e preencher: `AutofillGroup`, com `email`, `password` e `newPassword`.

## 3. Esqueci a password

- `3-esqueci-a-password` leva o e-mail já escrito em "Entrar". Chama `setLanguageCode('pt')` e `sendPasswordResetEmail`.
- **`3-ver-o-e-mail` aparece sempre igual, haja conta ou não.** Não digas que o e-mail não existe.
- "Mandar outra vez" só ao fim de 60 segundos. "Abrir o e-mail" abre a aplicação de e-mail; se não houver nenhuma, o botão não aparece.
- A nova password cria-se na página do Firebase, no navegador.
- Quem está dentro da app muda a password em A tua conta → "Mudar a password", pelo mesmo link. Só aparece a quem entra com e-mail.

## 4. Confirmar o e-mail

- Só para contas com e-mail e password. O cartão (`4-inicio-confirmar-o-e-mail`) fica no Início até a pessoa confirmar. **Não impede nada:** pode marrar, jogar e criar salas.
- `4-confirmar-o-e-mail`: "Mudar" pede a password outra vez e usa `verifyBeforeUpdateEmail`. Não uses `updateEmail`.
- Ao voltar à app, `reload()` e, se já confirmou, o cartão desaparece.

## Regras

- **A password nunca sai da app a não ser para o Firebase.** Nem para a nossa API, nem para registos, nem para relatórios de erros.
- Cada pedido à API leva o token do Firebase, como já está no `FIREBASE.md`.
- Textos exactamente como nos ecrãs. "Password", não "palavra-passe" nem "senha".
- Leitor de ecrã: cada campo diz o nome, e o erro é lido quando aparece. Alvos de toque com 48 ou mais.

## Na consola do Firebase (faço eu, guia-me)

1. Authentication → Sign-in method → **E-mail/password: ligar**. "Link por e-mail" fica desligado.
2. Settings → User actions → protecção contra enumeração de e-mails: **deixar ligada**.
3. Templates: língua português, nome do remetente "Dondza".
4. Limites do plano grátis, por dia: 1.000 e-mails para confirmar e 150 para recuperar a password. Não faças upgrade por causa disto.

O servidor também muda um pouco: vê `PARA-A-API.md`.

## Testes

- Criar com e-mail, fechar a app, abrir: vai directo ao Início.
- Criar com o Google quem já tem conta com o Google: entra.
- Conta com e-mail confirmado, depois Google com o mesmo e-mail: é a mesma conta e não perde o progresso.
- Conta com e-mail **por confirmar**, depois Google com o mesmo e-mail: vê o que acontece à password e diz-me. O `uid` e o progresso têm de ser os mesmos.
- Facebook sem e-mail; Google sem nome; cancelar o Google; rede a cair depois de criar e antes do `PUT`.
- Recuperar a password de um e-mail que não existe: o mesmo ecrã.
- 360 × 640; letra a 200%; tablet; teclado aberto em todas as páginas; claro e escuro.
- Gestor de passwords do Google guarda e preenche.
- **App instalada pela Play Store (teste interno):** Google, Facebook e e-mail.

Um commit por parte: capa, páginas, criar, entrar, recuperar, confirmar. No fim de cada uma, mostra-me os ecrãs.
