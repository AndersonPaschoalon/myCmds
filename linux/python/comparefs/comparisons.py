from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .model import FileEntry


@dataclass(slots=True)
class Comparison:
    """
    Classe base para qualquer comparação de arquivo.
    """

    relative_path: Path


@dataclass(slots=True)
class AddedFile(Comparison):
    """
    Arquivo existe apenas no diretório compare.
    """

    compare: FileEntry


@dataclass(slots=True)
class RemovedFile(Comparison):
    """
    Arquivo existe apenas no diretório base.
    """

    base: FileEntry


@dataclass(slots=True)
class ExistingFile(Comparison):
    """
    Arquivo existe em ambos os diretórios.
    """

    base: FileEntry

    compare: FileEntry

    identical: bool

    @property
    def modified(self) -> bool:
        return not self.identical