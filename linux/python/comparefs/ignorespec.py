from __future__ import annotations

from pathlib import Path
from typing import Sequence

import pathspec


# =============================================================================
# IgnoreSpec
# =============================================================================


class IgnoreSpec:
    """
    Encapsula um conjunto de padrões estilo .gitignore.

    Os padrões podem ser combinados a partir de um ou mais arquivos:
    .gitignore, .dockerignore, ou qualquer outro arquivo que utilize
    a mesma sintaxe (gitwildmatch).
    """

    def __init__(self, patterns: Sequence[str]):

        self._spec = pathspec.PathSpec.from_lines(
            "gitwildmatch",
            patterns,
        )

        self._pattern_count = sum(
            1
            for line in patterns
            if line.strip() and not line.strip().startswith("#")
        )

    @property
    def pattern_count(self) -> int:
        return self._pattern_count

    def is_ignored(self, relative_path: Path, is_dir: bool) -> bool:
        """
        Verifica se um caminho relativo deve ser ignorado.

        Diretórios são testados com uma barra ("/") ao final,
        para que padrões como "build/" sejam corretamente
        reconhecidos (mesma convenção usada pelo git).
        """

        if relative_path == Path("."):
            return False

        text = relative_path.as_posix()

        if is_dir:
            text += "/"

        return self._spec.match_file(text)


# =============================================================================
# Carregamento
# =============================================================================


def read_patterns(ignore_file: Path) -> list[str]:
    """
    Lê as linhas de um arquivo de ignore (.gitignore, .dockerignore, etc).
    """

    if not ignore_file.exists():
        raise FileNotFoundError(
            f"Arquivo de ignore não encontrado: '{ignore_file}'"
        )

    if not ignore_file.is_file():
        raise IsADirectoryError(
            f"Caminho de ignore não é um arquivo: '{ignore_file}'"
        )

    with ignore_file.open("r", encoding="utf-8") as file:
        return file.readlines()


def load_ignore_spec(ignore_files: Sequence[Path]) -> IgnoreSpec | None:
    """
    Carrega e combina os padrões de um ou mais arquivos estilo .gitignore.

    Os padrões de todos os arquivos são concatenados, na ordem
    informada, formando um único conjunto de regras.

    Retorna None caso nenhum arquivo tenha sido informado.
    """

    if not ignore_files:
        return None

    patterns: list[str] = []

    for ignore_file in ignore_files:
        patterns.extend(read_patterns(ignore_file))

    return IgnoreSpec(patterns)


def build_ignore_spec(
    ignore_files: Sequence[Path] = (),
    extra_patterns: Sequence[str] = (),
) -> IgnoreSpec | None:
    """
    Monta um IgnoreSpec combinando:

    - padrões "embutidos" (ex: ".git/" por padrão), via extra_patterns
    - padrões vindos de arquivos estilo .gitignore, via ignore_files

    Retorna None apenas se não houver nenhum padrão de nenhuma fonte.
    """

    patterns: list[str] = list(extra_patterns)

    for ignore_file in ignore_files:
        patterns.extend(read_patterns(ignore_file))

    if not patterns:
        return None

    return IgnoreSpec(patterns)
