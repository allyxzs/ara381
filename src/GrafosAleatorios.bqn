# GrafosAleatorios.bqn — núcleo matemático do ARA 381.
# Teoria dos grafos aleatórios em BQN puro (CBQN), sem bibliotecas:
# Erdős–Rényi G(n,p) e G(n,m), limiares, componente gigante,
# graus Poisson/binomial, triângulos e clustering, modelo de
# configuração, Barabási–Albert e pequeno mundo de Watts–Strogatz.
#
# Um grafo é ⟨n, arestas⟩, arestas uma lista de pares ⟨i,j⟩.
# Toda a aleatoriedade vem do LCG determinístico abaixo (mesma
# semente, mesmo céu): a demo é idêntica em qualquer máquina.

# --- RNG determinístico próprio -------------------------------------
# LCG de Numerical Recipes: s ← (1664525·s + 1013904223) mod 2^32.
# O produto máximo (1664525 × (2^32−1) ≈ 7,15×10^15) é menor que
# 2^53, logo cada passo é exato em ponto flutuante de 64 bits.
# Rand semente‿quantidade → vetor de uniformes em [0,1).
# O scan (`) itera o passo do LCG sobre ↕n acumulando os estados:
# é a forma BQN de um laço sequencial, sem custo quadrático.
Rand ⇐ {seed‿n:
  Step ← {s 𝕊 i: 4294967296|1013904223+1664525×s}
  (seed Step` ↕n)÷4294967296
}

# --- Erdős–Rényi -----------------------------------------------------
# G(n,p): cada par i<j entra com probabilidade p. Consome a matriz
# n×n de uniformes em ordem de linha (só o triângulo superior conta).
Gnp ⇐ {n‿p‿seed:
  u ← n‿n⥊Rand seed‿(n×n)
  a ← ((↕n)<⌜↕n)∧u<p
  idx ← /⥊a
  {⟨⌊𝕩÷n,n|𝕩⟩}¨idx
}
# G(n,m): exatamente m arestas — as m menores chaves uniformes
# entre os pares i<j (amostra uniforme sem reposição).
Gnm ⇐ {n‿m‿seed:
  u ← ⥊n‿n⥊Rand seed‿(n×n)
  idx ← /⥊(↕n)<⌜↕n
  chaves ← idx⊏u
  sel ← ∧(m↑⍋chaves)⊏idx
  {⟨⌊𝕩÷n,n|𝕩⟩}¨sel
}

# --- Estrutura -------------------------------------------------------
Adjacencia ⇐ {n‿arestas:
  Passo ← {e 𝕊 a:
    i‿j ← e
    a ↩ (1⌾(⟨i,j⟩⊸⊑))a
    (1⌾(⟨j,i⟩⊸⊑))a
  }
  (n‿n⥊0) Passo´ ⌽arestas
}
# Listas de vizinhos por agrupamento (⊔): as fontes são os dois
# sentidos de cada aresta; o ¯1 de enchimento garante uma lista
# (talvez vazia) para cada vértice, mesmo os isolados.
Vizinhos ⇐ {n‿arestas:
  fontes ← (∾arestas)∾↕n
  alvos ← (∾⌽¨arestas)∾n⥊¯1
  {(¯1≠𝕩)/𝕩}¨fontes⊔alvos
}
Graus ⇐ {n‿arestas: ≠¨Vizinhos n‿arestas}
Media ⇐ {(+´𝕩)÷≠𝕩}
Variancia ⇐ {m←Media 𝕩 ⋄ (+´(𝕩-m)⋆2)÷≠𝕩}
Histograma ⇐ {valores‿kmax: +˝valores=⌜↕kmax+1}
Maximo ← {0=≠𝕩?0;⌈´𝕩}

# Componentes conexas (listas de vértices, maior primeiro) via BFS.
ComponentesNos ⇐ {n‿arestas:
  viz ← Vizinhos n‿arestas
  Bfs ← {inicio‿vistos:
    Go ← {nos‿fronteira‿vis:
      cand ← ⍷∾fronteira⊏viz
      novos ← ((cand⊏vis)=0)/cand
      ⟨nos∾novos, novos, (((≠novos)⥊1)⌾(novos⊸⊏))vis⟩
    }
    r ← Go•_while_{0<≠1⊑𝕩} ⟨⟨inicio⟩,⟨inicio⟩,(1⌾(inicio⊸⊑))vistos⟩
    ⟨0⊑r,2⊑r⟩
  }
  Passo ← {i 𝕊 comps‿vistos: (i⊑vistos)=1? comps‿vistos;
    i 𝕊 comps‿vistos:
    nos‿vis2 ← Bfs i‿vistos
    ⟨comps∾⟨nos⟩,vis2⟩
  }
  comps ← 0⊑(⟨⟨⟩,n⥊0⟩) Passo´ ⌽↕n
  (⍒≠¨comps)⊏comps
}
Componentes ⇐ {n‿arestas: ≠¨ComponentesNos n‿arestas}

# Distâncias BFS a partir de um vértice (¯1 = inalcançável).
Distancias ⇐ {viz‿inicio:
  n ← ≠viz
  Go ← {dist‿fronteira‿d:
    cand ← ⍷∾fronteira⊏viz
    novos ← ((cand⊏dist)=¯1)/cand
    ⟨(((≠novos)⥊d+1)⌾(novos⊸⊏))dist, novos, d+1⟩
  }
  ⊑Go•_while_{0<≠1⊑𝕩} ⟨(0⌾(inicio⊸⊑))n⥊¯1,⟨inicio⟩,0⟩
}
# Caminhos: ⟨distância média, diâmetro, pares⟩ sobre pares i<j
# alcançáveis (em grafo conexo, todos os pares).
Caminhos ⇐ {n‿arestas:
  viz ← Vizinhos n‿arestas
  PorFonte ← {s←𝕩 ⋄ dist ← Distancias viz‿s
    resto ← (s+1)↓dist
    alc ← (resto>0)/resto
    ⟨+´alc,Maximo alc,≠alc⟩
  }
  linhas ← PorFonte¨↕n
  ⟨(+´⊑¨linhas)÷+´2⊑¨linhas,⌈´1⊑¨linhas,+´2⊑¨linhas⟩
}
# O mesmo, restrito à maior componente: ⟨média, diâmetro, tamanho⟩.
CaminhosMaior ⇐ {n‿arestas:
  nos ← ⊑ComponentesNos n‿arestas
  viz ← Vizinhos n‿arestas
  PorFonte ← {s←𝕩 ⋄ dist ← Distancias viz‿s
    d ← nos⊏dist
    alc ← (d>0)/d
    ⟨+´alc,Maximo alc,≠alc⟩
  }
  linhas ← PorFonte¨nos
  ⟨(+´⊑¨linhas)÷+´2⊑¨linhas,⌈´1⊑¨linhas,≠nos⟩
}

# Triângulos: cada um é contado 3× (um por aresta) via vizinhos comuns.
Triangulos ⇐ {n‿arestas:
  viz ← Vizinhos n‿arestas
  Comuns ← {i‿j: +´(i⊑viz)∊j⊑viz}
  (+´Comuns¨arestas)÷3
}
# Clustering local médio (vértice de grau < 2 contribui 0).
ClusteringMedio ⇐ {n‿arestas:
  viz ← Vizinhos n‿arestas
  Local ← {i←𝕩 ⋄ nb ← i⊑viz ⋄ k ← ≠nb
    ((+´{+´(𝕩⊑viz)∊nb}¨nb)÷2)÷1⌈(k×k-1)÷2
  }
  (+´Local¨↕n)÷n
}
# Transitividade global: 3·triângulos / triplas conectadas.
Transitividade ⇐ {n‿arestas:
  g ← Graus n‿arestas
  triplas ← +´(g×g-1)÷2
  (3×Triangulos n‿arestas)÷triplas
}

# --- Teoria ----------------------------------------------------------
# Fração da componente gigante em G(n,c/n): S = 1 − e^(−cS), S=0 se c≤1.
GiganteTeoria ⇐ {c←𝕩 ⋄ c≤1?0; c←𝕩 ⋄ ⊑0.9 {i 𝕊 s: 1-⋆-c×s}´ ↕300}
Fat ← {×´1+↕𝕩}
Poisson ⇐ {l‿k: (⋆-l)×(l⋆k)÷Fat k}
Binomial ⇐ {n‿p‿k: ⋆((((•math.LogFact n)-(•math.LogFact k))-(•math.LogFact (n-k)))+(k×⋆⁼p)+((n-k)×⋆⁼1-p))}

# --- Modelo de configuração ------------------------------------------
# Graus prescritos, pontas (stubs) embaralhadas (Fisher–Yates com o
# LCG) e pareadas. Devolve ⟨laços, multiarestas, maior, nº comp.⟩.
Configuracao ⇐ {graus‿seed:
  n ← ≠graus
  stubs0 ← ∾{(𝕩⊑graus)⥊𝕩}¨↕n
  l ← ≠stubs0
  u ← Rand seed‿(l-1)
  Passo ← {t 𝕊 stubs:
    i ← (l-1)-t
    j ← ⌊(t⊑u)×i+1
    ((j‿i⊏stubs)⌾(i‿j⊸⊏))stubs
  }
  stubs ← stubs0 Passo´ ⌽↕(l-1)
  pares ← <˘((l÷2)‿2⥊stubs)
  loops ← +´{a‿b:a=b}¨pares
  semLoop ← ({a‿b:a≠b}¨pares)/pares
  chaves ← {((⌊´𝕩)×n)+⌈´𝕩}¨semLoop
  unicas ← ⍷chaves
  multi ← (≠chaves)-≠unicas
  arestas ← {⟨⌊𝕩÷n,n|𝕩⟩}¨unicas
  comps ← Componentes n‿arestas
  ⟨loops,multi,⊑comps,≠comps⟩
}

# --- Barabási–Albert --------------------------------------------------
# Crescimento + ligação preferencial: cada vértice novo liga a m
# vértices existentes com probabilidade ∝ grau (sorteio na lista de
# pontas). Começa do clique de m+1 vértices. Devolve ⟨graus, arestas⟩.
Barabasi ⇐ {n‿m‿seed:
  base ← m+1
  graus0 ← base⥊m
  stubs0 ← ∾{m⥊𝕩}¨↕base
  arestas0 ← ∾{i←𝕩 ⋄ {⟨i,𝕩⟩}¨(i+1)↓↕base}¨↕base
  u ← Rand seed‿(20×n)
  Passo ← {v 𝕊 graus‿stubs‿arestas‿t:
    Sorteia ← {alvos‿tt:
      x ← (⌊(tt⊑u)×≠stubs)⊑stubs
      ⟨(∨´x=alvos)⊑⟨alvos∾x,alvos⟩,tt+1⟩
    }
    alvos‿t2 ← Sorteia•_while_{m>≠⊑𝕩} ⟨⟨⟩,t⟩
    graus2 ← (graus∾m) {x 𝕊 g: ({𝕩+1}⌾(x⊸⊑))g}´ ⌽alvos
    ⟨graus2, stubs∾alvos∾m⥊v, arestas∾{⟨𝕩,v⟩}¨alvos, t2⟩
  }
  r ← ⟨graus0,stubs0,arestas0,0⟩ Passo´ ⌽base↓↕n
  ⟨0⊑r,2⊑r⟩
}

# --- Watts–Strogatz ---------------------------------------------------
# Anel regular (k2 vizinhos de cada lado) com cada aresta religada
# com probabilidade p para um destino uniforme válido.
# Devolve ⟨arestas, nº religadas⟩.
WattsStrogatz ⇐ {n‿k2‿p‿seed:
  orig ← ∾{i←𝕩 ⋄ {⟨i,n|i+𝕩⟩}¨1+↕k2}¨↕n
  adj0 ← Adjacencia n‿orig
  u ← Rand seed‿(50×≠orig)
  Passo ← {e 𝕊 adj‿finais‿t‿relig: i‿j←e ⋄ (t⊑u)≥p? ⟨adj,finais∾⟨⟨i⌊j,i⌈j⟩⟩,t+1,relig⟩;
    e 𝕊 adj‿finais‿t‿relig:
    i‿j ← e
    adj1 ← (0⌾(⟨j,i⟩⊸⊑))(0⌾(⟨i,j⟩⊸⊑))adj
    Sorteia ← {x‿tt: ⟨⌊(tt⊑u)×n,tt+1⟩}
    x‿t2 ← Sorteia•_while_{((⊑𝕩)=i)∨1=⟨i,⊑𝕩⟩⊑adj1} ⟨i,t+1⟩
    adj2 ← (1⌾(⟨x,i⟩⊸⊑))(1⌾(⟨i,x⟩⊸⊑))adj1
    ⟨adj2,finais∾⟨⟨i⌊x,i⌈x⟩⟩,t2,relig+1⟩
  }
  r ← ⟨adj0,⟨⟩,0,0⟩ Passo´ ⌽orig
  ⟨1⊑r,3⊑r⟩
}
