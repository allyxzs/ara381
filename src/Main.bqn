# Main.bqn — CLI, demo, gráfico, página e API do ARA 381.
# Todo o cálculo vive em GrafosAleatorios.bqn; aqui só formatamos
# (pt-BR, vírgula decimal) e desenhamos a lâmina do atlas celeste.
g ← •Import "GrafosAleatorios.bqn"

# --- formatação -------------------------------------------------------
JuntaCom ← {sep 𝕊 lista: ¯1↓∾lista∾¨<sep}
Junta ← {(@+10) JuntaCom 𝕩}
Imprime ← {•Out Junta 𝕩}
AgruparTxt ← {s←𝕩 ⋄ 3≥≠s? s; s←𝕩 ⋄ (AgruparTxt (¯3)↓s)∾"."∾(¯3)↑s}
Agrupar ← {AgruparTxt •Repr 𝕩}
# casas Fmt x: decimal pt-BR com agrupamento de milhares
Fmt ← {d 𝕊 x:
  sinal ← (x<0)⊑⟨"","−"⟩
  pot ← 10⋆d
  esc ← ⌊0.5+(|x)×pot
  inteiro ← ⌊esc÷pot
  frac ← esc-inteiro×pot
  fracTxt ← (d=0)⊑⟨","∾(-d)↑(d⥊"0")∾•Repr frac,""⟩
  sinal∾(Agrupar inteiro)∾fracTxt
}
# casas Json x: decimal com ponto, sem agrupamento (JSON e SVG)
Json ← {d 𝕊 x:
  sinal ← (x<0)⊑⟨"","-"⟩
  pot ← 10⋆d
  esc ← ⌊0.5+(|x)×pot
  inteiro ← ⌊esc÷pot
  frac ← esc-inteiro×pot
  fracTxt ← (d=0)⊑⟨"."∾(-d)↑(d⥊"0")∾•Repr frac,""⟩
  sinal∾(•Repr inteiro)∾fracTxt
}
Pct ← {(1 Fmt 100×𝕩)∾"%"}
PadD ← {larg 𝕊 txt: txt∾(0⌈larg-≠txt)⥊" "}
PadE ← {larg 𝕊 txt: ((0⌈larg-≠txt)⥊" ")∾txt}

# --- dados compartilhados ---------------------------------------------
# Linhas da transição do gigante: ⟨c, arestas, maior, segunda, ncomp⟩
DadosGigante ← {𝕩:
  cs ← ⟨0.5,0.8,1,1.5,2,3,5⟩
  {c‿idx:
    e ← g.Gnp 400‿(c÷400)‿(3810+idx)
    comps ← g.Componentes 400‿e
    ⟨c,≠e,⊑comps,1⊑comps,≠comps⟩
  }¨cs⋈¨↕≠cs
}
# Linhas Watts–Strogatz: ⟨p, religadas, C, L, diâmetro, maior⟩
DadosMundo ← {𝕩:
  ps ← ⟨0,0.01,0.05,0.1,0.5,1⟩
  {p‿idx:
    r ← g.WattsStrogatz 120‿2‿p‿(381+idx)
    e ← ⊑r
    cam ← g.CaminhosMaior 120‿e
    ⟨p,1⊑r,g.ClusteringMedio 120‿e,⊑cam,1⊑cam,2⊑cam⟩
  }¨ps⋈¨↕≠ps
}
DadosBA ← {𝕩: g.Barabasi 2000‿2‿381}
# Inclinação do ajuste log-log (mínimos quadrados)
Ajuste ← {xs‿ys:
  mx ← g.Media xs ⋄ my ← g.Media ys
  (+´(xs-mx)×ys-my)÷+´(xs-mx)⋆2
}
# Fração gigante teórica do modelo de configuração (funções geradoras)
ConfigTeoria ← {graus←𝕩 ⋄ n←≠graus ⋄ mk←g.Media graus
  Passo ← {i 𝕊 u: ((+´graus×u⋆graus-1)÷n)÷mk}
  u ← ⊑0.5 Passo´ ↕300
  1-(+´u⋆graus)÷n
}

