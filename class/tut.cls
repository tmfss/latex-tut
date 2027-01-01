%% tut.cls -- folhas, listas, guias e notas de aula para tutoria
%% Requer LuaLaTeX. Uso: \documentclass[worksheet|list|guide|notes]{tut}
\NeedsTeXFormat{LaTeX2e}[2022-06-01]
\ProvidesClass{tut}[2027/01/01 v0.3 Material de tutoria]

% =====================================================================
% 1. OPÇÕES
% =====================================================================
%   worksheet  uma questão por folha: resolução | comentários
%   list       lista numerada, com gabarito no fim
%   guide      guia para a sessão, com dicas e gabarito em outra página
%   notes      notas de aula (única opção que carrega o tcolorbox)
%   solution   força a versão com resoluções. Normalmente não é preciso:
%              a classe a ativa quando o nome do PDF termina em -solution
%   plot       carrega o pgfplots
%   bib        carrega o biblatex com biber
% Qualquer outra opção (12pt, a5paper...) vai para a classe article.
\ExplSyntaxOn
\str_new:N  \g__tut_type_str
\bool_new:N \g__tut_solution_bool
\bool_new:N \g__tut_plot_bool
\bool_new:N \g__tut_bib_bool

\clist_map_inline:nn { worksheet, list, guide, notes }
  { \DeclareOption {#1} { \str_gset:Nn \g__tut_type_str {#1} } }
\DeclareOption { solution } { \bool_gset_true:N \g__tut_solution_bool }
\DeclareOption { plot }     { \bool_gset_true:N \g__tut_plot_bool }
\DeclareOption { bib }      { \bool_gset_true:N \g__tut_bib_bool }
\DeclareOption* { \PassOptionsToClass { \CurrentOption } { article } }
\ProcessOptions \relax

\sys_if_engine_luatex:F
  { \ClassError { tut } { Compile~com~LuaLaTeX } { Use~latexmk~com~o~latexmkrc~do~projeto. } }
\str_if_empty:NT \g__tut_type_str
  {
    \ClassError { tut } { Falta~o~tipo~de~documento }
      { Use~worksheet,~list,~guide~ou~notes~nas~opcoes.~Vou~seguir~com~list. }
    \str_gset:Nn \g__tut_type_str { list }
  }
\str_if_eq:eeT { \str_range:Nnn \c_sys_jobname_str { -9 } { -1 } } { -solution }
  { \bool_gset_true:N \g__tut_solution_bool }

% Atalhos internos: \__tut_type:nTF {notes}{sim}{não}
\prg_new_protected_conditional:Npnn \__tut_type:n #1 { T, F, TF }
  { \str_if_eq:VnTF \g__tut_type_str {#1} { \prg_return_true: } { \prg_return_false: } }
\ExplSyntaxOff

\LoadClass[a4paper,11pt]{article}

% =====================================================================
% 2. PACOTES E FONTES
% =====================================================================
\RequirePackage[margin=2.2cm]{geometry}
\RequirePackage[brazilian,shorthands=off]{babel} % sem " ativo, que quebra o TikZ
\RequirePackage{csquotes}
\RequirePackage{indentfirst}
\RequirePackage{amsmath}            % sempre antes do unicode-math
\RequirePackage{unicode-math}
\setmainfont{NewCM10-Regular.otf}[
  BoldFont = NewCM10-Bold.otf, ItalicFont = NewCM10-Italic.otf,
  BoldItalicFont = NewCM10-BoldItalic.otf]
\setsansfont{NewCMSans10-Regular.otf}[
  BoldFont = NewCMSans10-Bold.otf, ItalicFont = NewCMSans10-Oblique.otf,
  BoldItalicFont = NewCMSans10-BoldOblique.otf]
\setmonofont{NewCMMono10-Regular.otf}[
  BoldFont = NewCMMono10-Bold.otf, ItalicFont = NewCMMono10-Italic.otf,
  BoldItalicFont = NewCMMono10-BoldOblique.otf]
\setmathfont{NewCMMath-Regular.otf}
\RequirePackage{microtype}
\RequirePackage{enumitem}
\RequirePackage{paracol}
\RequirePackage{needspace}
\RequirePackage{xcolor}
\RequirePackage{tikz}
\usetikzlibrary{babel,calc,arrows.meta,angles,quotes,patterns,positioning}

\ExplSyntaxOn
\bool_if:NT \g__tut_plot_bool
  {
    \RequirePackage { pgfplots }
    \pgfplotsset { compat = 1.18, lua~backend = true }
  }
\bool_if:NT \g__tut_bib_bool
  { \RequirePackage [ backend = biber, style = numeric, sorting = nyt ] { biblatex } }
\__tut_type:nT { notes }
  {
    \RequirePackage { luacolor }     % mantém a cor quando uma caixa quebra de página
    \RequirePackage [ skins, breakable, theorems ] { tcolorbox }
  }
\ExplSyntaxOff

\RequirePackage{tikzphysics}
\RequirePackage{tut-tikz}           % escala, setas e eixos; depois do tikzphysics
\RequirePackage[hidelinks]{hyperref}

\tikzset{
  every block/.style  = {minimum width=1cm, minimum height=1cm, fill=white},
  every pulley/.style = {minimum size=1cm, fill=white},
  every spring/.style = {pre length=3mm, post length=3mm,
                         amplitude=2mm, segment length=2mm},
}

% =====================================================================
% 3. PALETA
% =====================================================================
% Atenção: red, green, blue, yellow, orange e pink substituem as cores do
% xcolor de mesmo nome. Pares seguros para daltônicos: ver o README.
\definecolor{red}{HTML}{FF0030}
\definecolor{green}{HTML}{01AD34}
\definecolor{blue}{HTML}{2076FE}
\definecolor{yellow}{HTML}{FFB000}
\definecolor{orange}{HTML}{FE6100}
\definecolor{pink}{HTML}{DC267F}
\definecolor{lavanda}{HTML}{785EF0}
\definecolor{lightblue}{HTML}{648FFF}
\definecolor{darkblue}{HTML}{0E1758}
\definecolor{darkred}{HTML}{4B0000}
\definecolor{accentcolor}{HTML}{696969}
% Cor de tudo o que a versão -solution acrescenta (e do ambiente solution).
% Dentro de uma figura, qualquer outra cor continua valendo.
\colorlet{solutioncolor}{darkred}

% Figura ao lado do texto:
% \begin{sidefigure}[0.35]{\begin{tikzpicture}...\end{tikzpicture}} texto \end{sidefigure}
\NewDocumentEnvironment{sidefigure}{O{0.35} +m}
  {\par\medskip\noindent
   \begin{minipage}[c]{#1\linewidth}\centering #2\end{minipage}\hfill
   \begin{minipage}[c]{\dimexpr\linewidth-#1\linewidth-1.2em\relax}%
   \setlength{\parindent}{1.5em}\noindent\ignorespaces}
  {\end{minipage}\par\medskip}

% =====================================================================
% 4. TÍTULO
% =====================================================================
%   \course{FIS 097}  \docnumber{1}  \title{Vetores}  \author{...}  \date{...}
% O \maketitle monta "FIS 097 -- Notas de aula 1 -- Vetores" conforme o tipo.
% \doctype{...} troca o nome do tipo ("Notas de aula", "Roteiro Sessão"...).
% Autor e data aparecem só em notes. Valores comuns: class/tut-config.tex.
\newcommand\@course{}
\newcommand\@docnumber{}
\newcommand\@doctype{}
\NewDocumentCommand\course{m}{\gdef\@course{#1}}
\NewDocumentCommand\docnumber{m}{\gdef\@docnumber{#1}}
\NewDocumentCommand\doctype{m}{\gdef\@doctype{#1}}
\title{}\author{}\date{}
\raggedbottom

\ExplSyntaxOn
\str_case:Vn \g__tut_type_str
  {
    { worksheet } { \doctype { Roteiro } }
    { guide }     { \doctype { Roteiro~Sessão } }
    { list }      { \doctype { Lista~de~exercícios } }
    { notes }     { \doctype { Notas~de~aula } }
  }
\__tut_type:nTF { worksheet } { \pagestyle { empty } } { \pagestyle { plain } }

\seq_new:N \l__tut_title_seq
\cs_new_protected:Npn \__tut_title_add:n #1
  { \tl_if_blank:eF {#1} { \seq_put_right:Nn \l__tut_title_seq {#1} } }
\cs_new_protected:Npn \__tut_title_line:n #1
  { \tl_if_blank:eF {#1} { \vspace { .1cm } { \large #1 \par } } }

\cs_new_protected:Npn \__tut_solution_title:
  { \textcolor { solutioncolor } { \textbf { Resolução } } }

\RenewDocumentCommand \maketitle { }
  {
    \seq_clear:N \l__tut_title_seq
    \__tut_title_add:n { \@course }
    \tl_if_blank:eTF { \@docnumber }
      { \__tut_title_add:n { \@doctype } }
      { \__tut_title_add:n { \@doctype \  \@docnumber } }
    \__tut_title_add:n { \@title }
    \hypersetup { pdftitle = { \@title }, pdfauthor = { \@author } }
    \begin{center}
      { \Large \textbf { \seq_use:Nn \l__tut_title_seq { \ --\  } } \par }
      \__tut_type:nT { notes }
        { \__tut_title_line:n { \@author } \__tut_title_line:n { \@date } }
      \bool_lazy_and:nnT
        { \g__tut_solution_bool } { ! \str_if_eq_p:Vn \g__tut_type_str { notes } }
        { \__tut_type:nF { worksheet } { \__tut_title_line:n { \__tut_solution_title: } } }
    \end{center}
    \__tut_type:nTF { worksheet }
      {
        \vspace { .1cm }
        \bool_if:NTF \g__tut_solution_bool
          { \noindent \hfil { \large \__tut_solution_title: } \hfil \par }
          {
            \noindent \textbf { Nome:~ } \rule { .54\linewidth } { .3pt } \hfill
            \textbf { Matrícula:~ } \rule { .22\linewidth } { .3pt } \par
          }
        \vspace { .4cm }
      }
      { \vspace { .3cm } }
  }
\ExplSyntaxOff

% =====================================================================
% 5. QUESTÕES
% =====================================================================
%   \begin{question}[título opcional]
%     Enunciado
%     \tip{...}  \answer{...}  \comment{...}         todos opcionais
%     \begin{solution} ... \end{solution}            opcional
%   \end{question}
% As peças são guardadas e só são impressas no fim da questão, no fim do
% documento ou em lugar nenhum, conforme o tipo e a versão.
\newcounter{question}
\ExplSyntaxOn
\seq_new:N  \g__tut_tip_seq        % peças da questão atual
\seq_new:N  \g__tut_comment_seq
\tl_new:N   \g__tut_answer_tl
\tl_new:N   \g__tut_solution_tl
\seq_new:N  \g__tut_all_tips_seq   % acumulados: {número}{conteúdo}
\seq_new:N  \g__tut_all_answers_seq
\tl_new:N   \l__tut_items_tl
\bool_new:N \g__tut_first_bool
\bool_gset_true:N \g__tut_first_bool
\tl_const:Nn \c__tut_column_tl { 0.47 }   % largura de cada coluna da worksheet
\dim_new:N  \l__tut_rest_dim
\bool_new:N \l__tut_inside_bool           % estamos dentro de uma question?
\bool_new:N \g__tut_numbered_bool         % as questões têm número?
\int_new:N  \g__tut_source_int            % quantos \questionsfrom já houve
\__tut_type:nTF { worksheet }
  { \bool_gset_false:N \g__tut_numbered_bool }
  { \bool_gset_true:N  \g__tut_numbered_bool }
\AtBeginDocument { \cs_set:Npn \theHquestion { \int_use:N \g__tut_source_int . \arabic { question } } }

\cs_new_protected:Npn \__tut_clear:
  {
    \seq_gclear:N \g__tut_tip_seq
    \seq_gclear:N \g__tut_comment_seq
    \tl_gclear:N  \g__tut_answer_tl
    \tl_gclear:N  \g__tut_solution_tl
  }

% \tip, \comment e \answer só existem dentro de question
\NewDocumentCommand \__tut_tip:     { +m } { \seq_gput_right:Nn \g__tut_tip_seq {#1} \ignorespaces }
\NewDocumentCommand \__tut_comment: { +m } { \seq_gput_right:Nn \g__tut_comment_seq {#1} \ignorespaces }
\NewDocumentCommand \__tut_answer:  { +m } { \tl_gset:Nn \g__tut_answer_tl {#1} \ignorespaces }

\NewDocumentEnvironment { solution } { +b }
  {
    \bool_if:NTF \l__tut_inside_bool
      { \tl_gset:Nn \g__tut_solution_tl {#1} }
      { % em example
        \par \vspace { 1em }
        \group_begin: \color { solutioncolor }
          \noindent \__tut_label:n { Resolução } #1 \par
        \group_end:
      }
  }
  { \ignorespacesafterend }

\cs_new_protected:Npn \__tut_label:n #1
  { \textbf {#1.} \enspace \ignorespaces }

\cs_new_protected:Npn \__tut_plural:Nn #1#2
  { \__tut_label:n { #2 \int_compare:nNnT { \seq_count:N #1 } > { 1 } { s } } }

% Imprime uma sequência: direto, se houver um item; numerada, se houver mais
\cs_new_protected:Npn \__tut_items:N #1
  {
    \tl_clear:N \l__tut_items_tl
    \int_compare:nNnTF { \seq_count:N #1 } = { 1 }
      { \tl_set:Nx \l__tut_items_tl { \seq_item:Nn #1 { 1 } } }
      {
        \seq_map_inline:Nn #1 { \tl_put_right:Nn \l__tut_items_tl { \item ##1 } }
        \tl_put_left:Nn  \l__tut_items_tl
          { \begin{enumerate} [ label = \alph*), nosep, leftmargin = 1.8em ] }
        \tl_put_right:Nn \l__tut_items_tl { \end{enumerate} }
      }
  }

\NewDocumentEnvironment { question } { o }
  {
    \bool_set_true:N \l__tut_inside_bool
    \cs_set_eq:NN \tip     \__tut_tip:
    \cs_set_eq:NN \comment \__tut_comment:
    \cs_set_eq:NN \answer  \__tut_answer:
    \__tut_clear:
    \par
    \bool_if:NF \g__tut_first_bool
      { \__tut_type:nTF { worksheet } { \clearpage } { \addvspace { 3ex plus 1ex } } }
    \__tut_type:nF { notes } { \Needspace* { 5 \baselineskip } }
    \refstepcounter { question }
    \bool_if:NTF \g__tut_numbered_bool
      {
        \noindent \textbf { Questão~\thequestion \IfValueT {#1} { \ --\ #1 } }
        \par \nobreak
      }
      { \IfValueT {#1} { \noindent \textbf {#1} \par \nobreak } }
    \bool_gset_false:N \g__tut_first_bool
    \ignorespaces
  }
  {
    \par
    \__tut_type:nF { notes }      % em notes, só o enunciado
      {
        \__tut_type:nTF { worksheet }
          { \bool_if:NTF \g__tut_solution_bool { \__tut_sheet_solved: } { \__tut_sheet_blank: } }
          { \bool_if:NTF \g__tut_solution_bool { \__tut_inline: } { \__tut_store: } }
      }
    \par \__tut_clear:
  }

% --- \questionsfrom{guide-vetores}: copia para cá os enunciados de outro .tex
\lua_now:n { tut = dofile(kpse.find_file("tut.lua", "tex")) }
\ior_new:N \g__tut_source_ior
\NewDocumentCommand \questionsfrom { m }
  {
    \file_if_exist:nTF { #1.tex }
      {
        % abrir o arquivo pelo TeX faz o latexmk recompilar quando ele muda
        \ior_open:Nn \g__tut_source_ior { #1.tex } \ior_close:N \g__tut_source_ior
        \int_gincr:N \g__tut_source_int
        \setcounter { question } { 0 }
        \bool_gset_true:N \g__tut_first_bool
        \str_if_eq:eeTF { \lua_now:e { tut.kind("\lua_escape:n {#1.tex}") } } { worksheet }
          { \bool_gset_false:N \g__tut_numbered_bool }
          { \bool_gset_true:N  \g__tut_numbered_bool }
        \lua_now:e { tut.questions("\lua_escape:n {#1.tex}") }
      }
      { \ClassError { tut } { Nao~achei~#1.tex } { O~nome~vai~sem~.tex,~relativo~a~esta~pasta. } }
  }

% --- worksheet do aluno: duas colunas em branco, com um fio até o fim da página
\cs_new_protected:Npn \__tut_sheet_blank:
  {
    \vspace { .2cm }
    \penalty 10000 \scan_stop:          % atualiza \pagetotal antes da conta
    \dim_set:Nn \l__tut_rest_dim { \pagegoal - \pagetotal - \pagedepth - 2\baselineskip }
    \noindent
    \hbox to \textwidth
      {
        \hbox to \c__tut_column_tl \textwidth { \textbf { Resolução~do~tutorando } \hfil }
        \hfil
        \vrule width .4pt height \ht\strutbox depth \dim_use:N \l__tut_rest_dim
        \hfil
        \hbox to \c__tut_column_tl \textwidth { \textbf { Comentários~e~correção~do~tutor } \hfil }
      }
    \par
  }

% --- worksheet resolvida: resolução à esquerda, comentários e dicas à direita
\cs_new_protected:Npn \__tut_sheet_solved:
  {
    \vspace { .2cm }
    \columnratio { .5 }
    \setlength \columnsep { .06\textwidth }
    \setlength \columnseprule { .4pt }
    \begin{paracol} { 2 }
      \color { solutioncolor }
      \noindent \textbf { Resolução } \par \smallskip
      \noindent \ignorespaces \g__tut_solution_tl \par
      \tl_if_empty:NF \g__tut_answer_tl
        { \medskip \noindent \__tut_label:n { Resposta } \g__tut_answer_tl \par }
    \switchcolumn
      \color { solutioncolor }
      \noindent \textbf { Comentários } \par \smallskip
      \seq_if_empty:NF \g__tut_comment_seq
        { \__tut_items:N \g__tut_comment_seq \noindent \l__tut_items_tl \par }
      \seq_if_empty:NF \g__tut_tip_seq
        { \medskip \__tut_items:N \g__tut_tip_seq
          \noindent \__tut_plural:Nn \g__tut_tip_seq { Dica } \l__tut_items_tl \par }
    \end{paracol}
  }

% --- list e guide resolvidos: junto da questão, sem as dicas
\cs_new_protected:Npn \__tut_inline:
  {
    \group_begin: \color { solutioncolor }
    \tl_if_empty:NF \g__tut_solution_tl
      { \smallskip \noindent \__tut_label:n { Resolução } \g__tut_solution_tl \par }
    \tl_if_empty:NF \g__tut_answer_tl
      { \smallskip \noindent \__tut_label:n { Resposta } \g__tut_answer_tl \par }
    \seq_if_empty:NF \g__tut_comment_seq
      { \__tut_items:N \g__tut_comment_seq
        \smallskip \noindent \__tut_plural:Nn \g__tut_comment_seq { Comentário } \l__tut_items_tl \par }
    \group_end:
  }

% --- list e guide do aluno: guarda dicas e respostas para o fim
\cs_new_protected:Npn \__tut_store:
  {
    \seq_if_empty:NF \g__tut_tip_seq
      {
        \__tut_items:N \g__tut_tip_seq
        \seq_gput_right:Nx \g__tut_all_tips_seq
          { { \thequestion } { \exp_not:V \l__tut_items_tl } }
      }
    \tl_if_empty:NF \g__tut_answer_tl
      {
        \seq_gput_right:Nx \g__tut_all_answers_seq
          { { \thequestion } { \exp_not:V \g__tut_answer_tl } }
      }
  }

\cs_new_protected:Npn \__tut_entry:nn #1#2
  { \par \addvspace { 1ex } \Needspace* { 3 \baselineskip } \noindent \textbf { Questão~#1. } \enspace \ignorespaces #2 \par }
\cs_new_protected:Npn \__tut_heading:n #1 { \section* {#1} }

% Impressos sozinhos no fim do documento. Use-os para escolher outro lugar.
\NewDocumentCommand \printtips { }
  {
    \seq_if_empty:NF \g__tut_all_tips_seq
      {
        \par
        \__tut_type:nTF { guide } { \clearpage } { \addvspace { 4ex } \Needspace* { 7 \baselineskip } }
        \__tut_heading:n { Dicas }
        \__tut_type:nT { guide }
          { \noindent Tente~primeiro.~Se~travar,~leia~só~a~próxima~dica~e~volte~à~questão. \par }
        \seq_map_inline:Nn \g__tut_all_tips_seq { \__tut_entry:nn ##1 }
        \seq_gclear:N \g__tut_all_tips_seq
      }
  }
\NewDocumentCommand \printanswers { }
  {
    \seq_if_empty:NF \g__tut_all_answers_seq
      {
        \par \addvspace { 4ex } \Needspace* { 7 \baselineskip }
        \__tut_heading:n { Gabarito }
        \seq_map_inline:Nn \g__tut_all_answers_seq { \__tut_entry:nn ##1 }
        \seq_gclear:N \g__tut_all_answers_seq
      }
  }
\AtEndDocument { \printtips \printanswers }

% =====================================================================
% 6. CAIXAS (só em notes)
% =====================================================================
%   \begin{statementbox}{Título} definição ou resultado importante \end{statementbox}
%   \begin{example}{Título}{rótulo} ... \end{example}   ref.: \ref{example:rótulo}
%   \begin{questionsbox}[Título] \questionsfrom{guide-vetores} \end{questionsbox}
\__tut_type:nT { notes } { \file_input:n { tut-boxes.def } }
\ExplSyntaxOff

% Valores comuns (disciplina, autor, período)
\InputIfFileExists{tut-config.tex}{}{}
\endinput
