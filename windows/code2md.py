import argparse
import fnmatch
import os
from pathlib import Path


def generate_markdown(root_dir, match_patterns, output_file):
    root_path = Path(root_dir).resolve()
    if not output_file.endswith(".md"):
        output_file = output_file + ".md"
    
    print(f"--- Configurações ---")
    print(f"Diretório base: {root_path}")
    print(f"Padrões de busca: {', '.join(match_patterns)}")
    print(f"---------------------\n")

    files_found = 0

    with open(output_file, "w", encoding="utf-8") as f_out:
        for path in root_path.rglob("*"):
            if path.is_file():
                # Verifica se o arquivo bate com QUALQUER um dos padrões da lista
                if any(fnmatch.fnmatch(path.name, p) for p in match_patterns):
                    relative_path = path.relative_to(root_path)
                    
                    print(f"Processando: {relative_path}")
                    
                    try:
                        content = path.read_text(encoding="utf-8")
                        
                        f_out.write(f"{relative_path}\n")
                        f_out.write("```\n")
                        f_out.write(content)
                        f_out.write("\n```\n\n")
                        
                        files_found += 1
                    except Exception as e:
                        print(f"Erro ao ler {relative_path}: {e}")

    print(f"\nConcluído! {files_found} arquivos concatenados em: {output_file}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Concatena arquivos de código em um único Markdown.")
    parser.add_argument("dir", help="Diretório inicial para a varredura")
    parser.add_argument("out", help="Nome do arquivo de saída.")
    
    # O segredo está no action="append"
    parser.add_argument("--match", 
                        action="append", 
                        help="Padrão de busca (pode ser usado várias vezes). Ex: --match *.py --match *.ts")
    
    args = parser.parse_args()
    
    # Define um default caso o usuário não passe nenhum --match
    patterns = args.match if args.match else ["*.py"]
    
    if os.path.isdir(args.dir):
        generate_markdown(args.dir, patterns, args.out)
    else:
        print(f"Erro: O diretório '{args.dir}' não existe.")