# --- demo ---------------------------------------------------------------
Demo ← {𝕩:
  pc ← (⋆⁼100)÷100
  e100 ← g.Gnp 100‿pc‿381
  cam100 ← g.Caminhos 100‿e100
  gig ← DadosGigante@
  MaiorEm ← {c←𝕩 ⋄ ⊑2⊑¨(c=⊑¨gig)/gig}
  e300 ← g.Gnp 300‿0.01‿381
  d300 ← g.Graus 300‿e300
  e80 ← g.Gnp 80‿0.05‿381
  super ← (60⥊1)∾(60⥊2)∾(40⥊3)∾(25⥊4)∾(15⥊6)
  sub ← (150⥊1)∾(50⥊2)
  cfgS ← g.Configuracao super‿381
  cfgSub ← g.Configuracao sub‿381
  ba ← DadosBA@
  grausBA ← ⊑ba
  ks ← 2+↕29
  ccdf ← {(+´grausBA≥𝕩)÷2000}¨ks
  inclinacao ← Ajuste ⟨⋆⁼ks,⋆⁼ccdf⟩
  mundo ← DadosMundo@
  LinhaMundo ← {p←𝕩 ⋄ ⊑(p=⊑¨mundo)/mundo}
  m0 ← LinhaMundo 0 ⋄ m01 ← LinhaMundo 0.1 ⋄ m1 ← LinhaMundo 1
  Imprime ⟨
    "ARA 381 — Teoria dos grafos aleatórios em BQN"
    "Estrelas ligadas ao acaso"
    ""
    "[1] Erdős–Rényi: o limiar de conexão é p = ln n/n"
    "    n=100: p="∾(6 Fmt pc)∾" · esperado "∾(1 Fmt 4950×pc)∾" arestas · simulação: "∾(•Repr ≠e100)∾", conexo"
    "    distância média "∾(2 Fmt ⊑cam100)∾" · diâmetro "∾(•Repr 1⊑cam100)∾" · triângulos "∾(•Repr g.Triangulos 100‿e100)∾" (esperado "∾(1 Fmt 161700×pc⋆3)∾")"
    ""
    "[2] Componente gigante: a transição acontece em c = np = 1"
    "    c=0,5: maior "∾(•Repr MaiorEm 0.5)∾"/400 · c=1: "∾(•Repr MaiorEm 1)∾"/400 · c=2: "∾(•Repr MaiorEm 2)∾"/400 (teoria "∾(Pct g.GiganteTeoria 2)∾")"
    "    c=3: "∾(•Repr MaiorEm 3)∾"/400 ("∾(Pct (MaiorEm 3)÷400)∾") · c=5: "∾(•Repr MaiorEm 5)∾"/400 ("∾(Pct (MaiorEm 5)÷400)∾")"
    ""
    "[3] Os graus viram Poisson"
    "    G(300; 0,01): média "∾(2 Fmt g.Media d300)∾" · variância "∾(2 Fmt g.Variancia d300)∾" · isolados "∾(•Repr +´d300=0)∾" (esperado "∾(1 Fmt 300×⋆-3)∾")"
    "    P(k=2) = P(k=3) = "∾(6 Fmt g.Poisson 3‿2)∾" para λ=3"
    ""
    "[4] Triângulos e clustering"
    "    G(80; 0,05): "∾(•Repr g.Triangulos 80‿e80)∾" triângulos (esperado "∾(1 Fmt 82160×0.05⋆3)∾") · clustering "∾(3 Fmt g.ClusteringMedio 80‿e80)∾" ≈ p"
    ""
    "[5] Modelo de configuração: Molloy–Reed κ = ⟨k²⟩/⟨k⟩"
    "    κ=3,27 > 2: gigante de "∾(•Repr 2⊑cfgS)∾"/200 · κ=1,40 < 2: maior de só "∾(•Repr 2⊑cfgSub)∾"/200"
    ""
    "[6] Barabási–Albert: livre de escala"
    "    N=2.000, m=2: grau máximo "∾(•Repr ⌈´grausBA)∾" · "∾(Pct (+´grausBA=2)÷2000)∾" com grau 2 (teoria 50,0%)"
    "    P(k) ∝ k^−3 · inclinação da CCDF "∾(2 Fmt inclinacao)∾" (teoria −2)"
    ""
    "[7] Pequeno mundo de Watts–Strogatz (n=120, k=4)"
    "    p=0: C="∾(3 Fmt 2⊑m0)∾" L="∾(2 Fmt 3⊑m0)∾" · p=0,1: C="∾(3 Fmt 2⊑m01)∾" L="∾(2 Fmt 3⊑m01)∾" · p=1: C="∾(3 Fmt 2⊑m1)∾" L="∾(2 Fmt 3⊑m1)
    "    religar 10% derruba L a 1/3 e mantém "∾(Pct (2⊑m01)÷2⊑m0)∾" do clustering"
    ""
    "Tudo calculado em BQN, com RNG determinístico próprio (semente 381)."
  ⟩
}

# --- comandos -----------------------------------------------------------
Erdos ← {𝕩:
  ns ← ⟨50,100,500,1000⟩
  LinhasLimiar ← {n←𝕩 ⋄ pc←(⋆⁼n)÷n
    "  "∾(6 PadE •Repr n)∾(12 PadE 6 Fmt 1÷n)∾(12 PadE 6 Fmt pc)∾(13 PadE 1 Fmt ((n×n-1)÷2)×pc)∾(14 PadE 3 Fmt n×(1-pc)⋆n-1)
  }
  pc ← (⋆⁼100)÷100
  e100 ← g.Gnp 100‿pc‿381
  d100 ← g.Graus 100‿e100
  cam100 ← g.Caminhos 100‿e100
  e60m ← g.Gnm 60‿90‿381
  d60m ← g.Graus 60‿e60m
  e60p ← g.Gnp 60‿(90÷1770)‿382
  d60p ← g.Graus 60‿e60p
  Imprime ⟨
    "Erdős–Rényi: dois modelos e os limiares"
    ""
    "G(n,p): cada par vira aresta com probabilidade p."
    "G(n,m): exatamente m arestas, uniformes entre os C(n,2) pares."
    ""
    "Limiares: a gigante nasce em p = 1/n; a conexão, em p = ln n/n."
    "  n         1/n       ln n/n    E[arestas]   E[isolados]"
  ⟩∾(LinhasLimiar¨ns)∾⟨
    ""
    "Em p = ln n/n, E[isolados] → 1: é o último vértice sozinho que"
    "decide a conexão. Triângulos aparecem bem antes, em p ~ 1/n:"
    "com p=1/n e n=100, E[triângulos] = "∾(3 Fmt 161700×0.01⋆3)∾" (→ 1/6 quando n→∞)."
    ""
    "Simulação G(100; ln 100/100 = "∾(6 Fmt pc)∾"), semente 381:"
    "  arestas "∾(•Repr ≠e100)∾" (esperado "∾(1 Fmt 4950×pc)∾") · componentes "∾(•Repr ≠g.Componentes 100‿e100)∾" · isolados "∾(•Repr +´d100=0)
    "  grau máximo "∾(•Repr ⌈´d100)∾" · triângulos "∾(•Repr g.Triangulos 100‿e100)∾" (esperado "∾(1 Fmt 161700×pc⋆3)∾")"
    "  distância média "∾(2 Fmt ⊑cam100)∾" · diâmetro "∾(•Repr 1⊑cam100)
    ""
    "G(60,90) × G(60; p=90/1770 = "∾(6 Fmt 90÷1770)∾"):"
    "  G(n,m): 90 arestas exatas · grau médio "∾(2 Fmt g.Media d60m)∾" · variância "∾(2 Fmt g.Variancia d60m)
    "          maior componente "∾(•Repr ⊑g.Componentes 60‿e60m)∾" · isolados "∾(•Repr +´d60m=0)∾" · triângulos "∾(•Repr g.Triangulos 60‿e60m)
    "  G(n,p): "∾(•Repr ≠e60p)∾" arestas · grau médio "∾(2 Fmt g.Media d60p)∾" · variância "∾(2 Fmt g.Variancia d60p)
    "          maior componente "∾(•Repr ⊑g.Componentes 60‿e60p)∾" · triângulos "∾(•Repr g.Triangulos 60‿e60p)
    "Os modelos são intercambiáveis quando m ≈ p·C(n,2); G(n,m) fixa"
    "o total de arestas, G(n,p) deixa o total flutuar (binomial)."
  ⟩
}

