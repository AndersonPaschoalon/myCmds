from __future__ import annotations

import hashlib
import shutil
import subprocess
from pathlib import Path
from typing import Iterable, Sequence


# =============================================================================
# Path helpers
# =============================================================================

def sorted_paths(paths: Iterable[Path]) -> list[Path]:
    """
    Retorna uma lista ordenada alfabeticamente de Paths.
    """
    return sorted(paths, key=lambda p: str(p).lower())


def compare_sets(base: set[Path], compare: set[Path]) -> tuple[set[Path], set[Path], set[Path]]:
    """
    Compara dois conjuntos.

    Retorna:
        added, removed, common
    """

    added = compare - base
    removed = base - compare
    common = base & compare

    return added, removed, common


# =============================================================================
# Hash
# =============================================================================

def sha256(path: Path, chunk_size: int = 1024 * 1024) -> str:
    """
    Calcula o SHA256 de um arquivo.

    O arquivo é lido em blocos para evitar alto consumo de memória.
    """

    digest = hashlib.sha256()

    with path.open("rb") as file:

        while chunk := file.read(chunk_size):
            digest.update(chunk)

    return digest.hexdigest()


def files_are_equal(path1: Path, path2: Path) -> bool:
    """
    Compara dois arquivos.

    Primeiro compara tamanho.
    Depois calcula SHA256 apenas quando necessário.
    """

    stat1 = path1.stat()
    stat2 = path2.stat()

    if stat1.st_size != stat2.st_size:
        return False

    return sha256(path1) == sha256(path2)


# =============================================================================
# External commands
# =============================================================================

def command_exists(command: str) -> bool:
    """
    Verifica se um comando existe no PATH.
    """

    return shutil.which(command) is not None


def available_commands(commands: Sequence[str]) -> list[str]:
    """
    Retorna apenas os comandos existentes.
    """

    return [
        command
        for command in commands
        if command_exists(command)
    ]


def run(command: Sequence[str], check: bool = True) -> subprocess.CompletedProcess:
    """
    Executa um comando.

    Esta função bloqueia até o término do processo.
    """

    return subprocess.run(
        command,
        check=check,
    )


# =============================================================================
# Formatting
# =============================================================================

def human_size(size: int) -> str:
    """
    Converte bytes para uma representação legível.
    """

    suffixes = (
        "B",
        "KiB",
        "MiB",
        "GiB",
        "TiB",
    )

    value = float(size)

    for suffix in suffixes:

        if value < 1024 or suffix == suffixes[-1]:
            return f"{value:.1f} {suffix}"

        value /= 1024


def single_separator(character: str = "="):
    """
    Retorna um caracter separador.
    """
    return separator(character, 1)

def separator(character: str = "=", length: int = 80) -> str:
    """
    Cria uma linha separadora.
    """

    return character * length

