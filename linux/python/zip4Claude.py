#!/usr/bin/env python3
"""
zip4Claude
==========

Cria uma cópia limpa de um projeto (removendo lixo: diretórios ocultos,
diretórios temporários da linguagem, e arquivos com extensões não
essenciais) e empacota o resultado em um .zip pronto para subir no Claude.

Uso:
    zip4Claude <tipo_projeto> <diretorio> [--keep-ext .cpp .sql] [--keep-file my_file.css] [-o saida.zip]

Exemplo:
    zip4Claude python ./meu_projeto
    zip4Claude python ./meu_projeto --keep-ext .cpp --keep-file config.custom
"""

from __future__ import annotations

import argparse
import shutil
import sys
import zipfile
from pathlib import Path
from typing import Iterable, Set, List


# ---------------------------------------------------------------------------
# Camada GENÉRICA — regras aplicadas a QUALQUER tipo de projeto.
# As subclasses concretas apenas configuram dados (listas/sets), nunca lógica.
# ---------------------------------------------------------------------------
class ProjectCleaner:
    """Regras genéricas de limpeza de projeto.

    Subclasses concretas devem sobrescrever apenas os atributos de classe:
      - ALLOWED_EXTENSIONS : extensões de arquivo que devem ser mantidas
      - TEMP_DIR_PATTERNS  : padrões (glob) de diretórios temporários a remover
      - ALLOWED_FILENAMES  : nomes exatos sempre mantidos (ex.: Makefile, sem extensão)
    """

    ALLOWED_EXTENSIONS: Set[str] = set()
    TEMP_DIR_PATTERNS: List[str] = []
    ALLOWED_FILENAMES: Set[str] = set()

    def __init__(self, keep_extensions: Iterable[str] = (), keep_filenames: Iterable[str] = ()):
        # Regra de exceção: agnóstica de linguagem, fornecida pelo usuário.
        self.keep_extensions = {
            e.lower() if e.startswith(".") else f".{e.lower()}" for e in keep_extensions
        }
        self.keep_filenames = set(keep_filenames)

    def clean(self, root: Path) -> None:
        """Aplica, em ordem, todas as políticas genéricas sobre `root`."""
        self._remove_dot_dirs(root)
        self._remove_temp_dirs(root)
        self._remove_disallowed_files(root)
        self._remove_empty_dirs(root)

    # -- políticas individuais --------------------------------------------

    def _remove_dot_dirs(self, root: Path) -> None:
        """Remove qualquer diretório cujo nome comece com '.' (.git, .env, .vscode...)."""
        for d in list(root.rglob(".*")):
            if d.is_dir():
                shutil.rmtree(d, ignore_errors=True)

    def _remove_temp_dirs(self, root: Path) -> None:
        """Remove diretórios temporários específicos da linguagem (definidos na subclasse)."""
        for pattern in self.TEMP_DIR_PATTERNS:
            for d in list(root.rglob(pattern)):
                if d.is_dir():
                    shutil.rmtree(d, ignore_errors=True)

    def _remove_disallowed_files(self, root: Path) -> None:
        """Remove arquivos cuja extensão não é típica do projeto, respeitando exceções."""
        for f in list(root.rglob("*")):
            if not f.is_file():
                continue
            if f.name in self.keep_filenames or f.name in self.ALLOWED_FILENAMES:
                continue
            ext = f.suffix.lower()
            if ext in self.keep_extensions or ext in self.ALLOWED_EXTENSIONS:
                continue
            f.unlink()

    def _remove_empty_dirs(self, root: Path) -> None:
        """Limpeza final: remove diretórios que ficaram vazios após as etapas acima."""
        for d in sorted(root.rglob("*"), key=lambda p: len(p.parts), reverse=True):
            if d.is_dir() and d.exists() and not any(d.iterdir()):
                d.rmdir()


# ---------------------------------------------------------------------------
# Implementações CONCRETAS — só configuração, sem lógica própria.
# ---------------------------------------------------------------------------
class PythonCleaner(ProjectCleaner):
    ALLOWED_EXTENSIONS = {
        ".py", ".toml", ".yaml", ".yml",".md",
    }
    TEMP_DIR_PATTERNS = [
        "__pycache__", "*.egg-info", "build", "dist",
        ".mypy_cache", ".pytest_cache", ".tox", ".nox",
        "venv", ".venv", "env", ".eggs", ".ipynb_checkpoints",
    ]
    ALLOWED_FILENAMES = {
        "Makefile", "Dockerfile",
    }


