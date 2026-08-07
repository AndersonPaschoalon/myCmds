from __future__ import annotations

from pathlib import Path

from comparefs.ignorespec import load_ignore_spec

from .cli import parse_args
from .zipper import create_zip


def validate_repo(repo: Path) -> None:

    if not repo.exists():
        raise FileNotFoundError(
            f"Repositório: '{repo}' não existe."
        )

    if not repo.is_dir():
        raise NotADirectoryError(
            f"Repositório: '{repo}' não é um diretório."
        )


def main() -> None:

    args = parse_args()

    repo = args.repo.resolve()

    validate_repo(repo)

    #
    # Monta a lista de arquivos de ignore: .gitignore da raiz
    # (a menos que --no-gitignore) + arquivos extras via --ignore.
    #

    ignore_files: list[Path] = []

    if not args.no_gitignore:

        root_gitignore = repo / ".gitignore"

        if root_gitignore.exists():
            ignore_files.append(root_gitignore)

    if args.ignore:
        ignore_files.extend(args.ignore)

    ignore_spec = load_ignore_spec(ignore_files) if ignore_files else None

    output = (args.output or Path(f"{repo.name}.zip")).resolve()

    print(f"Repositório : {repo}")
    print(f"Saída       : {output}")

    if ignore_files:
        print(
            "Ignore      : "
            + ", ".join(str(path) for path in ignore_files)
        )
    else:
        print("Ignore      : (nenhum)")

    count = create_zip(repo, output, ignore_spec)

    print(f"Arquivos incluídos: {count}")
    print("Zip criado com sucesso.")
