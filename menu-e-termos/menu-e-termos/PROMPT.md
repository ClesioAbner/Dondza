# Dondza: menu flutuante, termos e agradecimentos

Vais mudar três coisas numa app Flutter que já existe: o menu de baixo, as páginas de "Privacidade e termos" e a página nova de agradecimentos. **Não mexas em mais nada.** Este pacote substitui as secções 7 (Menu) e 8.2 (Privacidade e termos) do pacote `fluxo`. Nas imagens desse pacote, ignora o menu antigo.

## Antes de escrever código

1. Vê `ecras/0-menu.jpg`, `ecras/0-termos.jpg` e `video/menu-a-mexer.mp4`.
2. Procura o menu actual, os ecrãs que o usam, as páginas legais e as cores do tema. Diz-me que ficheiros vais mudar.
3. Segue os padrões do projecto. Nenhum pacote novo sem o meu ok, excepto `flutter_svg`, se ainda não existir.
4. Se faltar alguma coisa ou houver uma contradição, pergunta.

## 1. Menu flutuante

Um só widget, `DondzaMenu`, por cima do conteúdo. Apaga o menu antigo e os ícones que deixarem de ser usados.

**Barra:** quatro separadores, por esta ordem: Início, Estudar, Progresso, Perfil. **À parte, à direita:** o botão redondo Jogar. Para a app continuam a ser cinco separadores; o Jogar é o último.

| Medida (ecrã de 393) | Valor |
|---|---|
| Margem dos lados | 16 |
| Distância ao fundo do ecrã | 24; se a área segura for maior do que 20, área segura + 4 |
| Barra | altura 66, raio 33, espaço interior 6 |
| Botão Jogar | 66 × 66, a 10 da barra |
| Fundo do separador activo | altura 54, raio 27, da largura do separador |
| Ícone | 25; nome por baixo, a 2 |
| Nome | 11,5, peso 600; activo 700 |
| Largura máxima do conjunto | 480, ao centro (tablet e ecrã deitado) |

| Cor | Claro | Escuro |
|---|---|---|
| Barra | `#FFFFFF` | `#1F2F26` |
| Contorno, 1 | `#E1E8E1` | `#33463B` |
| Separador activo, fundo | `#E1EFE5` | `#33503F` |
| Separador activo, ícone e nome | `#245C3F` | `#CFEBD8` |
| Outros separadores | `#4F5B53` | `#B4C2B8` |
| Botão Jogar | `#245C3F`, branco | `#33704F`, branco |
| Sombra | `#1F2A22` a 18%: 0 12 28 e 0 2 6 | preto a 40% |

- **Ícones:** `imagens/menu/`. O activo é o `_activo.svg`. O Perfil usa o `Avatar` da pessoa, com 25. Para o botão usa `jogar_botao.svg` e `jogar_botao_activo.svg`.
- **Jogar aberto:** nenhum separador da barra fica activo. O botão ganha um anel: 3 da cor do fundo da página e, por fora, 2,5 do verde do botão. No escuro, o botão activo é `#A9D9B9` com ícone e nome `#12201A`; pinta os dois SVG com essas cores.
- **O conteúdo passa por trás.** Um degradê com a cor do fundo da página, de 112 de altura, vai de transparente a opaco por baixo do menu. Não recebe toques. **Sem efeito de vidro nem `BackdropFilter`:** prende nos telemóveis fracos.
- **Espaço no fim das listas:** 66 + distância ao fundo + 24, num só sítio partilhado pelos cinco ecrãs. O último cartão tem de subir por completo acima do menu. No Progresso, "O Português está a pedir ajuda" passou a cartão (`3-progresso-ao-descer`): raio 24, fundo `#E1EFE5`, margem 20.

**Movimento**
- Trocar entre separadores da barra: o fundo activo desliza em 280 ms (`easeOutCubic`) e os ícones trocam ao mesmo tempo.
- Ir para o Jogar: o fundo activo encolhe para 0,7 e desaparece enquanto o anel cresce, em 280 ms. Ao voltar, o contrário.
- Ao tocar: o separador encolhe para 0,93 em 80 ms e volta em 160 ms.
- A página troca logo, sem deslizar. Com as animações do telemóvel desligadas, tudo muda sem movimento.

**Comportamento**
- Cada separador guarda o seu estado e a posição da lista. Tocar no separador já aberto volta ao topo.
- O menu só aparece nos cinco ecrãs principais. **Não aparece** no quiz, na batalha, na sala, na sessão de estudo, na Volta ao mundo, em Definições nem nestas páginas legais. Esconde-se com o teclado aberto.
- Voltar do Android, noutro separador: vai para o Início. No Início: sai da app.
- Abaixo de 340 de largura, o nome passa a 10,5. A letra do telemóvel faz crescer os nomes até 1,2 vezes, não mais.
- Leitor de ecrã: cada um diz o nome, "separador" e se está activo. Ordem: Início, Estudar, Progresso, Perfil, Jogar.
- `RepaintBoundary` à volta do menu.

