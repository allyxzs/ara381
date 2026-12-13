# ARA 381 — Teoria dos grafos aleatórios em BQN

![logo](assets/logo.svg)

**Estrelas ligadas ao acaso**

![demo](assets/demo.gif)

Um agente de teoria dos grafos aleatórios escrito em **BQN** (CBQN,
sem bibliotecas — só a linguagem e o `•math` do interpretador). Ele
sorteia grafos de verdade, com um RNG determinístico próprio escrito
em BQN, e mede o que a teoria prevê: limiares de conexão, a transição
de fase da componente gigante, graus que viram Poisson, triângulos,
o critério de Molloy–Reed, hubs livres de escala e o pequeno mundo
de Watts–Strogatz.

A identidade visual é a de um **atlas celeste antigo**: lâmina
azul-marinho com moldura dourada dupla, estrelas de fundo e
constelações — que são, literalmente, os grafos aleatórios do
programa, desenhados pelo próprio núcleo.

![print](assets/print.png)

## O que ele calcula

| Pergunta | Resposta do ARA 381 |
|---|---|
| Quando o grafo conecta? | Em p = ln n/n. Para n=100, p=0,046052: a simulação (semente 381) dá 228 arestas (esperado 228,0), grafo conexo, distância média 3,15 e diâmetro 7. |
| E a componente gigante? | Nasce em c = np = 1. Com n=400: maior componente de 10 (c=0,5), 59 (c=1, janela crítica ~n^(2/3)=54,3), 316 (c=2; teoria S=79,7%), 378 (c=3) e 396 (c=5). |
| Qual é a distribuição de graus? | Binomial(n−1,p) → Poisson(λ). Em G(300; 0,01): média 2,89, variância 2,61, 13 isolados (esperado 14,9); P(k=2)=P(k=3)=0,224042 para λ=3. |
| Quantos triângulos? | E[T] = C(n,3)p³ e clustering ≈ p. G(80; 0,05): 10 triângulos (esperado 10,3), clustering 0,049. |
| Graus prescritos têm gigante? | Critério de Molloy–Reed κ=⟨k²⟩/⟨k⟩>2. Sequência com κ=3,27: gigante teórica 93,8%, simulada 189/200. Com κ=1,40: maior componente de só 7/200. |
| E os hubs? | Barabási–Albert N=2.000, m=2: 49,5% dos vértices com grau 2 (teoria 50,0%), mas hub máximo de grau 149; P(k)∝k^(−3), inclinação da CCDF −2,01 (teoria −2). |
| O mundo é pequeno? | Watts–Strogatz n=120, k=4: religar 10% das arestas derruba a distância média de 15,38 para 5,12 mantendo 72,7% do clustering (0,500 → 0,363). |

![gráfico](assets/grafico.svg)

## Como rodar

Pré-requisito: **CBQN**, a implementação de BQN em C, compilada do
fonte com o gcc do sistema (não há pacote no Ubuntu):

```sh
git clone --depth 1 https://github.com/dzaima/CBQN
cd CBQN && git submodule update --init --depth 1
make CC=gcc FFI=0 REPLXX=0        # ~2-3 min; gera ./BQN
mkdir -p ~/cbqn-ara381 && cp BQN ~/cbqn-ara381/
```

O lançador `bin/ara381` procura o interpretador em `$BQN`,
`~/cbqn-ara381/BQN` ou no `PATH` (`bqn`/`BQN`).

```sh
chmod +x bin/ara381
./bin/ara381 demo        # panorama dos sete temas
make test                # 82 verificações
make serve               # página-atlas em http://127.0.0.1:3810/
```

Linguagem principal: BQN.

## Comandos

```text
$ ./bin/ara381 --version
ARA 381 1.0.0
```

