#!/bin/sh
# testes.sh — harness do ARA 381 (sh puro, sem framework).
# Cada verificação roda o núcleo BQN via bin/ara381 e confere um
# trecho exato da saída (âncoras numéricas conferidas antes em
# Python, com o mesmo LCG e os mesmos algoritmos).
# Sai com 0 se tudo passar, 1 se algo falhar.
set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR" || exit 1
BIN=./bin/ara381
TOTAL=0
FALHAS=0

confere() {
  nome=$1; trecho=$2; shift 2
  TOTAL=$((TOTAL + 1))
  saida=$("$@" 2>/dev/null)
  codigo=$?
  if [ "$codigo" -ne 0 ]; then
    echo "FALHOU: $nome (código $codigo)"
    FALHAS=$((FALHAS + 1))
    return
  fi
  case "$saida" in
    *"$trecho"*) ;;
    *)
      echo "FALHOU: $nome (não achei: $trecho)"
      FALHAS=$((FALHAS + 1))
      ;;
  esac
}

confere_codigo() {
  nome=$1; esperado=$2; shift 2
  TOTAL=$((TOTAL + 1))
  "$@" >/dev/null 2>&1
  codigo=$?
  if [ "$codigo" -ne "$esperado" ]; then
    echo "FALHOU: $nome (código $codigo, esperado $esperado)"
    FALHAS=$((FALHAS + 1))
  fi
}

# versão e demo
confere "versão" "ARA 381 1.0.0" $BIN --version
TOTAL=$((TOTAL + 1))
if [ "$($BIN demo)" != "$($BIN demo)" ]; then
  echo "FALHOU: demo determinística"
  FALHAS=$((FALHAS + 1))
fi
confere "demo título" "Teoria dos grafos aleatórios em BQN" $BIN demo
confere "demo slogan" "Estrelas ligadas ao acaso" $BIN demo
confere "demo erdos" "p=0,046052 · esperado 228,0 arestas · simulação: 228, conexo" $BIN demo
confere "demo distância" "distância média 3,15 · diâmetro 7 · triângulos 13 (esperado 15,8)" $BIN demo
confere "demo gigante c1" "c=1: 59/400" $BIN demo
confere "demo gigante c2" "c=2: 316/400 (teoria 79,7%)" $BIN demo
confere "demo poisson" "P(k=2) = P(k=3) = 0,224042" $BIN demo
confere "demo triângulos" "10 triângulos (esperado 10,3) · clustering 0,049" $BIN demo
confere "demo molloy" "κ=3,27 > 2: gigante de 189/200" $BIN demo
confere "demo barabasi" "grau máximo 149 · 49,5% com grau 2" $BIN demo
confere "demo ccdf" "inclinação da CCDF −2,01 (teoria −2)" $BIN demo
confere "demo mundo" "p=0,1: C=0,363 L=5,12" $BIN demo

# erdos
confere "erdos limiar 100" "0,010000    0,046052        228,0         0,940" $BIN erdos
confere "erdos limiar 1000" "0,001000    0,006908      3.450,4         0,983" $BIN erdos
confere "erdos sim" "arestas 228 (esperado 228,0) · componentes 1 · isolados 0" $BIN erdos
confere "erdos gnm" "G(n,m): 90 arestas exatas · grau médio 3,00 · variância 2,40" $BIN erdos
confere "erdos gnm maior" "maior componente 58 · isolados 2 · triângulos 4" $BIN erdos
confere "erdos gnp" "G(n,p): 104 arestas · grau médio 3,47 · variância 2,78" $BIN erdos
confere "erdos triângulos limiar" "E[triângulos] = 0,162" $BIN erdos

# gigante
confere "gigante c05" "0,5         0,0%        97        10" $BIN gigante
confere "gigante c1" "1,0         0,0%       201        59      14,8%       35         200" $BIN gigante
confere "gigante c15" "1,5        58,3%       297       206      51,5%" $BIN gigante
confere "gigante c2" "2,0        79,7%       407       316      79,0%" $BIN gigante
confere "gigante c5" "5,0        99,3%       999       396      99,0%" $BIN gigante
confere "gigante janela" "ordem n^(2/3) = 54,3" $BIN gigante

# graus
confere "graus sim" "433 arestas" $BIN graus
confere "graus média" "grau médio 2,89, variância 2,61, máximo 9, isolados 13" $BIN graus
confere "graus k0" "0          13          14,9      0,049787      0,049536" $BIN graus
confere "graus k2" "2          71          67,2      0,224042      0,225170" $BIN graus
confere "graus k9" "9           1           0,8      0,002701      0,002528" $BIN graus

# triângulos
confere "tri p005" "p=0,05  arestas  141  triângulos   10 (esperado   10,3)  clustering 0,049  transitividade 0,059" $BIN triangulos
confere "tri p01" "p=0,10  arestas  290  triângulos   59 (esperado   82,2)  clustering 0,085  transitividade 0,084" $BIN triangulos

