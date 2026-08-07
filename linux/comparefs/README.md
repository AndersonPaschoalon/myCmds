# CompareFS

Ferramenta para comparação de dois diretórios, com apoio na aplicação
de patches (cópia de arquivos novos e diff interativo de arquivos
modificados).

O primeiro diretório informado é considerado **BASE**.
O segundo diretório é considerado **COMPARE**.

## Uso

```bash
python run.py BASE COMPARE
```

### Etapas

1. **Diretórios** — verde (adicionados no COMPARE), branco (em ambos),
   vermelho (removidos no COMPARE)
2. **Arquivos** — mesma lógica de cores acima
3. **Conteúdo** — verde (novos), amarelo (modificados), branco
   (idênticos), vermelho (removidos)
4. **Diff interativo** — usando meld, VS Code, vimdiff, nvim ou diff

### Ignorando arquivos e diretórios (`--ignore`)

Aceita um ou mais arquivos com sintaxe estilo `.gitignore`
(`.gitignore`, `.dockerignore`, ou qualquer variante equivalente).
Tudo que casar com os padrões é excluído da comparação, dos dois
lados (BASE e COMPARE), e diretórios ignorados não são nem
percorridos.

```bash
python run.py BASE COMPARE --ignore .gitignore
python run.py BASE COMPARE --ignore .gitignore --ignore .dockerignore
```

### Copiando arquivos novos

Depois de exibir os arquivos adicionados no COMPARE (e antes da
comparação de conteúdo), a ferramenta pergunta se você deseja copiar
os arquivos novos para o BASE:

```
Deseja copiar os arquivos novos do COMPARE para o BASE?
  [Y] Sim - perguntar arquivo por arquivo (padrão)
  [N] Não - não copiar nenhum arquivo
  [A] Sim para todos - copiar sem perguntar
```

No modo "arquivo por arquivo", cada pergunta também aceita `a` (copiar
todos os restantes sem perguntar novamente) ou `q` (interromper a
cópia).

## git-zip (bônus)

Ferramenta independente para empacotar um repositório em `.zip`,
ignorando automaticamente o que estiver no `.gitignore` da raiz
(o diretório `.git/` é sempre excluído).

```bash
python git_zip.py REPOSITORIO
python git_zip.py REPOSITORIO -o release.zip
python git_zip.py REPOSITORIO --ignore .dockerignore
python git_zip.py REPOSITORIO --no-gitignore --ignore custom.ignore
```

> Apenas o `.gitignore` da raiz é lido automaticamente; arquivos
> `.gitignore` em subdiretórios não são considerados — combine-os
> manualmente via `--ignore` se precisar.

Para usar como comando `git-zip` no PATH, torne o arquivo executável
e crie um link simbólico com esse nome:

```bash
chmod +x git_zip.py
ln -s "$(pwd)/git_zip.py" /usr/local/bin/git-zip
```

## Dependências

- Python 3.11+ (usa `match`/`case` e `X | None`)
- [`pathspec`](https://pypi.org/project/pathspec/) — usado para
  interpretar os padrões estilo `.gitignore` em `--ignore`
