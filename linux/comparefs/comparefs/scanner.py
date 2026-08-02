from __future__ import annotations

from pathlib import Path

from .model import DirectorySnapshot, FileEntry

def iter_directories(snapshot: DirectorySnapshot):
    return sorted(snapshot.directories)


def iter_files(snapshot: DirectorySnapshot):
    return sorted(snapshot.files.keys())


def get_file(snapshot: DirectorySnapshot, relative: Path) -> FileEntry:
    return snapshot.files[relative]

def scan_directory(root: Path) -> DirectorySnapshot:
    """
    Realiza uma varredura recursiva do diretório.

    O snapshot resultante contém:

    - conjunto de diretórios (paths relativos)
    - dicionário de arquivos (path relativo -> FileEntry)

    Nenhum hash é calculado nesta etapa.
    """

    root = root.resolve()

    snapshot = DirectorySnapshot(root=root)

    #
    # Incluímos o diretório raiz.
    # O caminho relativo da raiz é "."
    #
    snapshot.directories.add(Path("."))

    #
    # Percorre todos os arquivos e diretórios.
    #
    for path in sorted(root.rglob("*")):

        relative = path.relative_to(root)

        if path.is_dir():

            snapshot.directories.add(relative)

            continue

        if path.is_file():

            stat = path.stat()

            snapshot.files[relative] = FileEntry(
                relative_path=relative,
                absolute_path=path,
                size=stat.st_size,
                mtime=stat.st_mtime,
            )

    return snapshot

