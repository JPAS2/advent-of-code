#!/usr/bin/perl

use 5.018;
use warnings;

my %id_count;

my $input_fname = 'input/input-id-list';

open (my $input_fh, '<', $input_fname)
  or die "Kann ID-Liste '$input_fname' nicht lesen: $!";

while (my $id = <$input_fh> ) {
  chomp $id;            # Zeilenumbruch
  $id_count{$id}++;
}

my @id_list = sort { $id_count{$b} <=> $id_count{$a} } keys %id_count;

say "Die 3 häufigsten IDs sind:";
say " ID $id_list[$_] => $id_count{$id_list[$_]}"
  for (0..2);

my $result = 1;
$result *= $id_list[$_] for (0..2);

say "Die IDs multipliziert ergibt das: $result\n";