```text
$ ./bin/ara381 demo
ARA 381 — Teoria dos grafos aleatórios em BQN
Estrelas ligadas ao acaso

[1] Erdős–Rényi: o limiar de conexão é p = ln n/n
    n=100: p=0,046052 · esperado 228,0 arestas · simulação: 228, conexo
    distância média 3,15 · diâmetro 7 · triângulos 13 (esperado 15,8)

[2] Componente gigante: a transição acontece em c = np = 1
    c=0,5: maior 10/400 · c=1: 59/400 · c=2: 316/400 (teoria 79,7%)
    c=3: 378/400 (94,5%) · c=5: 396/400 (99,0%)

[3] Os graus viram Poisson
    G(300; 0,01): média 2,89 · variância 2,61 · isolados 13 (esperado 14,9)
    P(k=2) = P(k=3) = 0,224042 para λ=3

[4] Triângulos e clustering
    G(80; 0,05): 10 triângulos (esperado 10,3) · clustering 0,049 ≈ p

[5] Modelo de configuração: Molloy–Reed κ = ⟨k²⟩/⟨k⟩
    κ=3,27 > 2: gigante de 189/200 · κ=1,40 < 2: maior de só 7/200

[6] Barabási–Albert: livre de escala
    N=2.000, m=2: grau máximo 149 · 49,5% com grau 2 (teoria 50,0%)
    P(k) ∝ k^−3 · inclinação da CCDF −2,01 (teoria −2)

[7] Pequeno mundo de Watts–Strogatz (n=120, k=4)
    p=0: C=0,500 L=15,38 · p=0,1: C=0,363 L=5,12 · p=1: C=0,017 L=3,60
    religar 10% derruba L a 1/3 e mantém 72,7% do clustering

Tudo calculado em BQN, com RNG determinístico próprio (semente 381).
```

Outros comandos: `erdos`, `gigante`, `graus`, `triangulos`,
`configuracao`, `barabasi`, `mundo`, `grafico` (SVG no stdout),
`logo` (SVG no stdout), `pagina` (HTML no stdout),
`api <nome> [parâmetro]` (JSON) e `ajuda`.

```text
$ ./bin/ara381 gigante
A componente gigante e a transição de fase

Em G(n, c/n), a fração S da maior componente resolve S = 1 − e^(−cS).
Se c ≤ 1, só S=0: componentes de tamanho O(ln n). Se c > 1, nasce
uma gigante com fração positiva dos vértices — transição de fase.

  c       S teoria   arestas     maior   fração    2ª maior   componentes
     0,5         0,0%        97        10       2,5%        9         303
     0,8         0,0%       147        12       3,0%       12         253
     1,0         0,0%       201        59      14,8%       35         200
     1,5        58,3%       297       206      51,5%       26         114
     2,0        79,7%       407       316      79,0%        6          64
     3,0        94,0%       599       378      94,5%        2          20
     5,0        99,3%       999       396      99,0%        2           4
```

```text
$ ./bin/ara381 barabasi
Barabási–Albert: crescimento com ligação preferencial

Cada vértice novo liga a m=2 existentes com probabilidade
proporcional ao grau: quem já é hub atrai mais. O resultado é
livre de escala: P(k) = 2m(m+1)/(k(k+1)(k+2)) ∝ k^(−3),
sem grau típico — a variância diverge com N.

Simulação N=2.000, m=2, semente 381: 3.997 arestas,
grau médio 4,00 (→ 2m = 4), máximo 149, cinco maiores 149 121 72 51 46.

  k     observado   fração      teoria
     2         989       49,5%       50,0%
     3         418       20,9%       20,0%
     4         191        9,6%       10,0%
     5         106        5,3%        5,7%
     6          71        3,6%        3,6%
     7          49        2,5%        2,4%
     8          33        1,7%        1,7%
     9          22        1,1%        1,2%
    10          18        0,9%        0,9%
```

## Como o núcleo funciona

`src/GrafosAleatorios.bqn` é o núcleo (217 linhas) e `src/Main.bqn`
a CLI, a formatação pt-BR, o gráfico, o logo, a página e a API.
Um grafo é o par ⟨n, arestas⟩, arestas uma lista de pares ⟨i,j⟩ —
o formato que BQN manipula melhor: matrizes de adjacência por
produto externo (`(↕n)<⌜↕n`), listas de vizinhos por agrupamento
(`⊔`), histogramas por igualdade externa (`=⌜`) e BFS por expansão
de fronteira com únicos (`⍷`).

