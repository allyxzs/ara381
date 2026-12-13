#!/usr/bin/env python3
"""Servidor mínimo do ARA 381: despachante HTTP em Python (só stdlib).

O núcleo matemático é BQN (src/GrafosAleatorios.bqn + src/Main.bqn);
este arquivo só recebe a requisição, chama `bin/ara381 pagina|api ...`
e devolve o que o núcleo gerou. Escuta só em 127.0.0.1, porta 3810
(ou a porta passada como argumento).

Rotas:
  GET /                              página-atlas (HTML do núcleo)
  GET /api/resumo                    JSON
  GET /api/erdos?n=100               JSON (n de 10 a 10000)
  GET /api/gigante?c=2               JSON (c em (0,10])
  GET /api/graus                     JSON
  GET /api/triangulos                JSON
  GET /api/configuracao              JSON
  GET /api/barabasi                  JSON
  GET /api/mundo                     JSON
Parâmetro inválido → 400; rota desconhecida → 404; método ≠ GET → 405.
"""
import os
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.path.join(RAIZ, "bin", "ara381")

ROTAS_SIMPLES = {"resumo", "graus", "triangulos", "configuracao",
                 "barabasi", "mundo"}
ROTAS_PARAM = {"erdos": "n", "gigante": "c"}


def nucleo(*args):
    """Roda o núcleo BQN e devolve (código de saída, stdout)."""
    r = subprocess.run([BIN, *args], capture_output=True, timeout=60)
    return r.returncode, r.stdout


class Manipulador(BaseHTTPRequestHandler):
    def responde(self, codigo, tipo, corpo):
        if isinstance(corpo, str):
            corpo = corpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(corpo)))
        self.end_headers()
        self.wfile.write(corpo)

    def erro(self, codigo, mensagem):
        corpo = ('{"erro":"%s"}\n' % mensagem).encode("utf-8")
        self.responde(codigo, "application/json; charset=utf-8", corpo)

    def do_GET(self):
        url = urlparse(self.path)
        caminho = url.path
        params = parse_qs(url.query)
        if caminho == "/":
            codigo, corpo = nucleo("pagina")
            if codigo == 0:
                self.responde(200, "text/html; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo BQN")
            return
        if caminho.startswith("/api/"):
            nome = caminho[len("/api/"):]
            if nome in ROTAS_SIMPLES:
                codigo, corpo = nucleo("api", nome)
            elif nome in ROTAS_PARAM:
                valor = params.get(ROTAS_PARAM[nome], [""])[0]
                codigo, corpo = nucleo("api", nome, valor)
            else:
                self.erro(404, "rota desconhecida")
                return
            if codigo == 0:
                self.responde(200, "application/json; charset=utf-8", corpo)
            elif codigo == 2:
                self.responde(400, "application/json; charset=utf-8", corpo)
            elif codigo == 3:
                self.responde(404, "application/json; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo BQN")
            return
        self.erro(404, "rota desconhecida")

    def metodo_nao_permitido(self):
        self.erro(405, "método não permitido; use GET")

    do_POST = metodo_nao_permitido
    do_PUT = metodo_nao_permitido
    do_DELETE = metodo_nao_permitido
    do_PATCH = metodo_nao_permitido

    def log_message(self, formato, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(),
                                        formato % args))


def main():
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3810
    servidor = HTTPServer(("127.0.0.1", porta), Manipulador)
    print("ARA 381 em http://127.0.0.1:%d/ (só localhost)" % porta,
          flush=True)
    try:
        servidor.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
