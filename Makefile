# Makefile do ARA 381 — Teoria dos grafos aleatórios em BQN.
# O lançador bin/ara381 acha o CBQN em $BQN, ~/cbqn-ara381 ou PATH.

.PHONY: build test demo grafico logo serve clean

build:
	./bin/ara381 --version

test:
	sh tests/testes.sh

demo:
	./bin/ara381 demo

grafico:
	./bin/ara381 grafico > assets/grafico.svg

logo:
	./bin/ara381 logo > assets/logo.svg

serve:
	python3 src/servidor.py 3810

clean:
	rm -rf __pycache__ src/__pycache__