A aleatoriedade é um LCG próprio (Numerical Recipes:
s ← 1664525s + 1013904223 mod 2³²), iterado com o **scan** (`` ` ``)
do BQN — cada passo é exato em double porque o produto máximo é
menor que 2⁵³. Mesma semente, mesmo céu: a demo é idêntica em
qualquer máquina, e todas as âncoras dos testes foram conferidas
antes em Python com o mesmo LCG e os mesmos algoritmos.

## Web e API

`make serve` sobe um despachante mínimo em Python (só stdlib,
`src/servidor.py`) escutando **só em 127.0.0.1:3810**. Toda a conta,
a página HTML e o JSON são gerados pelo núcleo BQN; o Python só
recebe a requisição e chama `bin/ara381 pagina|api ...`.

| Rota | Resposta |
|---|---|
| `GET /` | página-atlas (HTML gerado pelo núcleo) |
| `GET /api/resumo` | projeto, tema, linguagem, slogan, porta |
| `GET /api/erdos?n=100` | limiares 1/n e ln n/n, esperados e simulação (n≤400) |
| `GET /api/gigante?c=2` | S(c) teórica e simulação n=400 |
| `GET /api/graus` | histograma de graus de G(300; 0,01) |
| `GET /api/triangulos` | triângulos e clustering em G(80;p) |
| `GET /api/configuracao` | κ, gigante teórica e simulada dos dois regimes |
| `GET /api/barabasi` | hubs, fração de grau 2, inclinação da CCDF |
| `GET /api/mundo` | C, L e diâmetro de Watts–Strogatz por p |

Parâmetro inválido → **400**; rota desconhecida → **404**; método
diferente de GET → **405**.

```text
$ curl -s 'http://127.0.0.1:3810/api/gigante?c=2'
{"c":2.000000,"s_teoria":0.796812,"simulacao_n400":{"arestas":443,"maior":354,"fracao":0.885000,"componentes":41}}
```

## Testes

```sh
make test
# 82/82 testes passaram
```

São 82 verificações em `tests/testes.sh` sobre a saída real do
núcleo: âncoras numéricas de cada modelo, determinismo da demo,
`grafico.svg` e `logo.svg` byte a byte iguais aos gerados pelo
núcleo, JSON da API e códigos de saída de erro. As âncoras foram
conferidas em Python antes de serem fixadas nos testes.

## Estrutura

```text
ara381/
├── bin/ara381                 lançador (acha o CBQN)
├── src/
│   ├── GrafosAleatorios.bqn   núcleo matemático + RNG
│   ├── Main.bqn               CLI, demo, gráfico, página e API
│   └── servidor.py            despachante HTTP mínimo (só 127.0.0.1)
├── tests/testes.sh            82 verificações
├── tools/make_gifs.py         demo.gif/print.png a partir da demo real
├── assets/                    logo.svg, grafico.svg, demo.gif, print.png
├── Makefile                   build / test / demo / grafico / logo / serve
└── .github/workflows/ci.yml   compila o CBQN do fonte e testa
```

## Ressalvas honestas

- **CBQN do fonte**: não há pacote BQN no Ubuntu; o CI compila o
  CBQN com gcc (`FFI=0 REPLXX=0`, sem libffi nem edição de linha —
  nada disso é usado) em ~2–3 minutos. Localmente, o binário fica
  em `~/cbqn-ara381/BQN`, fora do sistema.
- **Simulações são uma realização**: cada número simulado é um
  sorteio com semente fixa declarada, não uma média sobre muitas
  realizações. Onde a variância é grande (triângulos em p=0,1:
  59 observados contra 82,2 esperados), o texto diz isso.
- **Modelo de configuração** permite laços e multiarestas (2 e 1
  na sequência supercrítica); eles somem quando n→∞ e são
  reportados, não escondidos.
- **Ajuste da CCDF** é mínimos quadrados em log-log para k=2..30;
  é uma estimativa de expoente, não um estimador de máxima
  verossimilhança.
- O servidor é um despachante de demonstração para localhost, sem
  autenticação nem TLS — não exponha a porta.

## Licença

MIT. Projeto de [allyxzs](https://github.com/allyxzs), da família ARA
de agentes matemáticos.
