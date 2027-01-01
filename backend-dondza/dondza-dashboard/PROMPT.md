# Dondza Dashboard

Outro repositório: Java 25, Spring Boot 4.2 e Thymeleaf. É onde a equipa revê perguntas e vê utilizadores. O desenho dos ecrãs é o que já existe ("Dondza Admin").

**Começa só depois do passo 5 da API.** Lê `API.md` e `ARQUITECTURA.md` de `dondza-api`.

## Regras

- **Fala só com a API**, em `/v1/admin`. Sem `firebase-admin`, sem chave de serviço e sem base de dados própria. Se faltar um dado, pede um pedido novo na API.
- As regras (quem pode ver o quê, quando um passo abre) vivem na API. Aqui escondes o botão; quem recusa é a API.
- Páginas feitas no servidor. JavaScript só onde ajuda: atalhos A, C e S a rever, e colar do Excel.
- Um `ApiCliente` com `RestClient`, um só sítio para erros e tempo limite de 10 s.

## Entrar

1. A página de entrada usa o SDK do Firebase no navegador e obtém um ID token.
2. O dashboard envia-o a `POST /v1/admin/sessao` e recebe um cookie de sessão.
3. Guarda-o em `HttpOnly`, `Secure`, `SameSite=Strict`, por 5 dias no máximo. Em cada pedido à API vai como `Bearer`.
4. Protecção CSRF ligada em todos os formulários.
5. Ninguém se regista sozinho: entra-se por convite.

## Ordem

1. Entrar, menu e página de erro
2. Perguntas: lista, filtros, procurar
3. Rever em série, com atalhos
4. Editar, histórico e "Com avisos"
5. Passos e quadro
6. Importar (Excel, Word, PDF ou colar): mostra os erros antes de gravar
7. Equipa e convites
8. Utilizadores e um utilizador
9. Resumo

**Não mostres números inventados.** Instalações, avaliação e "na app agora" vêm da Google Play e do Firebase Analytics, que ainda não estão ligados: esconde esses cartões.

## Testes

Professor abre por link uma pergunta de outra disciplina; sessão fora do prazo a meio de uma edição, sem perder o texto; dois professores na mesma pergunta (a API responde 409 com a versão nova); importar 200 linhas com 5 erros; API em baixo.
