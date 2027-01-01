# Firebase, do princípio ao fim

Limites confirmados na documentação da Google a 1 de Janeiro de 2027.

O Firebase faz três coisas e mais nada:

| Serviço | Para quê |
|---|---|
| **Authentication** | entrar com o Google, o Facebook ou o e-mail e password |
| **Cloud Messaging** | mandar avisos para o telemóvel |
| **App Check** | recusar pedidos que não vêm da app |

Não guarda dados do Dondza. Contas, passos, salas, turmas, PDF e fotografias ficam na VPS. **Não ligues** Firestore, Storage, Functions, Analytics nem a entrada por número (SMS).

## A. O que o Clesio faz na consola

Claude: guia-me aqui um passo de cada vez e espera que eu diga "feito". Os nomes dos botões podem ter mudado.

### 1. Projecto
1. Abre `console.firebase.google.com` e cria o projecto `dondza`.
2. **Google Analytics: desliga.** Há menores na app e não precisamos dele.
3. Confirma que o plano é **Spark**. Não pede cartão. Se algum botão pedir para passar a Blaze, pára e pergunta.

### 2. Identificador da app
Antes de registar a app, confirma o `applicationId` em `android/app/build.gradle`. **Não pode ser `com.example...`**: a Play Store recusa, e depois de publicada já não se muda. Sugestão: `mz.dondza.app`. Pergunta-me antes de mudares.

### 3. Ligar a app Flutter
Na pasta do projecto:

