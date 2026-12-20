#!/usr/bin/env perl
# Advent of Code — Tag 4
use v5.40;

use Getopt::Long;
use File::Basename qw(dirname);

my $file  = dirname(__FILE__) . '/input.txt';
my $debug = 0;

GetOptions(
    "file=s"        => \$file,
    "debug|verbose" => \$debug,
) or die "Error in Commandline arguments\n";


my @lines    = read_lines($file);

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}

my $total = 0;

for my $line (@lines) {
	my @barcode = split //, $line;
	say $line if $debug;

	OUTER: foreach my $l (1..scalar(@barcode)) {
		# Stücke der Größe $l machen
		my @barcode_pieces = ();
		foreach my $i (0..(int($#barcode / $l)-1)) {
			my @matching_block = @barcode[($l*$i)..($l*($i+1)-1)];
			say "\tblock: @matching_block";
			push @barcode_pieces, \@matching_block;
		}
		my @matching_block = @barcode[($l*(int($#barcode/$l)))..$#barcode];
		say "\tblock remainder: @matching_block";
		push @barcode_pieces, \@matching_block;

		# Check in al je stukjes of ze dezelfde waarde hebben (of '?')
		# Indien niet, dan is het niet de goede pattern
		HAH: foreach my $i (0..($l-1)) {
			my $val;
			foreach my $b (@barcode_pieces) {
				if(!defined($val) && scalar(@$b) > $i && $b->[$i] ne '?') {
					$val = $b->[$i];
				} elsif(defined($val) && scalar(@$b) > $i && $b->[$i] ne '?' && $val ne $b->[$i]) {
					next OUTER;
				}
			}
		}

		#say "we completely matched @pattern to the blocks";
		say "\tPattern of length $l works out!";
		$total += $l;
		last OUTER;
	}
}
say "Solution: $total";
