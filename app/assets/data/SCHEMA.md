# Banco de perguntas da Dondza

Formato dos ficheiros de conteúdo da Fase 1. O teste
`test/data/question_bank_test.dart` valida tudo o que está aqui. Corre-o
depois de mudar uma pergunta:

```
flutter test test/data/question_bank_test.dart
```

## Ficheiros

```
assets/data/
  disciplinas.json                   catálogo: disciplinas, níveis e unidades
  perguntas/<disciplina>/<nivel>.json  as lições de um nível
  SCHEMA.md                          este ficheiro
  REVER.md                           perguntas a confirmar por um professor
```

Os níveis são `iniciante`, `medio` e `dificil`. Cada disciplina tem um
ficheiro por nível. Ao criar uma pasta nova em `perguntas/`, junta-a também
aos `assets` do `pubspec.yaml`.

## disciplinas.json

```json
{
  "emBreve": "Mais disciplinas chegam em breve.",
  "disciplinas": [
    {
      "id": "fisica",
      "sigla": "fis",
      "nome": "Física",
      "descricao": "Forças, energia, ondas",
      "icone": "ic_fisica.png",
      "sinonimos": [],
      "niveis": {
        "iniciante": [{ "id": "grandezas-e-unidades-si", "nome": "Grandezas e unidades SI" }],
        "medio": [{ "id": "leis-de-newton", "nome": "Leis de Newton" }],
        "dificil": [{ "id": "eletricidade-e-lei-de-ohm", "nome": "Eletricidade e lei de Ohm" }]
      }
    }
  ]
}
```

| Campo | Para quê |
|---|---|
| `id` | Nome da pasta em `perguntas/`. Não muda depois de publicado. |
| `sigla` | 3 letras usadas nos ids das perguntas (ex.: `fis`). |
| `nome`, `descricao` | Texto do cartão no J02. |
| `icone` | Ficheiro em `assets/img/` (vem de `dondza-design/assets/img/ic_*.png`). `null` se o design ainda não tem ícone: a app mostra o globo (`ic_cultura.png`). |
| `sinonimos` | Ids de temas antigos que abrem esta disciplina (ex.: `cultura`, o tema geral das batalhas, abre `mocambique`). |
| `niveis` | Para cada nível, as unidades por ordem: `id` e `nome`. |
| `emBreve` | Nota por baixo da grelha do J02. |

## perguntas/\<disciplina\>/\<nivel\>.json

```json
{
  "disciplina": "fisica",
  "nivel": "medio",
  "licoes": [
    {
      "id": "fis-med-l1",
      "unidade": "leis-de-newton",
      "titulo": "Leis de Newton",
      "perguntas": [
        { "id": "fis-med-l1-q1", "tipo": "multipla", "enunciado": "…",
          "opcoes": ["…", "…", "…", "…"], "correta": 1,
          "explicacao": "…", "revisto": false },
        { "id": "fis-med-l1-q2", "tipo": "vf", "enunciado": "…",
          "correta": true, "explicacao": "…", "revisto": false },
        { "id": "fis-med-l1-q3", "tipo": "completar",
          "enunciado": "A força mede-se em ___.",
          "opcoes": ["newtons", "joules", "watts", "pascais"], "correta": 0,
          "explicacao": "…", "revisto": false }
      ]
    }
  ]
}
```

### Lição

- `id`: `<sigla>-<nível>-l<n>`, com o nível abreviado (`ini`, `med`, `dif`)
  e `n` a posição da lição no ficheiro (1, 2, …).
- `unidade`: um dos ids desse nível em `disciplinas.json`. Cada unidade tem
  pelo menos uma lição.
- `titulo`: aparece por cima das perguntas.
- `perguntas`: exatamente 5. São 3 de escolha múltipla, 1 de verdadeiro ou
  falso e 1 de completar, com a mais fácil primeiro.

### Pergunta

| Campo | Tipos | Regra |
|---|---|---|
| `id` | todos | `<id da lição>-q<n>` (ex.: `fis-med-l1-q3`). Único e estável. |
| `tipo` | todos | `multipla` (B10), `vf` (B14) ou `completar` (B15). |
| `enunciado` | todos | Até 140 caracteres. No `completar`, tem um só `___`. |
| `opcoes` | `multipla`, `completar` | Exatamente 4, todas diferentes, até 40 caracteres cada. |
| `correta` | todos | Índice da opção certa (0 a 3). No `vf`, `true` ou `false`. |
| `explicacao` | todos | 1 a 2 frases: porque a certa está certa, sem repetir o enunciado. |
| `revisto` | todos | `true` depois de um professor confirmar a pergunta. |

## Regras de qualidade

1. Exatamente uma resposta certa. Os distratores são plausíveis, do mesmo
   tipo e de tamanho parecido com a certa. Nada de «Todas as anteriores».
2. Português de Moçambique, na norma europeia («ecrã», «facto», «equipa»).
   Em Inglês, o enunciado e as opções são em inglês e a explicação é em
   português.
3. Contextos moçambicanos nos problemas: metical, chapa, machamba, Maputo,
   Beira, Nampula, nomes moçambicanos.
4. Só factos certos. Se uma data, um número ou um nome for incerto, não se
   usa. História: factual e neutra, sem opiniões políticas.
5. Os ids nunca mudam: o progresso e as estatísticas ligam-se a eles. Para
   tirar uma pergunta, troca-a por outra com um id novo.

## Tipos futuros

Ainda não existem no banco nem nos ecrãs. Ficam aqui para o formato não
mudar quando chegarem. Todos levam também `id`, `tipo`, `enunciado`,
`explicacao` e `revisto`.

| `tipo` | Campos próprios | Exemplo |
|---|---|---|
| `mapa` | `alvo`: id da província a tocar no mapa | `"alvo": "sofala"` |
| `pares` | `pares`: lista de pares `[a, b]` a ligar | `"pares": [["Beira", "Sofala"], ["Pemba", "Cabo Delgado"]]` |
| `bandeira` | `opcoes`: códigos ISO 3166-1 alfa-2; `correta`: índice | `"opcoes": ["MZ", "TZ", "ZA", "MW"], "correta": 0` |
| `ordem` | `itens`: os itens já na ordem certa (a app baralha-os) | `"itens": ["1498", "1895", "1975"]` |
| `audio` | `ficheiro`: som em `assets/audio/`; `opcoes`; `correta` | `"ficheiro": "timbila.mp3", "opcoes": […], "correta": 2` |
