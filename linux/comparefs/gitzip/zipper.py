from __future__ import annotations

import os
import zipfile
from pathlib import Path
from typing import Optional

from comparefs.ignorespec import IgnoreSpec

#
# O diretório .git/ é sempre excluído, mesmo sem ignore_spec.
#
ALWAYS_IGNORED_DIRS = {".git"}


def create_zip(
    repo: Path,
    output: Path,
    ignore_spec: Optional[IgnoreSpec] = None,
) -> int:
    """
    Cria um arquivo .zip a partir do conteúdo de `repo`.

    Diretórios e arquivos que casem com `ignore_spec` são
    excluídos (e diretórios ignorados não são percorridos).

    Retorna a quantidade de arquivos incluídos no zip.
    """

    output.parent.mkdir(parents=True, exist_ok=True)

    count = 0

    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as archive:

        for current_dir, dirnames, filenames in os.walk(repo):

            current_path = Path(current_dir)

            kept_dirnames = []

            for dirname in sorted(dirnames):

                if dirname in ALWAYS_IGNORED_DIRS:
                    continue

                dir_path = current_path / dirname
                relative = dir_path.relative_to(repo)

                if ignore_spec and ignore_spec.is_ignored(relative, is_dir=True):
                    continue

                kept_dirnames.append(dirname)

            dirnames[:] = kept_dirnames

            for filename in sorted(filenames):

                file_path = current_path / filename
                relative = file_path.relative_to(repo)

                if ignore_spec and ignore_spec.is_ignored(relative, is_dir=False):
                    continue

                archive.write(file_path, arcname=str(relative))

                count += 1

    return count
