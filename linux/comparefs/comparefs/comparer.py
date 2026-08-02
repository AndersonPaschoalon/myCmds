from __future__ import annotations

from .comparisons import (
    AddedFile,
    ExistingFile,
    RemovedFile,
)
from .model import ComparisonResult, DirectorySnapshot
from .utils import compare_sets, files_are_equal


def compare(
    base: DirectorySnapshot,
    compare: DirectorySnapshot,
) -> ComparisonResult:
    """
    Compara dois snapshots de diretório.
    """

    result = ComparisonResult()

    _compare_directories(base, compare, result)
    _compare_files(base, compare, result)
    _compare_contents(base, compare, result)

    return result


# =============================================================================
# Estrutura
# =============================================================================


def _compare_directories(
    base: DirectorySnapshot,
    compare: DirectorySnapshot,
    result: ComparisonResult,
) -> None:

    (
        result.added_directories,
        result.removed_directories,
        result.common_directories,
    ) = compare_sets(
        base.directory_paths,
        compare.directory_paths,
    )


def _compare_files(
    base: DirectorySnapshot,
    compare: DirectorySnapshot,
    result: ComparisonResult,
) -> None:

    (
        result.added_files,
        result.removed_files,
        result.common_files,
    ) = compare_sets(
        base.file_paths,
        compare.file_paths,
    )


# =============================================================================
# Conteúdo
# =============================================================================


def _compare_contents(
    base: DirectorySnapshot,
    compare: DirectorySnapshot,
    result: ComparisonResult,
) -> None:

    #
    # Arquivos adicionados
    #

    for relative in sorted(result.added_files):

        result.add(
            AddedFile(
                relative_path=relative,
                compare=compare.files[relative],
            )
        )

    #
    # Arquivos removidos
    #

    for relative in sorted(result.removed_files):

        result.add(
            RemovedFile(
                relative_path=relative,
                base=base.files[relative],
            )
        )

    #
    # Arquivos existentes
    #

    for relative in sorted(result.common_files):

        base_file = base.files[relative]
        compare_file = compare.files[relative]

        identical = files_are_equal(
            base_file.absolute_path,
            compare_file.absolute_path,
        )

        result.add(
            ExistingFile(
                relative_path=relative,
                base=base_file,
                compare=compare_file,
                identical=identical,
            )
        )