Gigante ← {𝕩:
  gig ← DadosGigante@
  Linha ← {c‿arestas‿maior‿segunda‿ncomp:
    "  "∾(6 PadE 1 Fmt c)∾(13 PadE Pct g.GiganteTeoria c)∾(10 PadE •Repr arestas)∾(10 PadE •Repr maior)∾(11 PadE Pct maior÷400)∾(9 PadE •Repr segunda)∾(12 PadE •Repr ncomp)
  }
  Imprime ⟨
    "A componente gigante e a transição de fase"
    ""
    "Em G(n, c/n), a fração S da maior componente resolve S = 1 − e^(−cS)."
    "Se c ≤ 1, só S=0: componentes de tamanho O(ln n). Se c > 1, nasce"
    "uma gigante com fração positiva dos vértices — transição de fase."
    ""
    "  c       S teoria   arestas     maior   fração    2ª maior   componentes"
  ⟩∾(Linha¨gig)∾⟨
    ""
    "Simulação: n=400, sementes 3810..3816 (uma por c)."
    "Em c=1 (janela crítica), a maior componente tem ordem n^(2/3) = "∾(1 Fmt 400⋆2÷3)∾":"
    "observamos 59, com a segunda colada em 35 — nenhuma domina ainda."
    "Em c=2, a simulação ("∾(Pct 316÷400)∾") já encosta na teoria ("∾(Pct g.GiganteTeoria 2)∾")."
    "A distância típica dentro da gigante é ~ ln n/ln c; em c=3, n=400,"
    "isso dá "∾(2 Fmt (⋆⁼400)÷⋆⁼3)∾" saltos."
  ⟩
}

GrausCmd ← {𝕩:
  e ← g.Gnp 300‿0.01‿381
  d ← g.Graus 300‿e
  hist ← g.Histograma d‿9
  Linha ← {k←𝕩
    "  "∾(4 PadE •Repr k)∾(12 PadE •Repr k⊑hist)∾(14 PadE 1 Fmt 300×g.Poisson 3‿k)∾(14 PadE 6 Fmt g.Poisson 3‿k)∾(14 PadE 6 Fmt g.Binomial 299‿0.01‿k)
  }
  Imprime ⟨
    "Distribuição de graus: binomial que vira Poisson"
    ""
    "O grau de um vértice em G(n,p) é Binomial(n−1,p); com np → λ,"
    "vira Poisson(λ): P(k) = e^(−λ)λ^k/k!, média = variância = λ."
    ""
    "Simulação G(300; 0,01), semente 381: "∾(•Repr ≠e)∾" arestas,"
    "grau médio "∾(2 Fmt g.Media d)∾", variância "∾(2 Fmt g.Variancia d)∾", máximo "∾(•Repr ⌈´d)∾", isolados "∾(•Repr +´d=0)∾"."
    ""
    "  k     observado   esperado    Poisson(3)   Binomial(299;0,01)"
  ⟩∾(Linha¨↕10)∾⟨
    ""
    "Esperado = 300·Poisson(3). P(k=2) = P(k=3) = "∾(6 Fmt g.Poisson 3‿2)∾" porque λ=3"
    "é inteiro: P(k) = P(k−1) quando k = λ. Isolados esperados:"
    "300·e^(−3) = "∾(1 Fmt 300×⋆-3)∾" (observados "∾(•Repr +´d=0)∾")."
  ⟩
}

TriangulosCmd ← {𝕩:
  Linha ← {p←𝕩 ⋄ e←g.Gnp 80‿p‿381
    "  p="∾(2 Fmt p)∾"  arestas "∾(4 PadE •Repr ≠e)∾"  triângulos "∾(4 PadE •Repr g.Triangulos 80‿e)∾" (esperado "∾(6 PadE 1 Fmt 82160×p⋆3)∾")"∾"  clustering "∾(3 Fmt g.ClusteringMedio 80‿e)∾"  transitividade "∾(3 Fmt g.Transitividade 80‿e)
  }
  Imprime ⟨
    "Triângulos e clustering em Erdős–Rényi"
    ""
    "E[triângulos] = C(n,3)·p³: cada trio fecha com probabilidade p³."
    "O clustering (fração de pares de vizinhos ligados) é ≈ p, porque"
    "a aresta que fecha o triângulo existe com a mesma probabilidade p"
    "de qualquer outra — sem memória, sem geometria."
    ""
    "Simulações G(80;p), semente 381 (C(80,3) = 82.160):"
  ⟩∾(Linha¨0.05‿0.1)∾⟨
    ""
    "Em p=0,05 o clustering observado (0,049) cola em p; em p=0,1 os"
    "triângulos (59) ficam abaixo do esperado (82,2) — a variância da"
    "contagem é grande porque triângulos compartilham arestas."
    "É esse clustering ~p, que some quando p→0, que Watts–Strogatz e"
    "as redes reais não têm: nelas, vizinhos de vizinhos se conhecem."
  ⟩
}

ConfiguracaoCmd ← {𝕩:
  super ← (60⥊1)∾(60⥊2)∾(40⥊3)∾(25⥊4)∾(15⥊6)
  sub ← (150⥊1)∾(50⥊2)
  Bloco ← {nome‿graus:
    mk ← g.Media graus
    mk2 ← g.Media graus⋆2
    r ← g.Configuracao graus‿381
    ⟨
      nome
      "  ⟨k⟩ = "∾(2 Fmt mk)∾" · ⟨k²⟩ = "∾(2 Fmt mk2)∾" · κ = ⟨k²⟩/⟨k⟩ = "∾(2 Fmt mk2÷mk)∾((mk2÷mk)>2)⊑⟨" < 2 (subcrítico)"," > 2 (supercrítico)"⟩
      "  gigante teórica (funções geradoras): "∾(Pct ConfigTeoria graus)
      "  simulação (semente 381): maior componente "∾(•Repr 2⊑r)∾"/200 · componentes "∾(•Repr 3⊑r)
      "  laços "∾(•Repr ⊑r)∾" · multiarestas "∾(•Repr 1⊑r)∾" (o modelo permite; somem quando n→∞)"
    ⟩
  }
  Imprime ⟨
    "Modelo de configuração: graus prescritos, pareamento ao acaso"
    ""
    "Dada a sequência de graus, embaralham-se as pontas (stubs) e"
    "pareiam-se ao acaso. Critério de Molloy–Reed: há gigante se e"
    "só se κ = ⟨k²⟩/⟨k⟩ > 2 — quem chega por uma aresta precisa"
    "encontrar, em média, mais de uma saída nova."
    ""
  ⟩∾(Bloco "Supercrítica: 60×1, 60×2, 40×3, 25×4, 15×6 (n=200)"‿super)∾⟨""⟩∾(Bloco "Subcrítica: 150×1, 50×2 (n=200)"‿sub)∾⟨
    ""
    "Para graus Poisson(λ), κ = λ+1: o critério κ>2 vira λ>1, o mesmo"
    "limiar c=1 de Erdős–Rényi. Graus pesados (κ grande) têm gigante"
    "mesmo com ⟨k⟩ pequeno — é a porta das redes livres de escala."
  ⟩
}

