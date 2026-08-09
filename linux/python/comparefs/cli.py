from argparse import ArgumentParser
from pathlib import Path
import argparse

HELP_TEXT = """
CompareFS
=========

Ferramenta para comparação de dois diretórios.

O primeiro diretório informado é considerado BASE.
O segundo diretório é considerado COMPARE.

A ferramenta executa uma análise em etapas:

1) Diretórios
   - verde  : diretórios adicionados no COMPARE
   - branco : diretórios existentes em ambos
   - vermelho: diretórios removidos no COMPARE

2) Arquivos
   - verde  : arquivos adicionados no COMPARE
   - branco : arquivos existentes em ambos
   - vermelho: arquivos removidos no COMPARE

3) Conteúdo
   - verde   : arquivos novos
   - amarelo : arquivos modificados
   - branco  : arquivos idênticos
   - vermelho: arquivos removidos

4) Diff interativo
   Arquivos modificados podem ser comparados utilizando ferramentas
   disponíveis no sistema, como:

   - meld
   - vscode
   - vimdiff
   - nvim
   - diff

Opções:

    --ignore ARQUIVO
        Arquivo com padrões estilo .gitignore (.gitignore,
        .dockerignore, ou qualquer sintaxe equivalente). Diretórios
        e arquivos que casem com os padrões são excluídos da
        comparação (de ambos os lados). Pode ser usado múltiplas
        vezes para combinar vários arquivos de ignore.

    --cmp-dot-git
        Inclui o diretório .git/ na comparação. Por padrão, .git/
        é sempre ignorado (independente de --ignore), pois
        raramente faz sentido comparar objetos internos do git.

Uso:

    comparefs BASE COMPARE [--ignore ARQUIVO ...] [--cmp-dot-git]

Exemplos:

    comparefs ./versao_antiga ./versao_nova
    comparefs ./versao_antiga ./versao_nova --ignore .gitignore
    comparefs ./versao_antiga ./versao_nova --ignore .gitignore --ignore .dockerignore
    comparefs ./versao_antiga ./versao_nova --cmp-dot-git
"""

def build_parser() -> ArgumentParser:

    parser = ArgumentParser(
        prog="comparefs",
        description=HELP_TEXT,
        formatter_class=lambda prog: argparse.RawDescriptionHelpFormatter(
            prog,
            max_help_position=30,
        ),
    )

    parser.add_argument(
        "base",
        type=Path,
        help="Diretório base.",
    )

    parser.add_argument(
        "compare",
        type=Path,
        help="Diretório para comparação.",
    )

    parser.add_argument(
        "--ignore",
        action="append",
        type=Path,
        metavar="ARQUIVO",
        help=(
            "Arquivo com padrões estilo .gitignore "
            "(.gitignore, .dockerignore, etc). "
            "Pode ser usado múltiplas vezes."
        ),
    )

    parser.add_argument(
        "--cmp-dot-git",
        action="store_true",
        help=(
            "Inclui o diretório .git/ na comparação. "
            "Por padrão, .git/ é sempre ignorado."
        ),
    )

    parser.add_argument(
        "--version",
        action="version",
        version="comparefs 1.0",
    )

    return parser


def parse_args():

    return build_parser().parse_args()