# Lista fixa de tipos de projeto suportados.
CLEANERS = {
    "python": PythonCleaner,
}


def get_cleaner(project_type: str, **kwargs) -> ProjectCleaner:
    cls = CLEANERS.get(project_type)
    if cls is None:
        opts = ", ".join(sorted(CLEANERS))
        raise ValueError(f"Tipo de projeto desconhecido: '{project_type}'. Opções: {opts}")
    return cls(**kwargs)


# ---------------------------------------------------------------------------
# Orquestração
# ---------------------------------------------------------------------------
def main() -> None:
    parser = argparse.ArgumentParser(
        prog="zip4Claude",
        description="Empacota um projeto em zip, limpo de tudo que não é essencial, para enviar ao Claude.",
    )
    parser.add_argument("project_type", choices=sorted(CLEANERS.keys()), help="Tipo de projeto")
    parser.add_argument("directory", help="Diretório do projeto a ser zipado")
    parser.add_argument(
        "--keep-ext", nargs="*", default=[], metavar="EXT",
        help="Extensões extras a manter mesmo não sendo típicas (ex: .cpp .sql)",
    )
    parser.add_argument(
        "--keep-file", nargs="*", default=[], metavar="NOME",
        help="Nomes de arquivos exatos a manter (ex: my_file.css)",
    )
    parser.add_argument("-o", "--output", help="Caminho do arquivo de saída (default: <diretorio>.zip ou .txt)")
    parser.add_argument(
        "--format", choices=["zip", "txt"], default="zip",
        help="Formato do pacote final. 'zip' gera um .zip; 'txt' gera um único arquivo "
             "de texto com todos os arquivos concatenados (útil pois o upload do Claude "
             "não aceita .zip). Default: zip.",
    )
    args = parser.parse_args()

    src = Path(args.directory).resolve()
    if not src.is_dir():
        sys.exit(f"Erro: diretório não encontrado: {src}")

    copy_dir = src.parent / f"{src.name}_cp"
    if copy_dir.exists():
        shutil.rmtree(copy_dir)

    print(f"📁 Copiando {src} -> {copy_dir}")
    shutil.copytree(src, copy_dir)

    try:
        cleaner = get_cleaner(args.project_type, keep_extensions=args.keep_ext, keep_filenames=args.keep_file)
    except ValueError as e:
        shutil.rmtree(copy_dir, ignore_errors=True)
        sys.exit(str(e))

    print(f"🧹 Limpando cópia com as regras de '{args.project_type}'...")
    cleaner.clean(copy_dir)

    default_ext = ".zip" if args.format == "zip" else ".txt"
    out_path = Path(args.output).resolve() if args.output else src.parent / f"{src.name}{default_ext}"
    if out_path.exists():
        out_path.unlink()

    print(f"📦 Empacotando em {out_path}")
    if args.format == "zip":
        _pack_zip(copy_dir, src.name, out_path)
    else:
        _pack_txt(copy_dir, src.name, out_path)

    shutil.rmtree(copy_dir, ignore_errors=True)
    print(f"✅ Concluído: {out_path}")


def _pack_zip(copy_dir: Path, project_name: str, out_path: Path) -> None:
    with zipfile.ZipFile(out_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for file in sorted(copy_dir.rglob("*")):
            if file.is_file():
                arcname = Path(project_name) / file.relative_to(copy_dir)
                zf.write(file, arcname)


def _pack_txt(copy_dir: Path, project_name: str, out_path: Path) -> None:
    """Concatena todos os arquivos em um único .txt, com cabeçalho de caminho por arquivo.
    Arquivos binários (não decodificáveis em utf-8) são pulados com um aviso."""
    files = sorted(f for f in copy_dir.rglob("*") if f.is_file())
    with out_path.open("w", encoding="utf-8") as out:
        out.write(f"# Projeto: {project_name}\n")
        out.write(f"# Total de arquivos: {len(files)}\n\n")
        for file in files:
            rel = Path(project_name) / file.relative_to(copy_dir)
            out.write(f"\n{'=' * 80}\n# ARQUIVO: {rel.as_posix()}\n{'=' * 80}\n")
            try:
                out.write(file.read_text(encoding="utf-8"))
            except (UnicodeDecodeError, ValueError):
                out.write(f"[binário/não-texto omitido: {rel.as_posix()}]\n")
            out.write("\n")


if __name__ == "__main__":
    main()
