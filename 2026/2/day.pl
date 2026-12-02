#!/usr/bin/env perl
# Advent of Code — Tagesvorlage
# Aufruf:  perl day.pl            (liest input.txt neben dem Skript)
#          perl day.pl example.txt

use v5.36;
use List::Util qw(sum0 max min first reduce any all uniq);
use File::Basename qw(dirname);
use Data::Dumper; $Data::Dumper::Sortkeys = 1; $Data::Dumper::Indent = 2;

my $file  = shift // dirname(__FILE__) . '/input.txt';
my @lines = read_lines($file);

my $waypoint_pattern = q/roygbv/;
my $wp_2x_pattern    = $waypoint_pattern.$waypoint_pattern;

# ---------------------------------------------------------------- Helfer

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}


sub find_distance {
    my ($first_wp, $second_wp) = @_;
    my $idx_first_wp  = index ($wp_2x_pattern, $first_wp);
    # plus 1, falls es der gleiche ist ;-)
    my $idx_second_wp = index ($wp_2x_pattern, $second_wp, $idx_first_wp+1);
    return $idx_second_wp - $idx_first_wp;
}


sub find_overall_distance {
    my ($program) = @_;
    my $overall_distance = 0;
    my $current_waypoint = 'r';    # start here
    
    foreach my $next_waypoint (split //, $program) {
	my $distance = find_distance($current_waypoint, $next_waypoint);
	# say "Weg von '$current_waypoint' nach '$next_waypoint' ist $distance";
	$overall_distance += $distance;
	$current_waypoint = $next_waypoint;
    }

    return $overall_distance;
}

sub rearrange_programm {
    my ($program) = @ _;
    my $changed = join '',
      sort { index ($wp_2x_pattern, $b, 1) <=>  index ($wp_2x_pattern, $a, 1) }
      split //, $program;
    return $changed;
}

# ---- main ------------------------------------------------------------


# my $program = q/roygbvroygbvroygbv/;
my $program = $lines[0];

my $distance_part_1 = find_overall_distance ($program);
say "Gesamtdistanz (Part 1): $distance_part_1";

my $new_program = rearrange_programm($program);
my $distance_part_2 = find_overall_distance ($new_program);

say "Gesamtdistanz (Part 2): $distance_part_2";



