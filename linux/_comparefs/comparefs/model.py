from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterator, TYPE_CHECKING


if TYPE_CHECKING:
    from .comparisons import (
        AddedFile,
        Comparison,
        ExistingFile,
        RemovedFile,
    )


# =============================================================================
# Scanner
# =============================================================================


@dataclass(slots=True)
class FileEntry:
    """
    Representa um arquivo encontrado durante a varredura.
    """

    relative_path: Path
    absolute_path: Path

    size: int
    mtime: float

    sha256: str | None = None


@dataclass(slots=True)
class DirectorySnapshot:
    """
    Resultado da varredura de um diretório.
    """

    root: Path

    directories: set[Path] = field(default_factory=set)

    files: dict[Path, FileEntry] = field(default_factory=dict)

    @property
    def file_paths(self) -> set[Path]:
        return set(self.files)

    @property
    def directory_paths(self) -> set[Path]:
        return self.directories


# =============================================================================
# Comparison
# =============================================================================


@dataclass(slots=True)
class ComparisonResult:
    """
    Resultado completo da comparação entre dois snapshots.
    """

    added_directories: set[Path] = field(default_factory=set)
    removed_directories: set[Path] = field(default_factory=set)
    common_directories: set[Path] = field(default_factory=set)

    added_files: set[Path] = field(default_factory=set)
    removed_files: set[Path] = field(default_factory=set)
    common_files: set[Path] = field(default_factory=set)

    file_comparisons: dict[Path, Comparison] = field(default_factory=dict)

    # -------------------------------------------------------------------------
    # Inserção
    # -------------------------------------------------------------------------

    def add(self, comparison: Comparison) -> None:
        self.file_comparisons[comparison.relative_path] = comparison

    # -------------------------------------------------------------------------
    # Iteradores
    # -------------------------------------------------------------------------

    @property
    def all(self) -> tuple[Comparison, ...]:

        return tuple(
            self.file_comparisons[path]
            for path in sorted(self.file_comparisons)
        )

    @property
    def added(self) -> tuple[AddedFile, ...]:

        from .comparisons import AddedFile

        return tuple(
            comparison
            for comparison in self.all
            if isinstance(comparison, AddedFile)
        )

    @property
    def removed(self) -> tuple[RemovedFile, ...]:

        from .comparisons import RemovedFile

        return tuple(
            comparison
            for comparison in self.all
            if isinstance(comparison, RemovedFile)
        )

    @property
    def existing(self) -> tuple[ExistingFile, ...]:

        from .comparisons import ExistingFile

        return tuple(
            comparison
            for comparison in self.all
            if isinstance(comparison, ExistingFile)
        )

    @property
    def modified(self) -> tuple[ExistingFile, ...]:

        return tuple(
            comparison
            for comparison in self.existing
            if comparison.modified
        )

    @property
    def identical(self) -> tuple[ExistingFile, ...]:

        return tuple(
            comparison
            for comparison in self.existing
            if comparison.identical
        )

    # -------------------------------------------------------------------------
    # Iteradores explícitos
    # -------------------------------------------------------------------------

    def iter_all(self) -> Iterator[Comparison]:
        yield from self.all

    def iter_existing(self) -> Iterator[ExistingFile]:
        yield from self.existing

    def iter_modified(self) -> Iterator[ExistingFile]:
        yield from self.modified

    def iter_identical(self) -> Iterator[ExistingFile]:
        yield from self.identical

    def iter_added(self) -> Iterator[AddedFile]:
        yield from self.added

    def iter_removed(self) -> Iterator[RemovedFile]:
        yield from self.removed

    # -------------------------------------------------------------------------
    # Estatísticas
    # -------------------------------------------------------------------------

    @property
    def comparison_count(self) -> int:
        return len(self.file_comparisons)

    @property
    def added_count(self) -> int:
        return len(self.added)

    @property
    def removed_count(self) -> int:
        return len(self.removed)

    @property
    def modified_count(self) -> int:
        return len(self.modified)

    @property
    def identical_count(self) -> int:
        return len(self.identical)

    # -------------------------------------------------------------------------
    # Paths
    # -------------------------------------------------------------------------

    @property
    def modified_paths(self) -> tuple[Path, ...]:

        return tuple(
            comparison.relative_path
            for comparison in self.modified
        )

    @property
    def identical_paths(self) -> tuple[Path, ...]:

        return tuple(
            comparison.relative_path
            for comparison in self.identical
        )

    @property
    def added_paths(self) -> tuple[Path, ...]:

        return tuple(
            comparison.relative_path
            for comparison in self.added
        )

    @property
    def removed_paths(self) -> tuple[Path, ...]:

        return tuple(
            comparison.relative_path
            for comparison in self.removed
        )