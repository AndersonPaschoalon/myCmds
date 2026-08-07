from argparse import ArgumentParser, RawDescriptionHelpFormatter
from pathlib import Path

HELP_TEXT = """
git-zip
=======

Cria um arquivo .zip a partir do conteúdo de um repositório,
ignorando automaticamente tudo que constar no .gitignore
localizado na raiz do repositório.

Padrões adicionais podem ser combinados através de --ignore,
apontando para qualquer arquivo com sintaxe estilo .gitignore
(.dockerignore, ou qualquer outra variante equivalente).

O diretório .git/ é sempre excluído do zip, independente
de qualquer configuração.

Uso:

    git-zip REPOSITORIO [-o SAIDA.zip] [--ignore ARQUIVO ...] [--no-gitignore]

Exemplos:

    git-zip ./meu-projeto
    git-zip ./meu-projeto -o release.zip
    git-zip ./meu-projeto --ignore .dockerignore
    git-zip ./meu-projeto --no-gitignore --ignore custom.ignore

Observação:

    Apenas o .gitignore da raiz do repositório é considerado
    automaticamente. Arquivos .gitignore em subdiretórios não são
    lidos — nesse caso, combine-os manualmente via --ignore.
"""


def build_parser() -> ArgumentParser:

    parser = ArgumentParser(
        prog="git-zip",
        description=HELP_TEXT,
        formatter_class=lambda prog: RawDescriptionHelpFormatter(
            prog,
            max_help_position=30,
        ),
    )

    parser.add_argument(
        "repo",
        type=Path,
        help="Diretório do repositório a ser compactado.",
    )

    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=None,
        help="Arquivo .zip de saída (padrão: <nome-do-repositório>.zip).",
    )

    parser.add_argument(
        "--ignore",
        action="append",
        type=Path,
        metavar="ARQUIVO",
        help=(
            "Arquivo com padrões estilo .gitignore adicionais. "
            "Pode ser usado múltiplas vezes."
        ),
    )

    parser.add_argument(
        "--no-gitignore",
        action="store_true",
        help=(
            "Não carrega automaticamente o .gitignore da raiz do "
            "repositório (útil para usar apenas os arquivos passados "
            "em --ignore)."
        ),
    )

    parser.add_argument(
        "--version",
        action="version",
        version="git-zip 1.0",
    )

    return parser


def parse_args():

    return build_parser().parse_args()
