# tut
 
Classe LaTeX para quem dá tutoria, monitoria ou aula e prepara o próprio material.
 
Você escreve cada questão uma vez, com dicas, resposta e resolução. Uma compilação gera **dois PDFs**:
a folha do aluno e a versão resolvida.
 
![Folha do aluno, a mesma folha resolvida e notas de aula](docs/img/preview.png)
 
📖 **[Manual completo (PDF)](docs/manual.pdf)**
 
## O que ela faz
 
| Opção | Documento |
|---|---|
| `worksheet` | Folha para o aluno resolver e o tutor comentar, uma questão por folha |
| `guide` | Roteiro para a sessão, com dicas e gabarito em outra página |
| `list` | Lista de exercícios, com dicas e gabarito no fim |
| `notes` | Notas de aula, com caixas e as questões que serão trabalhadas |
 
E também:
 
- notas que copiam os enunciados direto dos roteiros, sem repetir texto;
- escala, setas e eixos padronizados para figuras em TikZ, com o
  [`tikzphysics`](https://ctan.org/pkg/tikzphysics) já carregado;
- paleta com combinações que pessoas com daltonismo distinguem;
- bibliografia com `biblatex` e `biber`, opcional.
 
## Exemplo
 
```latex
\documentclass[guide]{tut}
 
\docnumber{1}
\title{Energia}
 
\begin{document}
\maketitle
 
\begin{question}[Queda livre]
  Uma pedra cai do repouso de uma altura $h$. Com que velocidade chega ao chão?
  \tip{O que se conserva?}
  \answer{$v=\sqrt{2gh}$}
  \begin{solution}
    Pela conservação da energia, $mgh=\frac12mv^2$.
  \end{solution}
\end{question}
 
\end{document}
```
 
## Como usar
 
1. Baixe ou clone este repositório.
2. Ponha sua disciplina, seu nome e o período em `class/tut-config.tex`.
3. Na raiz do projeto, compile um exemplo:
 
   ```sh
   latexmk examples/guide.tex
   ```
 
Saem `guide.pdf` e `guide-solution.pdf` na pasta `examples/`. Para criar outra pasta de documentos,
copie para ela o `examples/latexmkrc`.
 
### Requisitos
 
- TeX Live ou MiKTeX atualizado, com **LuaLaTeX** e `latexmk`. Não funciona com pdfLaTeX.
- `tikzphysics`, no CTAN desde agosto de 2026. Se faltar, atualize a distribuição ou
  [baixe o pacote](https://ctan.org/pkg/tikzphysics).
- `biber`, só para bibliografia.
 
## Pastas
 
| Pasta | Conteúdo |
|---|---|
| `class/` | A classe e seus arquivos |
| `bib/` | Referências |
| `examples/` | Um exemplo de cada tipo, com os PDFs |
| `docs/` | Manual e seu código-fonte |
 
> **Antes de publicar o seu material:** o `.tex` contém as resoluções, mesmo que você só divulgue o PDF
> do aluno. Guarde em um repositório privado o que os alunos não devem ver.
 
## Contribuir
 
Encontrou um erro ou tem uma sugestão? Abra uma *issue*. Se for um erro, mande o menor `.tex` que o
reproduz e o arquivo `.log`.
 
## Licença
 
[MIT](LICENSE) © 2027 Timóteo Fassoni. Os pacotes que a classe carrega têm licenças próprias.
 