```
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

Escolhe o projecto `dondza` e, por agora, só Android. Cria `lib/firebase_options.dart`. Esse ficheiro não tem segredos e pode ir para o repositório. Corre o último comando outra vez quando juntares o iPhone.

### 4. Entrar com o Google
1. Authentication → Sign-in method → Google → ligar. Escolhe o e-mail de apoio.
2. Junta à app Android as impressões **SHA-1 e SHA-256** do teu computador (`./gradlew signingReport`, na pasta `android`).
3. **Depois de enviares a app para a Play Store, junta também as duas que a Play Console mostra em "Assinatura de apps".** Sem isto, o Google funciona no teu telemóvel e falha a quem instala da loja.

### 5. Entrar com o Facebook
1. Em `developers.facebook.com`, cria uma app e junta o Facebook Login. Pede só `public_profile` e `email`.
2. Copia o App ID e o App Secret para Authentication → Sign-in method → Facebook.
3. Copia o endereço de retorno que o Firebase mostra para "Valid OAuth Redirect URIs", na Meta.
4. Junta a app Android: identificador e *key hashes*, do teu computador e da Play Store.
5. A Meta pede o endereço da política de privacidade e o de apagar a conta. São `privacidade.html` e `apagar-conta.html`, em `legal/`, no pacote `actualizacao-app`. Têm de estar no ar antes deste passo.
6. Passa a app de "Development" para "Live". **Antes disso só tu consegues entrar.** A Meta pode pedir-te uma verificação: trata disto cedo.

### 6. Entrar com e-mail e password
1. Authentication → Sign-in method → E-mail/password: ligar. "Link por e-mail" fica desligado.
2. Settings → User actions → protecção contra enumeração de e-mails: **deixa ligada**.
3. Templates: língua português, remetente "Dondza".

### 7. Definições do Authentication
- "Uma conta por endereço de e-mail": ligado.
- Domínios autorizados: junta o do dashboard.
- **Não carregues em "Upgrade to Identity Platform".** Com ele, o plano grátis passa a ter um limite de 3.000 pessoas por dia. Não precisamos de nada do que traz.

### 8. Avisos
No Android não há nada a fazer na consola. No iPhone é preciso uma chave APNs da conta Apple: fica para quando a app for para a App Store.

### 9. App Check
1. App Check → a app Android → Play Integrity. Precisa da SHA-256 e da app já criada na Play Console.
2. Validade do token: **1 dia**.
3. Para o emulador e o teu telemóvel, regista um *debug token*.

### 10. A chave da API
1. Definições do projecto → Contas de serviço → Gerar nova chave privada.
2. Guarda o ficheiro **fora do repositório**. Na VPS, com permissões `600`, só para o utilizador da API.
3. **Nunca a mandes por mensagem nem a coles numa conversa, nem nesta.** Quem a tiver manda em todas as contas. Se escapar, apaga-a na mesma página e cria outra.

## B. O que se faz na app Flutter

Pacotes: `firebase_core`, `firebase_auth`, `google_sign_in`, `flutter_facebook_auth`, `firebase_messaging`, `firebase_app_check`. Diz-me as versões antes de instalares.

- **Entrar:** a app entra pelo Google, pelo Facebook ou com e-mail e password e fica com a sessão. Logo a seguir chama `PUT /v1/eu`. Se este pedido falhar, tenta outra vez; não mandes a pessoa entrar de novo.
- **Cada pedido** leva dois cabeçalhos: `Authorization: Bearer <ID token>` e `X-Firebase-AppCheck: <token>`. Um só sítio os junta. Deixa o SDK renovar o ID token. Com `401`, renova uma vez e repete; se falhar outra vez, vai para a entrada.
- **Sem internet:** quem já entrou continua a marrar. Nunca termines a sessão por falta de rede.
- **Mesmo e-mail no Google e no Facebook:** "Já tens conta com o Google. Entra por aí."
- **Avisos:** só pedes autorização depois do primeiro passo feito, no ecrã dos lembretes. Com um sim, envias o token a `PUT /v1/eu/dispositivos/{id}` e repetes quando ele muda. Ao terminar a sessão, apagas esse token no telemóvel.
- **Tópico `voltamos`:** a app inscreve-se no ecrã de manutenção, se a pessoa tocar em "Avisa-me", e sai quando o aviso chega.
- **Tocar num aviso** abre o sítio certo: o desafio, a sala da turma, o resultado ou "Os teus dados".
- **O lembrete das 18:00 não passa pelo Firebase.** É o telemóvel que o dá.

## C. O que se faz na API

`firebase-admin` **9.12.0 ou mais recente**: é a primeira versão de Java que confirma tokens do App Check.

| Passo da API | O que usa do Firebase |
|---|---|
| 1 | `verifyIdToken` em todos os pedidos. Com o emulador, sem chave nenhuma |
| 5 | `createSessionCookie` para o dashboard, 5 dias no máximo |
| 6 | a chave verdadeira, na VPS, por variável de ambiente (`GOOGLE_APPLICATION_CREDENTIALS`) |
| 9 | Cloud Messaging: "a turma vai jogar" |
| 11 | os outros três avisos e o App Check |
| 12 | `deleteUser`, ao apagar a conta |

- **O `uid` vem sempre do token.** Nunca do corpo nem do endereço do pedido.
- **Apagar a conta:** põe `estado = 'a_apagar'` e a partir daí tudo responde 403. Depois apaga os ficheiros, chama `deleteUser` e, só com a resposta certa, apaga a linha de `pessoas`. Se o Firebase falhar, a linha fica e a limpeza tenta outra vez de 15 em 15 minutos. `USER_NOT_FOUND` conta como apagado.
- **Suspender:** grava na base de dados e chama `revokeRefreshTokens`.
- **Avisos:** envia fora da transacção, até 500 de cada vez. Se responder `UNREGISTERED`, apaga esse token. Um aviso que falha nunca estraga o pedido que o criou.
- **O texto do aviso não leva dados pessoais** além do primeiro nome. Aparece no ecrã bloqueado.
- **App Check em duas fases:** primeiro só conta quantos pedidos vêm sem token válido. Quando quase todos vierem certos, durante uma semana, pergunta-me se passas a recusar. A opção fica em `application.yml`. Não se usa em `/admin` nem em `GET /saude`.

## Limites do plano grátis

| O quê | Limite | O que fazer |
|---|---|---|
| Contas novas pela mesma ligação | **100 por hora** | Numa escola, com todos no mesmo Wi-Fi, a conta 101 falha. Mostra "Há muita gente a entrar agora. Tenta daqui a pouco." Antes de ires a uma escola, vê se dá para subir o limite em Authentication → Settings |
| Verificações do App Check, no Android | 10.000 por dia | Com o token a valer 1 dia, cada telemóvel gasta cerca de uma. Perto de 8.000 por dia, pede mais na Play Console |
| Avisos | 600.000 por minuto | Não lá chegamos |
| E-mails para recuperar a password | 150 por dia | "Mandar outra vez" só ao fim de 60 segundos |
| E-mails para confirmar a conta | 1.000 por dia | Não impede ninguém de marrar; pede-se outra vez no dia seguinte |
| Pessoas activas, sem Identity Platform | a página de preços não indica nenhum | Não faças o upgrade do ponto A7 |

Se o App Check chegar ao limite, a API aceita o pedido e regista-o. **Nunca deixes um limite do Firebase trancar os alunos fora da app.**

## Testes

- Token de outro projecto, fora do prazo, com a assinatura mudada e sem token: sempre 401.
- `uid` de outra pessoa no corpo do pedido: ignorado.
- Conta do Facebook sem e-mail: entra.
- Conta suspensa com um token ainda válido: 403 em menos de 1 minuto.
- Firebase em baixo: quem já entrou continua a marrar e a jogar; só entrar e receber avisos falham.
- App Check com token falso: nas duas fases.
- Aviso entre as 21 e as 6 horas: não sai. Token morto: desaparece da tabela.
- Apagar a conta com o Firebase em baixo: a conta fica `a_apagar`, ninguém a vê nem entra nela, e desaparece quando ele voltar.
- **App instalada pela Play Store (teste interno):** entrar com o Google, com o Facebook e com o e-mail. É aqui que costuma falhar.
