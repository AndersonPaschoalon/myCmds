from __future__ import annotations

import os
from pathlib import Path
from typing import Optional

from .ignorespec import IgnoreSpec
from .model import DirectorySnapshot, FileEntry

def iter_directories(snapshot: DirectorySnapshot):
    return sorted(snapshot.directories)


def iter_files(snapshot: DirectorySnapshot):
    return sorted(snapshot.files.keys())


def get_file(snapshot: DirectorySnapshot, relative: Path) -> FileEntry:
    return snapshot.files[relative]

def scan_directory(
    root: Path,
    ignore_spec: Optional[IgnoreSpec] = None,
) -> DirectorySnapshot:
    """
    Realiza uma varredura recursiva do diretório.

    O snapshot resultante contém:

    - conjunto de diretórios (paths relativos)
    - dicionário de arquivos (path relativo -> FileEntry)

    Nenhum hash é calculado nesta etapa.

    Caso `ignore_spec` seja informado, diretórios e arquivos que
    casem com os padrões (estilo .gitignore) são excluídos do
    snapshot. Diretórios ignorados não são percorridos, portanto
    nada dentro deles é incluído.
    """

    root = root.resolve()

    snapshot = DirectorySnapshot(root=root)

    #
    # Incluímos o diretório raiz.
    # O caminho relativo da raiz é "."
    #
    snapshot.directories.add(Path("."))

    #
    # Percorre a árvore com os.walk (topdown), permitindo remover
    # diretórios ignorados de `dirnames` antes de descer neles.
    #
    for current_dir, dirnames, filenames in os.walk(root):

        current_path = Path(current_dir)

        kept_dirnames = []

        for dirname in sorted(dirnames):

            dir_path = current_path / dirname
            relative = dir_path.relative_to(root)

            if ignore_spec and ignore_spec.is_ignored(relative, is_dir=True):
                continue

            kept_dirnames.append(dirname)

            snapshot.directories.add(relative)

        #
        # Atualiza dirnames "in place": é assim que se instrui
        # o os.walk a não descer nos diretórios removidos.
        #
        dirnames[:] = kept_dirnames

        for filename in sorted(filenames):

            file_path = current_path / filename
            relative = file_path.relative_to(root)

            if ignore_spec and ignore_spec.is_ignored(relative, is_dir=False):
                continue

            stat = file_path.stat()

            snapshot.files[relative] = FileEntry(
                relative_path=relative,
                absolute_path=file_path,
                size=stat.st_size,
                mtime=stat.st_mtime,
            )

    return snapshot