BarabasiCmd ← {𝕩:
  ba ← DadosBA@
  graus ← ⊑ba ⋄ arestas ← 1⊑ba
  hist ← g.Histograma graus‿10
  Linha ← {k←𝕩
    "  "∾(4 PadE •Repr k)∾(12 PadE •Repr k⊑hist)∾(12 PadE Pct (k⊑hist)÷2000)∾(12 PadE Pct 12÷k×(k+1)×k+2)
  }
  ks ← 2+↕29
  ccdf ← {(+´graus≥𝕩)÷2000}¨ks
  inclinacao ← Ajuste ⟨⋆⁼ks,⋆⁼ccdf⟩
  cam ← g.CaminhosMaior 2000‿arestas
  Imprime ⟨
    "Barabási–Albert: crescimento com ligação preferencial"
    ""
    "Cada vértice novo liga a m=2 existentes com probabilidade"
    "proporcional ao grau: quem já é hub atrai mais. O resultado é"
    "livre de escala: P(k) = 2m(m+1)/(k(k+1)(k+2)) ∝ k^(−3),"
    "sem grau típico — a variância diverge com N."
    ""
    "Simulação N=2.000, m=2, semente 381: "∾(Agrupar ≠arestas)∾" arestas,"
    "grau médio "∾(2 Fmt g.Media graus)∾" (→ 2m = 4), máximo "∾(•Repr ⌈´graus)∾", cinco maiores "∾(" " JuntaCom •Repr¨5↑∨graus)∾"."
    ""
    "  k     observado   fração      teoria"
  ⟩∾(Linha¨2+↕9)∾⟨
    ""
    "Metade dos vértices fica no grau mínimo 2 ("∾(Pct (+´graus=2)÷2000)∾" observados,"
    "50,0% teóricos), mas o maior hub chega a "∾(•Repr ⌈´graus)∾" — ordem m·√N = "∾(1 Fmt 2×√2000)∾"."
    "Ajuste log-log da CCDF P(K≥k), k=2..30: inclinação "∾(2 Fmt inclinacao)∾" (teoria −2)."
    "Clustering médio "∾(3 Fmt g.ClusteringMedio 2000‿arestas)∾", transitividade "∾(3 Fmt g.Transitividade 2000‿arestas)∾", triângulos "∾(•Repr g.Triangulos 2000‿arestas)∾"."
    "Distância média "∾(2 Fmt ⊑cam)∾", diâmetro "∾(•Repr 1⊑cam)∾": os hubs encurtam o mundo"
    "ainda mais que em Erdős–Rényi (ln N/ln⟨k⟩ = "∾(2 Fmt (⋆⁼2000)÷⋆⁼4)∾")."
  ⟩
}

MundoCmd ← {𝕩:
  mundo ← DadosMundo@
  Linha ← {p‿relig‿c‿l‿diam‿maior:
    "  "∾(7 PadE 2 Fmt p)∾(11 PadE •Repr relig)∾(10 PadE 3 Fmt c)∾(13 PadE 3 Fmt 0.5×(1-p)⋆3)∾(10 PadE 2 Fmt l)∾(11 PadE •Repr diam)∾(9 PadE •Repr maior)
  }
  m0 ← ⊑mundo ⋄ m001 ← 1⊑mundo ⋄ m01 ← 3⊑mundo
  Imprime ⟨
    "Pequeno mundo de Watts–Strogatz"
    ""
    "Anel regular n=120, k=4 (2 vizinhos de cada lado): clustering"
    "alto C(0) = 3(k−2)/(4(k−1)) = 0,5, mas distância média longa."
    "Religar cada aresta com probabilidade p cria atalhos: L desaba"
    "muito antes de C — o mundo fica pequeno sem perder os bairros."
    ""
    "  p       religadas   C       C teoria    L       diâmetro   maior"
  ⟩∾(Linha¨mundo)∾⟨
    ""
    "Simulações com sementes 381..386 (uma por p); C teoria ≈ C(0)(1−p)³."
    "Com p=0,01 (2 arestas religadas): C/C(0) = "∾(3 Fmt (2⊑m001)÷2⊑m0)∾", L/L(0) = "∾(3 Fmt (3⊑m001)÷3⊑m0)∾"."
    "Com p=0,1: C/C(0) = "∾(3 Fmt (2⊑m01)÷2⊑m0)∾", L/L(0) = "∾(3 Fmt (3⊑m01)÷3⊑m0)∾" — clustering de bairro,"
    "distância de grafo aleatório. Em p=1, C = "∾(3 Fmt 2⊑5⊑mundo)∾" ≈ k/n, como em Erdős–Rényi."
  ⟩
}

Ajuda ← {𝕩:
  Imprime ⟨
    "ARA 381 — Teoria dos grafos aleatórios em BQN"
    "Estrelas ligadas ao acaso"
    ""
    "Uso: ./bin/ara381 <comando>"
    ""
    "  demo           panorama dos sete temas (padrão)"
    "  erdos          G(n,p), G(n,m) e os limiares ln n/n e 1/n"
    "  gigante        transição de fase da componente gigante"
    "  graus          distribuição de graus: binomial → Poisson"
    "  triangulos     triângulos esperados e clustering ≈ p"
    "  configuracao   modelo de configuração e Molloy–Reed"
    "  barabasi       Barabási–Albert livre de escala"
    "  mundo          pequeno mundo de Watts–Strogatz"
    "  grafico        SVG da transição e da lei de potência (stdout)"
    "  logo           SVG do logo (stdout)"
    "  pagina         página-atlas HTML (stdout)"
    "  api <nome> [parâmetro]   JSON: resumo erdos gigante graus"
    "                 triangulos configuracao barabasi mundo"
    "  ajuda          esta ajuda"
    "  --version      ARA 381 1.0.0"
    ""
    "Web: make serve → http://127.0.0.1:3810/ (só localhost)"
  ⟩
}

