#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) a partir da
saída REAL de `./bin/ara381 demo`, desenhada como lâmina de atlas
celeste antigo: céu azul-marinho, moldura dourada dupla, estrelas
fixas (semente 381) e a constelação no canto. Só PIL + DejaVu.
"""
import math
import os
import random
import subprocess

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
CEU = (16, 24, 46)
CREME = (232, 220, 192)
OURO = (201, 162, 39)
AZUL_CLARO = (159, 176, 208)

FONTE_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
FONTE_SERIF_IT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Italic.ttf"


def estrelas_fundo():
    rng = random.Random(381)
    return [(rng.uniform(0, LARGURA), rng.uniform(0, ALTURA),
             rng.choice([1, 1, 1, 2])) for _ in range(110)]


ESTRELAS = estrelas_fundo()


def constelacao(d, cx, cy, raio):
    """Constelação decorativa: pontos num círculo ligados em cadeia."""
    rng = random.Random(3810)
    pts = []
    for i in range(9):
        ang = rng.uniform(0, 2 * math.pi)
        r = raio * rng.uniform(0.35, 1.0)
        pts.append((cx + r * math.cos(ang), cy + r * math.sin(ang)))
    for a, b in zip(pts, pts[1:] + pts[:1]):
        d.line([a, b], fill=OURO, width=1)
    for x, y in pts:
        d.ellipse([x - 2.5, y - 2.5, x + 2.5, y + 2.5], fill=CREME)


def lamina():
    img = Image.new("RGB", (LARGURA, ALTURA), CEU)
    d = ImageDraw.Draw(img)
    for x, y, r in ESTRELAS:
        d.ellipse([x - r, y - r, x + r, y + r], fill=(120, 130, 160))
    d.rectangle([10, 10, LARGURA - 11, ALTURA - 11], outline=OURO, width=2)
    d.rectangle([16, 16, LARGURA - 17, ALTURA - 17], outline=OURO, width=1)
    constelacao(d, LARGURA - 92, 78, 46)
    return img


def cabecalho(d):
    fonte = ImageFont.truetype(FONTE_SERIF, 20)
    d.text((40, 26), "ATLAS CELESTE — grafos aleatórios",
           font=fonte, fill=CREME)
    fonte2 = ImageFont.truetype(FONTE_MONO, 13)
    d.text((40, 54), "$ ./bin/ara381 demo", font=fonte2, fill=OURO)


def desenha_linhas(img, linhas, y0=84, passo=15, tamanho=13):
    d = ImageDraw.Draw(img)
    fonte = ImageFont.truetype(FONTE_MONO, tamanho)
    for i, linha in enumerate(linhas):
        cor = OURO if linha.startswith("[") else CREME
        d.text((40, y0 + i * passo), linha, font=fonte, fill=cor)


def rotulo(d):
    fonte = ImageFont.truetype(FONTE_SERIF_IT, 15)
    texto = "lâmina CCCLXXXI"
    caixa = d.textbbox((0, 0), texto, font=fonte)
    x = LARGURA - 44 - (caixa[2] - caixa[0])
    y = ALTURA - 44
    d.rectangle([x - 12, y - 6, LARGURA - 32, y + 26],
                outline=OURO, width=1)
    d.text((x, y), texto, font=fonte, fill=OURO)


def main():
    demo = subprocess.run([os.path.join(RAIZ, "bin", "ara381"), "demo"],
                          capture_output=True, text=True,
                          encoding="utf-8", check=True).stdout
    linhas = demo.rstrip("\n").split("\n")

    # print.png: a demo inteira na lâmina
    img = lamina()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas, y0=82, passo=12, tamanho=12)
    rotulo(ImageDraw.Draw(img))
    img.save(os.path.join(RAIZ, "assets", "print.png"))

    # demo.gif: as linhas vão aparecendo (janela rolante) e o
    # rótulo da lâmina entra no fim; ~15 s no total.
    visiveis = 23
    quadros = []
    reveladas = list(range(2, len(linhas) + 1, 2))
    if reveladas[-1] != len(linhas):
        reveladas.append(len(linhas))
    for n in reveladas:
        img = lamina()
        cabecalho(ImageDraw.Draw(img))
        janela = linhas[max(0, n - visiveis):n]
        desenha_linhas(img, janela, y0=86, passo=15, tamanho=13)
        quadros.append(img)
    for _ in range(4):
        img = lamina()
        cabecalho(ImageDraw.Draw(img))
        desenha_linhas(img, linhas[-visiveis:], y0=86, passo=15,
                       tamanho=13)
        rotulo(ImageDraw.Draw(img))
        quadros.append(img)
    duracao = round(15000 / len(quadros))
    quadros[0].save(os.path.join(RAIZ, "assets", "demo.gif"),
                    save_all=True, append_images=quadros[1:],
                    duration=duracao, loop=0)
    print("demo.gif: %d quadros de %d ms (%.1f s); print.png ok"
          % (len(quadros), duracao, len(quadros) * duracao / 1000))


if __name__ == "__main__":
    main()
