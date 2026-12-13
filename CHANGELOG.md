# Changelog

## 1.0.0 — 2026-12-13

- Lançamento inicial do ARA 381: agente de teoria dos grafos
  aleatórios em BQN (CBQN), porta web 3810.
- Núcleo em BQN puro com RNG determinístico próprio (LCG via scan):
  Erdős–Rényi G(n,p) e G(n,m), limiares ln n/n e 1/n, componente
  gigante e transição de fase, graus Poisson/binomial, triângulos
  e clustering, modelo de configuração (Molloy–Reed),
  Barabási–Albert livre de escala e pequeno mundo de
  Watts–Strogatz (diâmetro, distância média e clustering).
- CLI com demo determinística, sete comandos temáticos, gráfico e
  logo SVG gerados pelo núcleo, página-atlas HTML e API JSON.
- Identidade visual de atlas celeste antigo: lâmina azul-marinho,
  moldura dourada e constelações de estrelas ligadas.
- 82 verificações em `tests/testes.sh`, com âncoras conferidas em
  Python antes de serem fixadas.
