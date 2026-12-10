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

my $trees    = find_trees($map_grid);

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

# Tree-Koordinaten
sub find_trees($grid) {
    my %tree;
    for my $y ( 0 .. $line_count - 1 ) {
        for my $x ( 0 .. $column_count - 1 ) {
            if ( $grid->[$y]->[$x] eq "#" ) {
                $tree{$x}{$y} = '#';
            }
        }
    }
    return \%tree;
}

sub has_tree_at {
    my $arg = shift @_;
    my ( $x, $y );

    if ( ref($arg) eq 'HASH' ) {
        $x = $arg->{x};
        $y = $arg->{y};
    }
    else {
        $x = $arg;
        $y = shift @_;
    }
    if ( exists $trees->{$x} and $trees->{$x}{$y} ) {
	return 1;
    }
    else {
        return 0;
    }
}

sub is_coordinate_valid {
    my $arg = shift @_;
    my ( $x, $y );

    if ( ref($arg) eq 'HASH' ) {
        $x = $arg->{x};
        $y = $arg->{y};
    }
    else {
        $x = $arg;
        $y = shift @_;
    }

    if ( $x < 0 or $x >= $column_count ) {
        return 0;
    }
    if ( $y < 0 or $y >= $line_count ) {
        return 0;
    }
    return 1;
}

sub is_square {
    my ( $x, $y, $size, $turn ) = @_;
    print "Check Square at ($x, $y), Size $size, Turn $turn:\n" if $debug;

    my %tr = (
        x => ( $x + ( $size - 1 ) - $turn ),
        y => ( $y + $turn )
    );
    my %bl = (
        x => ( $x - $turn ),
        y => ( $y + ( $size - 1 ) - $turn )
    );
    my %br = (
        x => ( $bl{x} + ( $size - 1 ) - $turn ),
        y => ( $bl{y} + $turn )
    );

    printf "  tr => (%d,%d),  bl => (%d,%d),  br => (%d,%d)\n",
	$tr{x}, $tr{y}, $bl{x}, $bl{y}, $br{x}, $br{y}
	if $debug;

    # Er landet nur für existierende Bäume hier, also Check-überflüssig
    # unless ( is_coordinate_valid( $x, $y ) ) {
    #     say " Topleft ungültig" if $debug;
    #     return 0;
    # }
    unless ( is_coordinate_valid( \%tr ) ) {
        say " Topright ungültig" if $debug;
        return 0;
    }
    unless ( is_coordinate_valid( \%bl ) ) {
        say " Bottomleft ungültig" if $debug;
        return 0;
    }
    unless ( is_coordinate_valid( \%br ) ) {
        say " Bottomright ungültig" if $debug;
        return 0;
    }

    my $rc
        = (     # has_tree_at( $x, $y )     # Er landet nur für existierende Bäume hier, also Check-überflüssig 
            has_tree_at( \%tr )
            and has_tree_at( \%bl )
            and has_tree_at( \%br ) );
    print " => $rc\n" if $debug;
    return $rc;
}

sub part2 {

    # ermittle, ob ein Baum Teil eines Quadrates ist:
    my $square_count = 0;
    for my $col ( sort { $a <=> $b } keys %$trees ) {
        for my $row ( sort { $a <=> $b } keys %{ $trees->{$col} } ) {
            for my $size ( 2 .. $column_count ) {
                for my $turn ( 0 .. $size - 2 ) {    # für Size==2 gibt es keine Drehung
                    $square_count++ if is_square( $col, $row, $size, $turn );
                }
            }
        }
    }
    return $square_count;
}

printf "Day 3, Part 2: found %d squares.", part2();

say "done";
