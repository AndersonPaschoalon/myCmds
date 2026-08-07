from __future__ import annotations

from collections.abc import Iterable, Sequence
from pathlib import Path

from .comparisons import AddedFile, ExistingFile, RemovedFile
from .model import ComparisonResult
from .utils import separator, sorted_paths, single_separator


class Terminal:

    RESET = "\033[0m"

    BLACK = "\033[30m"
    RED = "\033[31m"
    GREEN = "\033[32m"
    YELLOW = "\033[33m"
    BLUE = "\033[34m"
    MAGENTA = "\033[35m"
    CYAN = "\033[36m"
    WHITE = "\033[37m"

    BOLD = "\033[1m"

    # =========================================================================
    # Formatação
    # =========================================================================

    def color(self, text: str, color: str) -> str:
        return f"{color}{text}{self.RESET}"

    def bold(self, text: str) -> str:
        return f"{self.BOLD}{text}{self.RESET}"

    # =========================================================================
    # Impressão
    # =========================================================================

    def line(self) -> None:
        print(separator())

    def blank(self) -> None:
        print()

    def header(self, title: str) -> None:
        print()
        self.line()
        print(single_separator()*2 , self.bold(title))
        self.line()

    def section(self, title: str) -> None:
        print()
        print()
        print(single_separator()*2, self.bold(title))
        print("-" * len(title))

    def info(self, text: str) -> None:
        print(text)

    def success(self, text: str) -> None:
        print(self.color(text, self.GREEN))

    def warning(self, text: str) -> None:
        print(self.color(text, self.YELLOW))

    def error(self, text: str) -> None:
        print(self.color(text, self.RED))

    # =========================================================================
    # Entrada do usuário
    # =========================================================================

    def confirm(
        self,
        message: str,
        default: bool = True,
    ) -> bool:

        suffix = "[Y/n]" if default else "[y/N]"

        while True:

            answer = input(f"{message} {suffix} ").strip().lower()

            if answer == "":
                return default

            if answer in ("y", "yes", "s", "sim"):
                return True

            if answer in ("n", "no", "nao", "não"):
                return False

    def ask_copy_mode(self, message: str) -> str:
        """
        Pergunta o modo de cópia dos arquivos novos.

        Retorna um de: "yes" (perguntar arquivo por arquivo),
        "no" (não copiar nada) ou "all" (copiar tudo, sem perguntar).
        """

        print(message)
        print(f"  {self.bold('[Y]')} Sim - perguntar arquivo por arquivo (padrão)")
        print(f"  {self.bold('[N]')} Não - não copiar nenhum arquivo")
        print(f"  {self.bold('[A]')} Sim para todos - copiar sem perguntar")

        while True:

            answer = input("> ").strip().lower()

            if answer in ("", "y", "yes", "s", "sim"):
                return "yes"

            if answer in ("n", "no", "nao", "não"):
                return "no"

            if answer in ("a", "all", "todos", "yesall", "yes-all"):
                return "all"

    def ask_copy_item(self, path: Path) -> str:
        """
        Pergunta se um arquivo específico deve ser copiado.

        Usado dentro do modo "perguntar arquivo por arquivo".

        Retorna um de: "yes", "no", "all" ou "quit".
        """

        suffix = "[Y/n/a=todos/q=sair]"

        while True:

            answer = input(
                f"Copiar '{path}'? {suffix} "
            ).strip().lower()

            if answer in ("", "y", "yes", "s", "sim"):
                return "yes"

            if answer in ("n", "no", "nao", "não"):
                return "no"

            if answer in ("a", "all", "todos"):
                return "all"

            if answer in ("q", "quit", "sair"):
                return "quit"

    def choose(
        self,
        title: str,
        options: Sequence[str],
    ) -> str:

        self.section(title)

        for index, option in enumerate(options, start=1):
            print(f"{index:2d}) {option}")

        while True:

            answer = input("> ").strip()

            try:
                option = int(answer)
            except ValueError:
                continue

            if 1 <= option <= len(options):
                return options[option - 1]

    # =========================================================================
    # Helpers
    # =========================================================================

    def _print(
        self,
        prefix: str,
        path: Path,
        color: str,
    ) -> None:

        print(
            self.color(
                f"{prefix} {path}",
                color,
            )
        )

    def _print_paths(
        self,
        paths: Iterable[Path],
        prefix: str,
        color: str,
    ) -> None:

        for path in sorted_paths(paths):
            self._print(prefix, path, color)

    def _show_collection(
        self,
        title: str,
        added: Iterable[Path],
        common: Iterable[Path],
        removed: Iterable[Path],
    ) -> None:

        self.section(title)

        self._print_paths(
            added,
            "[+]",
            self.GREEN,
        )

        self._print_paths(
            common,
            "[ ]",
            self.WHITE,
        )

        self._print_paths(
            removed,
            "[-]",
            self.RED,
        )

    # =========================================================================
    # Comparações
    # =========================================================================

    def show_directories(
        self,
        result: ComparisonResult,
    ) -> None:

        self._show_collection(
            "Comparação de diretórios",
            result.added_directories,
            result.common_directories,
            result.removed_directories,
        )

    def show_files(
        self,
        result: ComparisonResult,
    ) -> None:

        self._show_collection(
            "Comparação de arquivos",
            result.added_files,
            result.common_files,
            result.removed_files,
        )

    def show_content(
        self,
        result: ComparisonResult,
    ) -> None:

        self.section("Comparação de conteúdo")

        for comparison in result.iter_all():

            match comparison:

                case AddedFile():

                    self._print(
                        "[+]",
                        comparison.relative_path,
                        self.GREEN,
                    )

                case RemovedFile():

                    self._print(
                        "[-]",
                        comparison.relative_path,
                        self.RED,
                    )

                case ExistingFile(identical=True):

                    self._print(
                        "[=]",
                        comparison.relative_path,
                        self.WHITE,
                    )

                case ExistingFile(identical=False):

                    self._print(
                        "[~]",
                        comparison.relative_path,
                        self.YELLOW,
                    )

    # =========================================================================
    # Estatísticas
    # =========================================================================

    def show_summary(
        self,
        result: ComparisonResult,
    ) -> None:

        self.section("Resumo")

        print(f"Diretórios adicionados : {len(result.added_directories)}")
        print(f"Diretórios removidos   : {len(result.removed_directories)}")
        print()

        print(f"Arquivos adicionados   : {result.added_count}")
        print(f"Arquivos removidos     : {result.removed_count}")
        print(f"Arquivos modificados   : {result.modified_count}")
        print(f"Arquivos idênticos     : {result.identical_count}")