# configuração
confere "config super kappa" "κ = ⟨k²⟩/⟨k⟩ = 3,27 > 2 (supercrítico)" $BIN configuracao
confere "config super teoria" "gigante teórica (funções geradoras): 93,8%" $BIN configuracao
confere "config super sim" "maior componente 189/200 · componentes 6" $BIN configuracao
confere "config laços" "laços 2 · multiarestas 1" $BIN configuracao
confere "config sub kappa" "κ = ⟨k²⟩/⟨k⟩ = 1,40 < 2 (subcrítico)" $BIN configuracao
confere "config sub sim" "maior componente 7/200 · componentes 75" $BIN configuracao

# barabási
confere "ba sim" "3.997 arestas" $BIN barabasi
confere "ba máximo" "máximo 149, cinco maiores 149 121 72 51 46" $BIN barabasi
confere "ba k2" "2         989       49,5%       50,0%" $BIN barabasi
confere "ba k10" "10          18        0,9%        0,9%" $BIN barabasi
confere "ba ccdf" "inclinação −2,01 (teoria −2)" $BIN barabasi
confere "ba clustering" "Clustering médio 0,018, transitividade 0,007, triângulos 110" $BIN barabasi
confere "ba distância" "Distância média 4,33, diâmetro 8" $BIN barabasi

# mundo
confere "mundo p0" "0,00          0     0,500        0,500     15,38         30      120" $BIN mundo
confere "mundo p001" "0,01          2     0,494        0,485     11,64         28      120" $BIN mundo
confere "mundo p01" "0,10         27     0,363        0,365      5,12         11      120" $BIN mundo
confere "mundo p1" "1,00        240     0,017        0,000      3,60          7      120" $BIN mundo
confere "mundo normalizado" "C/C(0) = 0,727, L/L(0) = 0,333" $BIN mundo

# gráfico, logo e página
confere "grafico título" "A transição do gigante e a lei de potência" $BIN grafico
confere "grafico svg" 'viewBox="0 0 820 460"' $BIN grafico
confere "logo título" "ARA 381" $BIN logo
confere "logo slogan" "Estrelas ligadas ao acaso" $BIN logo
confere "pagina título" "ATLAS CELESTE · LÂMINA CCCLXXXI" $BIN pagina
confere "pagina cartão" "hub de grau 149" $BIN pagina
confere "pagina tabela" "<td>1000</td><td>0,001000</td><td>0,006908</td>" $BIN pagina
TOTAL=$((TOTAL + 1))
if ! $BIN grafico | cmp -s - assets/grafico.svg; then
  echo "FALHOU: grafico.svg byte a byte"
  FALHAS=$((FALHAS + 1))
fi
TOTAL=$((TOTAL + 1))
if ! $BIN logo | cmp -s - assets/logo.svg; then
  echo "FALHOU: logo.svg byte a byte"
  FALHAS=$((FALHAS + 1))
fi

# API JSON
confere "api resumo" '"projeto":"ARA 381"' $BIN api resumo
confere "api resumo porta" '"porta":3810' $BIN api resumo
confere "api erdos" '"p_conexao":0.046052' $BIN api erdos 100
confere "api erdos sim" '"arestas":228,"componentes":1,"isolados":0,"diametro":7' $BIN api erdos 100
confere "api erdos 500" '"arestas_esperadas":1550.545' $BIN api erdos 500
confere "api gigante" '"s_teoria":0.796812' $BIN api gigante 2
confere "api gigante sim" '"arestas":443,"maior":354,"fracao":0.885000' $BIN api gigante 2
confere "api gigante 1.5" '"s_teoria":0.582812' $BIN api gigante 1.5
confere "api graus hist" '"histograma":[13,48,71,69,55,26,10,6,1,1]' $BIN api graus
confere "api triangulos" '"triangulos":59,"esperado":82.160' $BIN api triangulos
confere "api config" '"kappa":3.265306,"gigante_teoria":0.937821,"maior":189' $BIN api configuracao
confere "api barabasi" '"maximo":149,"fracao_grau2":0.494500,"ccdf_inclinacao":-2.014801' $BIN api barabasi
confere "api mundo" '"p":0.100000,"religadas":27,"clustering":0.363413' $BIN api mundo
TOTAL=$((TOTAL + 1))
if ! $BIN api mundo | python3 -c 'import json,sys; json.load(sys.stdin)' 2>/dev/null; then
  echo "FALHOU: api mundo é JSON válido"
  FALHAS=$((FALHAS + 1))
fi

# ajuda e erros
confere "ajuda" "Uso: ./bin/ara381 <comando>" $BIN ajuda
confere_codigo "comando desconhecido" 2 $BIN xyz
confere_codigo "api rota desconhecida" 3 $BIN api xyz
confere_codigo "api c inválido" 2 $BIN api gigante abc
confere_codigo "api c fora do intervalo" 2 $BIN api gigante 99
confere_codigo "api n inválido" 2 $BIN api erdos abc
confere_codigo "api n fora do intervalo" 2 $BIN api erdos 5

echo "$((TOTAL - FALHAS))/$TOTAL testes passaram"
[ "$FALHAS" -eq 0 ]
