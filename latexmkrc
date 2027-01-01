# latexmkrc do projeto tut
# Um comando gera dois PDFs:  arquivo.pdf  e  arquivo-solution.pdf
#   latexmk examples/guide-vetores.tex

$pdf_mode    = 4;            # LuaLaTeX
$emulate_aux = 1;
$aux_dir     = 'build';
$out_dir     = '.';
$do_cd       = 1;            # os PDFs saem ao lado do .tex
$biber       = 'biber %O %S';
$clean_ext   = 'synctex.gz run.xml bbl '
             . join(' ', map { "%R-solution.$_" }
                    qw(aux log fls fdb_latexmk out bbl bcf blg run.xml synctex.gz));

# --- Acha a raiz do projeto (a pasta que contém class/tut.cls)
use Cwd ();
our $tut_root = Cwd::getcwd();
for (1 .. 5) {
    last if -e "$tut_root/class/tut.cls";
    $tut_root =~ s{/[^/]+$}{};
}
my $sep = ($^O eq 'MSWin32') ? ';' : ':';
$ENV{TEXINPUTS} = "$tut_root/class$sep" . ($ENV{TEXINPUTS} // '') . $sep;
$ENV{BIBINPUTS} = "$tut_root/bib$sep"   . ($ENV{BIBINPUTS} // '') . $sep;

# --- Compila a versão do aluno e, em seguida, a versão -solution
$lualatex = 'internal tut_lualatex %R %O %S';

sub tut_lualatex {
    my ($base, @args) = @_;
    my $source = $args[-1];
    my $status = system('lualatex', '-interaction=nonstopmode', '-synctex=1', @args);
    return $status if $status || $ENV{TUT_SOLUTION} || !tut_has_solution($source);

    # A segunda versão tem latexmk próprio: referências e biber independentes
    local $ENV{TUT_SOLUTION} = 1;
    print "\n=== tut: gerando $base-solution.pdf ===\n";
    return system('latexmk', '-norc', '-r', "$tut_root/latexmkrc",
                  "-jobname=$base-solution", $source);
}

# Só worksheet, list e guide têm a versão -solution
sub tut_has_solution {
    my ($source) = @_;
    open(my $fh, '<', $source) or return 0;
    local $/;
    my $text = <$fh>;
    close $fh;
    $text =~ s/(?<!\\)%.*//g;
    return $text =~ /\\documentclass\s*\[([^\]]*)\]\s*\{tut\}/
        && $1 =~ /\b(worksheet|list|guide)\b/;
}

1;