# --- gráfico e logo (SVG) ------------------------------------------------
Log10 ← {(⋆⁼𝕩)÷⋆⁼10}
# Constelação: grafo G(n,p) com posições uniformes numa caixa.
Constelacao ← {n‿p‿seed‿x0‿y0‿larg‿alt:
  e ← g.Gnp n‿p‿seed
  u ← g.Rand (seed+396)‿(2×n)
  pos ← {i←𝕩 ⋄ ⟨x0+larg×(2×i)⊑u, y0+alt×(1+2×i)⊑u⟩}¨↕n
  graus ← g.Graus n‿e
  linhas ← {i‿j:
    a ← i⊑pos ⋄ b ← j⊑pos
    "<line x1="""∾(1 Json ⊑a)∾""" y1="""∾(1 Json 1⊑a)∾""" x2="""∾(1 Json ⊑b)∾""" y2="""∾(1 Json 1⊑b)∾""" stroke=""#c9a227"" stroke-opacity=""0.55"" stroke-width=""1""/>"
  }¨e
  estrelas ← {i←𝕩 ⋄ xy←i⊑pos ⋄ r←1.6+0.55×i⊑graus
    "<circle cx="""∾(1 Json ⊑xy)∾""" cy="""∾(1 Json 1⊑xy)∾""" r="""∾(1 Json r)∾""" fill=""#f3ead2""/>"
  }¨↕n
  linhas∾estrelas
}

Grafico ← {𝕩:
  gig ← DadosGigante@
  ba ← DadosBA@
  grausBA ← ⊑ba
  # painel esquerdo: S(c), c em [0,5], S em [0,1]
  X1 ← {70+64×𝕩}
  Y1 ← {370-290×𝕩}
  cs ← 0.05×↕101
  curva ← " " JuntaCom {c←𝕩 ⋄ (1 Json X1 c)∾","∾1 Json Y1 g.GiganteTeoria c}¨cs
  pontos1 ← {c‿arestas‿maior‿segunda‿ncomp:
    "<circle cx="""∾(1 Json X1 c)∾""" cy="""∾(1 Json Y1 maior÷400)∾""" r=""4"" fill=""#a33b2e""/>"
  }¨gig
  grade1 ← {s←𝕩
    "<line x1=""70"" y1="""∾(1 Json Y1 s)∾""" x2=""390"" y2="""∾(1 Json Y1 s)∾""" stroke=""#d8c9a3"" stroke-width=""1""/>"∾"<text x=""62"" y="""∾(1 Json 4+Y1 s)∾""" text-anchor=""end"" font-size=""12"" fill=""#1d2a4a"">"∾(2 Fmt s)∾"</text>"
  }¨0‿0.25‿0.5‿0.75‿1
  ticks1 ← {c←𝕩
    "<text x="""∾(1 Json X1 c)∾""" y=""390"" text-anchor=""middle"" font-size=""12"" fill=""#1d2a4a"">"∾(•Repr c)∾"</text>"
  }¨↕6
  # painel direito: P(k) log-log, k em [2,60], P em [0,0005; 0,6]
  X2 ← {480+300×((Log10 𝕩)-Log10 2)÷(Log10 60)-Log10 2}
  Y2 ← {370⌊370-290×((Log10 𝕩)-Log10 0.0005)÷(Log10 0.6)-Log10 0.0005}
  ksTeoria ← 2+↕26
  curva2 ← " " JuntaCom {k←𝕩 ⋄ (1 Json X2 k)∾","∾1 Json Y2 12÷k×(k+1)×k+2}¨ksTeoria
  hist ← g.Histograma grausBA‿60
  ksObs ← (0<2↓hist)/2+↕59
  pontos2 ← {k←𝕩
    "<circle cx="""∾(1 Json X2 k)∾""" cy="""∾(1 Json Y2 (k⊑hist)÷2000)∾""" r=""3"" fill=""#a33b2e"" fill-opacity=""0.8""/>"
  }¨ksObs
  grade2 ← {p←𝕩
    "<line x1=""480"" y1="""∾(1 Json Y2 p)∾""" x2=""780"" y2="""∾(1 Json Y2 p)∾""" stroke=""#d8c9a3"" stroke-width=""1""/>"∾"<text x=""472"" y="""∾(1 Json 4+Y2 p)∾""" text-anchor=""end"" font-size=""12"" fill=""#1d2a4a"">"∾(3 Fmt p)∾"</text>"
  }¨0.001‿0.01‿0.1‿0.5
  ticks2 ← {k←𝕩
    "<text x="""∾(1 Json X2 k)∾""" y=""390"" text-anchor=""middle"" font-size=""12"" fill=""#1d2a4a"">"∾(•Repr k)∾"</text>"
  }¨2‿5‿10‿20‿50
  Imprime ⟨
    "<svg xmlns=""http://www.w3.org/2000/svg"" width=""820"" height=""460"" viewBox=""0 0 820 460"">"
    "<rect x=""0"" y=""0"" width=""820"" height=""460"" fill=""#f3ead2""/>"
    "<rect x=""10"" y=""10"" width=""800"" height=""440"" fill=""none"" stroke=""#1d2a4a"" stroke-width=""2""/>"
    "<rect x=""16"" y=""16"" width=""788"" height=""428"" fill=""none"" stroke=""#c9a227"" stroke-width=""1""/>"
    "<text x=""410"" y=""42"" text-anchor=""middle"" font-family=""Georgia,serif"" font-size=""22"" fill=""#1d2a4a"">A transição do gigante e a lei de potência</text>"
    "<text x=""230"" y=""64"" text-anchor=""middle"" font-family=""Georgia,serif"" font-size=""15"" fill=""#1d2a4a"">S(c) em G(n, c/n), n=400</text>"
    "<text x=""630"" y=""64"" text-anchor=""middle"" font-family=""Georgia,serif"" font-size=""15"" fill=""#1d2a4a"">P(k) de Barabási–Albert (log–log)</text>"
  ⟩∾grade1∾ticks1∾⟨
    "<line x1="""∾(1 Json X1 1)∾""" y1=""80"" x2="""∾(1 Json X1 1)∾""" y2=""370"" stroke=""#a33b2e"" stroke-width=""1"" stroke-dasharray=""5 4""/>"
    "<text x="""∾(1 Json 6+X1 1)∾""" y=""96"" font-size=""12"" fill=""#a33b2e"">c = 1</text>"
    "<polyline points="""∾curva∾""" fill=""none"" stroke=""#1d2a4a"" stroke-width=""2""/>"
  ⟩∾pontos1∾grade2∾ticks2∾⟨
    "<polyline points="""∾curva2∾""" fill=""none"" stroke=""#1d2a4a"" stroke-width=""2""/>"
  ⟩∾pontos2∾⟨
    "<text x=""230"" y=""414"" text-anchor=""middle"" font-size=""13"" fill=""#1d2a4a"">c = np · S = 1 - e^(-cS) · pontos: simulação</text>"
    "<text x=""630"" y=""414"" text-anchor=""middle"" font-size=""13"" fill=""#1d2a4a"">k · curva: 12/(k(k+1)(k+2)) · N=2.000, m=2</text>"
    "<text x=""410"" y=""438"" text-anchor=""middle"" font-family=""Georgia,serif"" font-size=""13"" font-style=""italic"" fill=""#6b5a2a"">ARA 381 · atlas dos grafos aleatórios · lâmina CCCLXXXI</text>"
    "</svg>"
  ⟩
}

Logo ← {𝕩:
  u ← g.Rand 999‿120
  fundo ← {i←𝕩
    "<circle cx="""∾(1 Json 820×(2×i)⊑u)∾""" cy="""∾(1 Json 300×(1+2×i)⊑u)∾""" r=""1"" fill=""#e8dcc0"" fill-opacity=""0.45""/>"
  }¨↕60
  Imprime ⟨
    "<svg xmlns=""http://www.w3.org/2000/svg"" width=""820"" height=""300"" viewBox=""0 0 820 300"">"
    "<rect x=""0"" y=""0"" width=""820"" height=""300"" fill=""#10182e""/>"
  ⟩∾fundo∾⟨
    "<rect x=""10"" y=""10"" width=""800"" height=""280"" fill=""none"" stroke=""#c9a227"" stroke-width=""2""/>"
    "<rect x=""16"" y=""16"" width=""788"" height=""268"" fill=""none"" stroke=""#c9a227"" stroke-width=""1"" stroke-opacity=""0.6""/>"
    "<circle cx=""185"" cy=""150"" r=""118"" fill=""none"" stroke=""#c9a227"" stroke-width=""1"" stroke-opacity=""0.7""/>"
    "<circle cx=""185"" cy=""150"" r=""88"" fill=""none"" stroke=""#c9a227"" stroke-width=""1"" stroke-opacity=""0.35""/>"
  ⟩∾(Constelacao 20‿0.14‿381‿80‿55‿210‿190)∾⟨
    "<text x=""360"" y=""108"" font-family=""Georgia,serif"" font-size=""54"" fill=""#f3ead2"">ARA 381</text>"
    "<text x=""362"" y=""146"" font-family=""Georgia,serif"" font-size=""21"" fill=""#c9a227"">Teoria dos grafos aleatórios em BQN</text>"
    "<text x=""362"" y=""184"" font-family=""Georgia,serif"" font-size=""20"" font-style=""italic"" fill=""#e8dcc0"">Estrelas ligadas ao acaso</text>"
    "<text x=""362"" y=""228"" font-family=""Georgia,serif"" font-size=""12"" letter-spacing=""3"" fill=""#9fb0d0"">ATLAS CELESTE · LÂMINA CCCLXXXI</text>"
    "</svg>"
  ⟩
}

# --- página-atlas ---------------------------------------------------------
Pagina ← {𝕩:
  pc ← (⋆⁼100)÷100
  e100 ← g.Gnp 100‿pc‿381
  cam100 ← g.Caminhos 100‿e100
  ba ← DadosBA@
  grausBA ← ⊑ba
  mundo ← DadosMundo@
  m01 ← 3⊑mundo
  Cartao ← {titulo‿valor‿nota:
    ⟨"<div class=""Cartao""><h3>"∾titulo∾"</h3><p class=""valor"">"∾valor∾"</p><p>"∾nota∾"</p></div>"⟩
  }
  cartoes ← ∾Cartao¨⟨
    ⟨"Limiar de conexão","p = ln n/n","n=100: p="∾(6 Fmt pc)∾", simulação conexa com "∾(•Repr ≠e100)∾" arestas e diâmetro "∾(•Repr 1⊑cam100)∾"."⟩
    ⟨"Componente gigante","S(2) = "∾(Pct g.GiganteTeoria 2),"Em c=np=2, 316 das 400 estrelas já formam uma só constelação."⟩
    ⟨"Graus Poisson","P(2) = P(3) = "∾(6 Fmt g.Poisson 3‿2),"Para λ=3, os graus 2 e 3 são igualmente prováveis."⟩
    ⟨"Livre de escala","hub de grau "∾(•Repr ⌈´grausBA),"Barabási–Albert N=2.000, m=2: "∾(Pct (+´grausBA=2)÷2000)∾" dos vértices têm grau 2."⟩
    ⟨"Pequeno mundo","C="∾(3 Fmt 2⊑m01)∾" · L="∾(2 Fmt 3⊑m01),"Watts–Strogatz com p=0,1: bairros densos, mundo curto."⟩
    ⟨"Molloy–Reed","κ > 2","O critério ⟨k²⟩/⟨k⟩ &gt; 2 decide se a gigante existe no modelo de configuração."⟩
  ⟩
  Imprime ⟨
    "<!DOCTYPE html>"
    "<html lang=""pt-BR""><head><meta charset=""utf-8"">"
    "<title>ARA 381 — Teoria dos grafos aleatórios em BQN</title>"
    "<style>"
    "body{background:#10182e;color:#e8dcc0;font-family:Georgia,'Times New Roman',serif;margin:0;padding:28px 16px}"
    ".lamina{max-width:860px;margin:0 auto;border:2px solid #c9a227;outline:1px solid #c9a227;outline-offset:5px;padding:30px 36px;background:#131d38}"
    "h1{font-size:40px;margin:0;color:#f3ead2;font-weight:normal}"
    "h2{font-size:19px;color:#c9a227;font-weight:normal;margin:26px 0 10px}"
    ".slogan{font-style:italic;font-size:19px;margin:6px 0 0}"
    ".placa{letter-spacing:3px;font-size:12px;color:#9fb0d0;margin:0 0 14px}"
    ".grade{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:14px}"
    ".Cartao{border:1px solid #c9a227;padding:14px 16px;background:#10182e}"
    ".Cartao h3{margin:0 0 6px;font-size:15px;color:#c9a227;font-weight:normal;letter-spacing:1px}"
    ".Cartao .valor{font-size:24px;color:#f3ead2;margin:0 0 6px}"
    ".Cartao p{margin:0;font-size:14px;line-height:1.45}"
    "table{border-collapse:collapse;width:100%;font-size:15px}"
    "th,td{border-bottom:1px solid #3a4a75;padding:6px 10px;text-align:right}"
    "th{color:#c9a227;font-weight:normal}td:first-child,th:first-child{text-align:left}"
    "code{font-family:'DejaVu Sans Mono',monospace;font-size:13px;color:#f3ead2}"
    "a{color:#c9a227}.rodape{font-size:13px;color:#9fb0d0;margin-top:26px}"
    "</style></head><body><div class=""lamina"">"
    "<p class=""placa"">ATLAS CELESTE · LÂMINA CCCLXXXI</p>"
    "<h1>ARA 381</h1>"
    "<p class=""slogan"">Estrelas ligadas ao acaso — teoria dos grafos aleatórios em BQN</p>"
    "<svg viewBox=""0 0 800 360"" width=""100%"" role=""img"" aria-label=""Constelação aleatória"">"
  ⟩∾(Constelacao 44‿0.085‿381‿30‿25‿740‿310)∾⟨
    "</svg>"
    "<h2>Cartas do céu aleatório</h2>"
    "<div class=""grade"">"
  ⟩∾cartoes∾⟨
    "</div>"
    "<h2>Limiares de Erdős–Rényi</h2>"
    "<table><tr><th>n</th><th>1/n (gigante)</th><th>ln n/n (conexão)</th><th>E[arestas]</th><th>E[isolados]</th></tr>"
  ⟩∾({n←𝕩 ⋄ pcn←(⋆⁼n)÷n
      "<tr><td>"∾(•Repr n)∾"</td><td>"∾(6 Fmt 1÷n)∾"</td><td>"∾(6 Fmt pcn)∾"</td><td>"∾(1 Fmt ((n×n-1)÷2)×pcn)∾"</td><td>"∾(3 Fmt n×(1-pcn)⋆n-1)∾"</td></tr>"
    }¨⟨50,100,500,1000⟩)∾⟨
    "</table>"
    "<h2>API</h2>"
    "<p><code>GET /api/resumo</code> · <code>/api/erdos?n=100</code> · <code>/api/gigante?c=2</code> · <code>/api/graus</code> · <code>/api/triangulos</code> · <code>/api/configuracao</code> · <code>/api/barabasi</code> · <code>/api/mundo</code></p>"
    "<p class=""rodape"">Núcleo em BQN (CBQN), RNG determinístico próprio com semente 381. Servidor local em 127.0.0.1:3810 — só localhost.</p>"
    "</div></body></html>"
  ⟩
}

# --- API JSON ---------------------------------------------------------------
Elemento ← {idx‿lista: idx<≠lista? idx⊑lista; idx‿lista: ""}
ErroApi ← {msg‿codigo:
  •Out "{""erro"":"""∾msg∾"""}"
  •Exit codigo
}
NumeroValido ← {txt←𝕩 ⋄ t←txt∾" "
  okChars ← ∧´txt∊"0123456789.-"
  digitos ← +´txt∊"0123456789"
  pontos ← +´txt='.'
  menos ← +´txt='-'
  okChars∧(digitos≥1)∧(pontos≤1)∧(menos≤1)∧(('-'≠⊑t)∨menos=1)∧('.'≠⊑t)∧('.'≠¯1⊑txt∾"0")
}
InteiroValido ← {txt←𝕩 ⋄ (0<≠txt)∧(≠txt)≤7∧∧´txt∊"0123456789"}

ApiResumo ← {𝕩:
  •Out "{""projeto"":""ARA 381"",""tema"":""teoria dos grafos aleatórios"",""linguagem"":""BQN"",""slogan"":""Estrelas ligadas ao acaso"",""porta"":3810,""versao"":""1.0.0""}"
}
ApiErdos ← {param←𝕩
  txt ← (0=≠param)⊑⟨param,"100"⟩
  (InteiroValido txt)◶⟨{𝕩: ErroApi "parâmetro n inválido"‿2},{𝕩}⟩@
  n ← •ParseFloat txt
  ((n≥10)∧n≤10000)◶⟨{𝕩: ErroApi "n fora do intervalo 10..10000"‿2},{𝕩}⟩@
  pc ← (⋆⁼n)÷n
  base ← "{""n"":"∾(•Repr n)∾",""p_gigante"":"∾(6 Json 1÷n)∾",""p_conexao"":"∾(6 Json pc)∾",""arestas_esperadas"":"∾(3 Json ((n×n-1)÷2)×pc)∾",""isolados_esperados"":"∾(6 Json n×(1-pc)⋆n-1)
  sim ← (n≤400)◶⟨{𝕩: "null"},{𝕩: e←g.Gnp n‿pc‿381 ⋄ d←g.Graus n‿e ⋄ cam←g.Caminhos n‿e
    "{""arestas"":"∾(•Repr ≠e)∾",""componentes"":"∾(•Repr ≠g.Componentes n‿e)∾",""isolados"":"∾(•Repr +´d=0)∾",""diametro"":"∾(•Repr 1⊑cam)∾",""distancia_media"":"∾(6 Json ⊑cam)∾"}"
  }⟩@
  •Out base∾",""simulacao"":"∾sim∾"}"
}
ApiGigante ← {param←𝕩
  txt ← (0=≠param)⊑⟨param,"2"⟩
  (NumeroValido txt)◶⟨{𝕩: ErroApi "parâmetro c inválido"‿2},{𝕩}⟩@
  c ← •ParseFloat txt
  ((c>0)∧c≤10)◶⟨{𝕩: ErroApi "c fora do intervalo (0,10]"‿2},{𝕩}⟩@
  e ← g.Gnp 400‿(c÷400)‿381
  comps ← g.Componentes 400‿e
  •Out "{""c"":"∾(6 Json c)∾",""s_teoria"":"∾(6 Json g.GiganteTeoria c)∾",""simulacao_n400"":{""arestas"":"∾(•Repr ≠e)∾",""maior"":"∾(•Repr ⊑comps)∾",""fracao"":"∾(6 Json (⊑comps)÷400)∾",""componentes"":"∾(•Repr ≠comps)∾"}}"
}
ApiGraus ← {𝕩:
  e ← g.Gnp 300‿0.01‿381
  d ← g.Graus 300‿e
  hist ← g.Histograma d‿9
  •Out "{""modelo"":""G(300;0.01)"",""arestas"":"∾(•Repr ≠e)∾",""grau_medio"":"∾(6 Json g.Media d)∾",""variancia"":"∾(6 Json g.Variancia d)∾",""maximo"":"∾(•Repr ⌈´d)∾",""isolados"":"∾(•Repr +´d=0)∾",""histograma"":["∾("," JuntaCom •Repr¨hist)∾"]"∾",""poisson_lambda3_k2"":"∾(6 Json g.Poisson 3‿2)∾"}"
}
ApiTriangulos ← {𝕩:
  Linha ← {p←𝕩 ⋄ e←g.Gnp 80‿p‿381
    "{""p"":"∾(6 Json p)∾",""arestas"":"∾(•Repr ≠e)∾",""triangulos"":"∾(•Repr g.Triangulos 80‿e)∾",""esperado"":"∾(3 Json 82160×p⋆3)∾",""clustering"":"∾(6 Json g.ClusteringMedio 80‿e)∾",""transitividade"":"∾(6 Json g.Transitividade 80‿e)∾"}"
  }
  •Out "{""modelo"":""G(80;p)"",""simulacoes"":["∾("," JuntaCom Linha¨0.05‿0.1)∾"]}"
}
ApiConfiguracao ← {𝕩:
  super ← (60⥊1)∾(60⥊2)∾(40⥊3)∾(25⥊4)∾(15⥊6)
  sub ← (150⥊1)∾(50⥊2)
  Obj ← {nome‿graus:
    mk ← g.Media graus ⋄ mk2 ← g.Media graus⋆2
    r ← g.Configuracao graus‿381
    """"∾nome∾""":{""kappa"":"∾(6 Json mk2÷mk)∾",""gigante_teoria"":"∾(6 Json ConfigTeoria graus)∾",""maior"":"∾(•Repr 2⊑r)∾",""componentes"":"∾(•Repr 3⊑r)∾",""lacos"":"∾(•Repr ⊑r)∾",""multiarestas"":"∾(•Repr 1⊑r)∾"}"
  }
  •Out "{"∾("," JuntaCom Obj¨⟨"supercritica"‿super,"subcritica"‿sub⟩)∾"}"
}
ApiBarabasi ← {𝕩:
  ba ← DadosBA@
  graus ← ⊑ba ⋄ arestas ← 1⊑ba
  ks ← 2+↕29
  ccdf ← {(+´graus≥𝕩)÷2000}¨ks
  cam ← g.CaminhosMaior 2000‿arestas
  •Out "{""n"":2000,""m"":2,""arestas"":"∾(•Repr ≠arestas)∾",""grau_medio"":"∾(6 Json g.Media graus)∾",""maximo"":"∾(•Repr ⌈´graus)∾",""fracao_grau2"":"∾(6 Json (+´graus=2)÷2000)∾",""ccdf_inclinacao"":"∾(6 Json Ajuste ⟨⋆⁼ks,⋆⁼ccdf⟩)∾",""clustering"":"∾(6 Json g.ClusteringMedio 2000‿arestas)∾",""distancia_media"":"∾(6 Json ⊑cam)∾",""diametro"":"∾(•Repr 1⊑cam)∾"}"
}
ApiMundo ← {𝕩:
  mundo ← DadosMundo@
  Linha ← {p‿relig‿c‿l‿diam‿maior:
    "{""p"":"∾(6 Json p)∾",""religadas"":"∾(•Repr relig)∾",""clustering"":"∾(6 Json c)∾",""distancia_media"":"∾(6 Json l)∾",""diametro"":"∾(•Repr diam)∾",""maior"":"∾(•Repr maior)∾"}"
  }
  •Out "{""modelo"":""Watts-Strogatz n=120 k=4"",""simulacoes"":["∾("," JuntaCom Linha¨mundo)∾"]}"
}
Api ← {args←𝕩
  nome ← Elemento 1‿args
  param ← Elemento 2‿args
  nomes ← ⟨"resumo","erdos","gigante","graus","triangulos","configuracao","barabasi","mundo"⟩
  idx ← ⊑nomes⊐⟨nome⟩
  idx◶⟨{𝕩: ApiResumo@},{𝕩: ApiErdos param},{𝕩: ApiGigante param},{𝕩: ApiGraus@},
        {𝕩: ApiTriangulos@},{𝕩: ApiConfiguracao@},{𝕩: ApiBarabasi@},{𝕩: ApiMundo@},
        {𝕩: ErroApi "rota desconhecida"‿3}⟩@
}

# --- despacho ---------------------------------------------------------------
Versao ← {𝕩: •Out "ARA 381 1.0.0"}
ErroUso ← {𝕩: Ajuda@ ⋄ •Exit 2}
args ← •args
cmd ← (0=≠args)⊑⟨⊑args,"demo"⟩
nomes ← ⟨"demo","erdos","gigante","graus","triangulos","configuracao",
         "barabasi","mundo","grafico","logo","pagina","api","ajuda",
         "--version","versao"⟩
idx ← ⊑nomes⊐⟨cmd⟩
idx◶⟨Demo,Erdos,Gigante,GrausCmd,TriangulosCmd,ConfiguracaoCmd,BarabasiCmd,
      MundoCmd,Grafico,Logo,Pagina,Api,Ajuda,Versao,Versao,ErroUso⟩ args
