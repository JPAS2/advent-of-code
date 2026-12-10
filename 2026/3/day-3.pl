#!/usr/bin/env perl
# Advent of Code — Tag 3
# Aufruf:  perl day.pl            (liest input.txt neben dem Skript)
#          perl day.pl example.txt  (Test mit Beispielen)
use v5.36;
use Getopt::Long;
use List::Util     qw(sum0 max min first reduce any all uniq);
use File::Basename qw(dirname);
use Data::Dumper;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Indent   = 2;

my $file  = dirname(__FILE__) . '/input.txt';
my $debug = 0;
my $part  = 0;

GetOptions(
    "file=s"        => \$file,
    "debug|verbose" => \$debug,
) or die "Error in Commandline arguments\n";

my @lines    = read_lines($file);
my $map_grid = grid(@lines);

# Weise ich ein Array einer skalaren Variable zu, so nimmt Perl die Anzahl der Elemente im Array
my $line_count   = @$map_grid;             # dereferenzieren: $map_grid ist Pointer auf Array
my $column_count = @{ $map_grid->[0] };    # nur sinnvoll, wenn alle Zeilen gleich lang sind
    # aber unterschiedlich lange Zeilen machen Quadraten Probleme

die "Grid ($column_count, $line_count) ist nicht quadratisch"
    if $column_count != $line_count;

# ---------------------------------------------------------------- Helfer

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}

# Zeichengitter: $g->[$y][$x]
sub grid (@lines) {
    return [ map { [ split // ] } @lines ];
}


sub is_square {
    my ( $x, $y, $size ) = @_;

    # einfacher check, nur bei quadratischer Eingangs-Map. Index ab 0
    die "Koordinaten ($x,$y) mit Seitenlänge $size unzulässig\n"
        if $y + $size >= $line_count;

    if ($debug) {
        print "Check Square at ($x, $y), Size $size:\n";
        printf "  (%d,%d) => %s\n", $x,         $y,         $map_grid->[$x]->[$y];
        printf "  (%d,%d) => %s\n", $x + $size, $y,         $map_grid->[ $x + $size ]->[$y];
        printf "  (%d,%d) => %s\n", $x,         $y + $size, $map_grid->[$x]->[ $y + $size ];
        printf "  (%d,%d) => %s\n", $x + $size, $y + $size,
            $map_grid->[ $x + $size ]->[ $y + $size ];
    }

    my $rc
        = ( $map_grid->[$x]->[$y] eq '#' )
        && ( $map_grid->[ $x + $size ]->[$y] eq '#' )
        && ( $map_grid->[$x]->[ $y + $size ] eq '#' )
        && ( $map_grid->[ $x + $size ]->[ $y + $size ] eq '#' );
    print " => $rc\n" if $debug;
    return $rc;
}

# --------------------------------------------------------------------------------------------
# Jetzt wird es aufwändig (brute force):
# für jede Zeile, bis auf die letzte:
#   prüfe für jedes (bis auf das letzte) Zeichen, ob sich an der Position ein Quadrat befindet
#       Quadrat heisst
#           Seitenlänge mindestens 2,
#           maximal Anzahl Zeichen minus Position (passt bei Start 0)
#              oder Anzahl Zeilen minus abgearbeitete Zeilen

sub part1 {
    my $square_count = 0;

    for my $current_line ( 0 .. $line_count - 2 ) {
        my $lines_left = $line_count - $current_line - 1;

        # Jedes Zeichen ist Startposition für ein Quadrat, bis auf das letzte
        for my $pos ( 0 .. $column_count - 2 ) {
            my $cols_left = $column_count - $pos - 1;
            my $max_size  = ( $lines_left < $cols_left ) ? $lines_left : $cols_left;

            for my $size ( 1 .. $max_size ) {
                $square_count++ if is_square( $current_line, $pos, $size );
            }
        }
    }
    return $square_count;
}


printf "Part 1: found %d squares.", part1();

say "done";
