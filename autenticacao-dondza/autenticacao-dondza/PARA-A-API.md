# O que muda na API

Dá isto ao Claude Code no projecto `dondza-api`. Se ainda não começaste a API, usa estas regras desde o início. O `FIREBASE.md` deste pacote substitui o que está em `dondza-api/`.

1. **Forma de entrar.** A tabela `pessoas` passa a aceitar `email`:

```sql
-- V2__entrar_com_email.sql (se a V1 já correu nalgum sítio; senão, muda a V1)
alter table pessoas drop constraint pessoas_metodo_check;
alter table pessoas add constraint pessoas_metodo_check
  check (metodo in ('google','facebook','apple','email','telefone'));
```

2. **`metodo` vem do token**, em `firebase.sign_in_provider`: `password` grava-se como `email`; `google.com`, `facebook.com` e `apple.com` como `google`, `facebook` e `apple`. Nunca do corpo do pedido.
3. **`GET /v1/eu`** devolve também `emailPorConfirmar`: verdadeiro só quando a pessoa entra com e-mail e `email_verified` é falso no token.
4. **A API nunca recebe, guarda nem regista passwords.** Se um pedido trouxer um campo `password`, responde `422`.
5. **`/v1/admin`:** quem é da equipa só entra com o e-mail confirmado. Um convite para `ana@escola.mz` não serve a quem criou uma conta com esse e-mail sem o confirmar.
6. **Apagar a conta** continua a pedir um token com menos de 5 minutos: a app pede a password outra vez.

Testes: token com `sign_in_provider = password`; e-mail por confirmar a tentar entrar no dashboard (403); `uid` igual depois de ligar o Google.
