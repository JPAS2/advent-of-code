#!/usr/bin/env perl
# Advent of Code — Tag 4, Part 2
use v5.40;

use Getopt::Long;
use File::Basename qw(dirname);

my $file  = dirname(__FILE__) . '/input.txt';
my $debug = 0;

GetOptions(
    "file=s"        => \$file,
    "debug|verbose" => \$debug,
) or die "Error in Commandline arguments\n";

my @lines = read_lines($file);

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}

my $total   = 0;
my @barcode = ();

for my $line (@lines) {
    push @barcode, split( //, $line );
    say "$line" if $debug;
}

OUTER: foreach my $size ( 1 .. scalar(@barcode) ) {

    # aufteilen in Stücke der Größe $size
    my @barcode_pieces = ();
    foreach my $i ( 0 .. ( int( $#barcode / $size ) - 1 ) ) {
        my @matching_block = @barcode[ ( $size * $i ) .. ( $size * ( $i + 1 ) - 1 ) ];
        say "\tblock: @matching_block" if $debug;
        push @barcode_pieces, \@matching_block;
    }

    my @matching_block = @barcode[ ( $size * ( int( $#barcode / $size ) ) ) .. $#barcode ];
    say "\tblock remainder: @matching_block";
    push @barcode_pieces, \@matching_block;

    # Check in allen Stücken, ob sie das gleiche Muster (oder ein Fragezeichen) haben.
    # Falls nicht, handelt es sich nicht um das richtige Muster.
    foreach my $i ( 0 .. ( $size - 1 ) ) {
        my $val;
        foreach my $piece (@barcode_pieces) {
            if ( !defined($val) && scalar(@$piece) > $i && $piece->[$i] ne '?' ) {
                $val = $piece->[$i];
            }
            elsif ( defined($val) && scalar(@$piece) > $i && $piece->[$i] ne '?' && $val ne $piece->[$i] ) {
                next OUTER; # passt nicht, neue Stücke machen
            }
        }
    }

    say "\tPattern of length $size works out!";
    $total += $size;
    last OUTER;
}
say "Solution: $total";
