from pathlib import Path

from .cli import parse_args
from .comparer import compare
from .copier import copy_added_files
from .differ import discover_diff_tools, run_modified_files
from .ignorespec import build_ignore_spec
from .scanner import scan_directory
from .terminal import Terminal


def validate_directory(
    path: Path,
    name: str,
) -> None:

    if not path.exists():
        raise FileNotFoundError(
            f"{name}: '{path}' não existe."
        )

    if not path.is_dir():
        raise NotADirectoryError(
            f"{name}: '{path}' não é um diretório."
        )


def main():

    args = parse_args()

    base = args.base.resolve()
    compare_path = args.compare.resolve()

    validate_directory(base, "Base")
    validate_directory(compare_path, "Compare")

    terminal = Terminal()

    terminal.header("CompareFS")

    terminal.info(f"Base    : {base}")
    terminal.info(f"Compare : {compare_path}")

    #
    # Ignore
    #
    # .git/ é sempre ignorado por padrão (independente de --ignore),
    # a menos que --cmp-dot-git seja informado.
    #

    extra_patterns = [] if args.cmp_dot_git else [".git/"]

    ignore_spec = build_ignore_spec(
        ignore_files=args.ignore or [],
        extra_patterns=extra_patterns,
    )

    if args.ignore:

        terminal.info(
            f"Ignore  : {ignore_spec.pattern_count} padrão(ões) em "
            f"{', '.join(str(path) for path in args.ignore)}"
            + ("" if args.cmp_dot_git else " (+ .git/)")
        )

    elif not args.cmp_dot_git:

        terminal.info("Ignore  : .git/ (padrão)")

    #
    # Scanner
    #

    terminal.section("Criando snapshots")

    snapshot_base = scan_directory(base, ignore_spec)

    snapshot_compare = scan_directory(compare_path, ignore_spec)

    terminal.success(
        "Snapshots criados com sucesso."
    )

    #
    # Comparação
    #

    terminal.section("Comparando diretórios")

    result = compare(
        snapshot_base,
        snapshot_compare,
    )

    terminal.success(
        "Comparação concluída."
    )

    #
    # Etapa 1
    #

    if terminal.confirm(
        "Executar comparação de diretórios?"
    ):

        terminal.show_directories(result)

    #
    # Etapa 2
    #

    if terminal.confirm(
        "Executar comparação de arquivos?"
    ):

        terminal.show_files(result)

        #
        # Etapa 2.1: cópia dos arquivos novos (COMPARE -> BASE)
        #

        copy_added_files(
            result,
            base,
            terminal,
        )

    #
    # Etapa 3.1
    #

    if terminal.confirm(
        "Executar comparação de conteúdo?"
    ):

        terminal.show_content(result)

    #
    # Etapa 3.2
    #

    if result.modified_count:

        if terminal.confirm(
            "Executar diff dos arquivos modificados?"
        ):

            tools = discover_diff_tools()

            if not tools:

                terminal.error(
                    "Nenhuma diff-tool encontrada."
                )

                return

            selected_name = terminal.choose(
                "Escolha a ferramenta de diff",
                [
                    tool.name
                    for tool in tools
                ],
            )

            selected_tool = next(
                tool
                for tool in tools
                if tool.name == selected_name
            )

            run_modified_files(
                result,
                selected_tool,
            )

    terminal.show_summary(result)