## 2. Privacidade e termos

**`1-privacidade-e-termos`** abre em Definições. Quatro cartões de 150 de altura e raio 24, com o Dondo no canto; os dados da pessoa; "Khanimambo" e "Créditos"; a versão verdadeira da app. As quatro acções em "Os teus dados" continuam a fazer o que já fazem.

| Texto (`id`) | Cor da capa | Letra | Dondo |
|---|---|---|---|
| `privacidade` | `#245C3F` | branca | `dondo3d_pensa.png` |
| `termos` | `#D3E8D8`; escuro `#2C4437` | `#1F2A22`; escuro `#EDF4EF` | `dondo3d_le.png` |
| `regras-da-comunidade` | `#C94B0A` | branca | `dondo3d_festa.png` |
| `encarregados` | `#1F2A22`; escuro `#1E2A23` | branca | `dondo3d_boa.png` |

**Um só ecrã para os quatro textos**, com o que está em `legal/textos.json`:
- **Topo (`2-politica-capa`):** a capa, "O que mais importa" (`importa`) e o índice (`pontos`). Tocar num ponto desce até lá em 300 ms.
- **A ler (`3-politica-a-ler`):** é a mesma página, mais abaixo. Quando a capa sai do ecrã, o título passa para o topo. A linha laranja de 3 mostra quanto já se leu.
- **Cada ponto:** número em 84/800 verde, título em 29/800 e os blocos.

| Bloco | Como fica |
|---|---|
| `p` | texto de 16,5 com linhas de 25 |
| `forte` | 20/700, com marcador |
| `linhas` | duas colunas: nome a negrito (114) e explicação, com uma linha fina entre elas |
| `lista` | uma frase por linha, com uma linha fina entre elas |

- **Marcador:** um traço de caneta por trás da metade de baixo das letras, linha a linha: `#FBD3B4`, no escuro `#8A4A1E`. Nunca uma caixa. Em `importa`, vai a marcador o que está entre `*asteriscos*`.
- Os textos podem trazer `<a href>` e `<br>`. Links para outro `.html` desta pasta abrem dentro da app; `apagar-conta.html` abre o ecrã de apagar a conta; os outros abrem no navegador.
- Os textos vão dentro da app, para se lerem sem internet. O leitor de ecrã lê os títulos como títulos.
- **Créditos** abre a lista de `legal/creditos.html` neste mesmo estilo, com a capa `#D3E8D8` e sem Dondo.
- Ao criar conta, "Termos" e "Política de privacidade" abrem este ecrã, e o que a pessoa já escreveu não se perde.

**Espaços por preencher:** `[[ASSIM]]` no JSON e `<mark>` no HTML. Sou eu que os preencho. Em desenvolvimento, mostra-os com fundo `#FCE6D8` e letra `#1F2A22`. **Faz um teste que falhe a versão de produção se ainda houver `[[` em `textos.json`, `<mark>` nas páginas ou `[` nos agradecimentos.** Não inventes nomes, moradas nem prazos.

**Na internet:** as seis páginas de `legal/*.html`, com a pasta `img/`, são para pôr num endereço meu. Não precisam de mais nada. Se mudares um texto no JSON, muda também na página, e o contrário: têm de dizer o mesmo.

## 3. Agradecimentos ("Khanimambo")

`7-agradecimentos`. Abre em "Privacidade e termos". Capa `#C94B0A` com `dondo3d_ola.png`.

- Lê `dados/agradecimentos.json`: `grupos`, cada um com `nome` e `pessoas` (`nome` e `texto`). **Um grupo sem pessoas não aparece.** No fim da lista, `fim`, a negrito.
- Nome em 18/700, texto em 15,5 com linhas de 22, linha fina entre pessoas do mesmo grupo.
- Os nomes entre `[ ]` nas imagens são só exemplos. Sou eu que mando os verdadeiros.

## Ordem e testes

Um commit por parte: menu, termos, agradecimentos. No fim de cada uma, mostra-me os ecrãs no claro e no escuro.

- **Menu:** 320, 360, 393 e 480 de largura; ecrã deitado; navegação por gestos e por três botões; letra a 200%; teclado aberto; trocar depressa entre os cinco; ir ao Jogar e voltar; o último cartão de cada lista acima do menu; sem quebras de fluidez ao deslizar num Android fraco, em modo `profile`.
- **Termos:** os quatro textos sem internet; o índice leva ao ponto certo; links de dentro e de fora; letra a 200%; tema escuro; marcador em duas linhas.
- **Agradecimentos:** só com um grupo, com um nome comprido e com 40 pessoas.
