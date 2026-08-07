from __future__ import annotations

import shutil
from pathlib import Path

from .model import ComparisonResult
from .terminal import Terminal


# =============================================================================
# Cópia de um único arquivo
# =============================================================================


def copy_file(
    base_root: Path,
    relative_path: Path,
    source: Path,
) -> Path:
    """
    Copia um arquivo do COMPARE para o BASE.

    A estrutura de diretórios relativa é preservada, criando
    diretórios intermediários quando necessário.
    """

    destination = base_root / relative_path

    destination.parent.mkdir(parents=True, exist_ok=True)

    shutil.copy2(source, destination)

    return destination


# =============================================================================
# Orquestração (arquivos novos -> BASE)
# =============================================================================


def copy_added_files(
    result: ComparisonResult,
    base_root: Path,
    terminal: Terminal,
) -> None:
    """
    Pergunta e executa a cópia dos arquivos novos (adicionados no
    COMPARE) para o diretório BASE.

    Modos de resposta:

    - "yes" (padrão): pergunta um a um quais arquivos copiar.
      Durante essa pergunta também é possível responder "a" (todos)
      para copiar os arquivos restantes sem mais perguntas, ou "q"
      (sair) para interromper a cópia.
    - "no"  : não copia nenhum arquivo.
    - "all" : copia todos os arquivos novos, sem perguntar.
    """

    added = result.added

    if not added:
        return

    terminal.section("Copiar arquivos novos")

    mode = terminal.ask_copy_mode(
        "Deseja copiar os arquivos novos do COMPARE para o BASE?"
    )

    if mode == "no":
        terminal.info("Nenhum arquivo será copiado.")
        return

    copy_all_remaining = mode == "all"

    copied = 0
    skipped = 0

    for comparison in added:

        relative_path = comparison.relative_path
        source = comparison.compare.absolute_path

        if not copy_all_remaining:

            decision = terminal.ask_copy_item(relative_path)

            if decision == "quit":

                terminal.warning(
                    "Cópia interrompida pelo usuário."
                )

                break

            if decision == "all":
                copy_all_remaining = True

            elif decision == "no":
                skipped += 1
                continue

            # decision == "yes" -> copia normalmente

        destination = copy_file(base_root, relative_path, source)

        terminal.success(f"[copiado] {relative_path} -> {destination}")

        copied += 1

    terminal.blank()

    terminal.info(f"Arquivos copiados  : {copied}")

    if skipped:
        terminal.info(f"Arquivos ignorados : {skipped}")
