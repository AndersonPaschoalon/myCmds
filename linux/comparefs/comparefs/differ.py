from __future__ import annotations

import subprocess
from abc import ABC, abstractmethod
from pathlib import Path

from .comparisons import ExistingFile
from .model import ComparisonResult
from .utils import command_exists


# =============================================================================
# Base class
# =============================================================================


class DiffTool(ABC):
    """
    Interface comum para ferramentas de diff.
    """

    name: str
    executable: str

    gui: bool = False

    @classmethod
    def available(cls) -> bool:
        return command_exists(cls.executable)

    @abstractmethod
    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:
        """
        Retorna o comando a ser executado.
        """

    def run(
        self,
        base: Path,
        compare: Path,
    ) -> None:

        subprocess.run(
            self.command(base, compare),
            check=False,
        )


# =============================================================================
# Implementações
# =============================================================================


class MeldDiffTool(DiffTool):

    name = "Meld"
    executable = "meld"

    gui = True

    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:

        return [
            "meld",
            str(base),
            str(compare),
        ]


class VSCodeDiffTool(DiffTool):

    name = "Visual Studio Code"
    executable = "code"

    gui = True

    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:

        return [
            "code",
            "--wait",
            "--diff",
            str(base),
            str(compare),
        ]


class DiffCommandTool(DiffTool):

    name = "diff"
    executable = "diff"

    gui = False

    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:

        return [
            "diff",
            "-u",
            str(base),
            str(compare),
        ]


class VimDiffTool(DiffTool):

    name = "Vim Diff"
    executable = "vimdiff"

    gui = False

    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:

        return [
            "vimdiff",
            str(base),
            str(compare),
        ]


class NeoVimDiffTool(DiffTool):

    name = "Neovim Diff"
    executable = "nvim"

    gui = False

    def command(
        self,
        base: Path,
        compare: Path,
    ) -> list[str]:

        return [
            "nvim",
            "-d",
            str(base),
            str(compare),
        ]


# =============================================================================
# Registry
# =============================================================================


DIFF_TOOLS: tuple[DiffTool, ...] = (
    MeldDiffTool(),
    VSCodeDiffTool(),
    VimDiffTool(),
    NeoVimDiffTool(),
    DiffCommandTool(),
)


def discover_diff_tools() -> list[DiffTool]:
    """
    Retorna as ferramentas disponíveis no sistema.
    """

    return [
        tool
        for tool in DIFF_TOOLS
        if tool.available()
    ]


# =============================================================================
# Execução
# =============================================================================


def run_diff(
    comparison: ExistingFile,
    tool: DiffTool,
) -> None:
    """
    Executa diff entre dois arquivos existentes.

    Deve receber apenas arquivos que existem
    em ambos os diretórios.
    """

    tool.run(
        comparison.base.absolute_path,
        comparison.compare.absolute_path,
    )


def run_modified_files(
    result: ComparisonResult,
    tool: DiffTool,
) -> None:
    """
    Executa diff em todos os arquivos modificados.
    """

    for comparison in result.modified:

        run_diff(
            comparison,
            tool,
        )