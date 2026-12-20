#!/usr/bin/env perl
# Advent of Code — Tagesvorlage
# Aufruf:  perl day.pl            (liest input.txt neben dem Skript)
#          perl day.pl example.txt
use v5.40;
use List::Util qw(sum0 max min first reduce any all uniq);
use Getopt::Long;
use File::Basename qw(dirname);
use Data::Dumper;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Indent   = 1;

use Moose;

my $file  = dirname(__FILE__) . '/input.txt';
my $debug = 0;

GetOptions(
    "file=s"        => \$file,
    "debug|verbose" => \$debug,
) or die "Error in Commandline arguments\n";

my @lines = read_lines($file);

# ---------------------------------------------------------------- Helfer

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}

package FancyMicrowave;
use Moose;
use namespace::autoclean;
use List::Util qw(sum0 max min first reduce any all uniq);

# For example, suppose the fancy microwave had these buttons:
# [9] [*9] [/2] [1->9] [oct] [bksp]

# my $oven = FancyMicrowave->new( buttons => [ qw|[9] [*9] [/2] [1->9] [oct] [bksp]| ] );
#
# # [9][*9][1->9]
# $oven->press_button( '[9]' );
# $oven->press_button( '[*9]');
# $oven->press_button('[1->9]');

has 'display_value' => ( is => 'rw', isa => 'Str',      default  => '0' );
has 'buttons'       => ( is => 'ro', isa => 'ArrayRef', required => 1 );

# Methoden für die verschiedenen Buttons

#  [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.)
sub press_append {
    my $self = shift;
    my ($A) = @_;
    if ( $self->display_value eq '0' ) {
        $self->display_value($A);

    }
    else {
        $self->display_value( $self->display_value . $A );
    }
    return $self->display_value;
}

# [*A]: When pressed, multiplies the displayed value by A.
# If the screen currently shows 0, pushing [*11] once would leave the value as 0
sub press_mult {
    my $self  = shift;
    my ($A)   = @_;
    my $value = $A * $self->display_value;
    $self->display_value( "" . $value );    # wir wollen das als String
    return $value;
}

# [/A]: When pressed, divides the displayed value by A, rounded down.
sub press_div {
    my $self  = shift;
    my ($A)   = @_;
    my $value = int( $self->display_value / $A );
    $self->display_value( "" . $value );    # wir wollen das als String
    return $self->display_value;
}

# [A->B]: When pressed, replaces all instances of A in the displayed value with B.
sub press_change {
    my $self = shift;
    my ( $A, $B ) = @_;
    my $value = $self->display_value;
    $value =~ s/$A/$B/g;
    $self->display_value($value);
    return $self->display_value;
}

# [oct]: When pressed, replaces the displayed value with the digits of its octal representation.
sub press_oct {
    my $self  = shift;
    my $value = 0+$self->display_value;
    $value = sprintf "%o", $value;
    $self->display_value($value);
    return $self->display_value;
}

# [bksp]: When pressed, removes the rightmost digit of the displayed value.
# If the displayed value only had one digit, the value becomes 0 instead.
sub press_bksp {
    my $self  = shift;
    my $value = $self->display_value;
    chop $value;
    if ( length($value) == 0 ) {
        $value = '0';
    }
    $self->display_value($value);
    return $self->display_value;
}

if ($debug) {

    for my $func (qw(press_append press_mult press_div press_change press_oct press_bksp )) {
        before $func => sub {
            my $self = shift;
            my @args = @_;
            say "$func was called with ", join( ',', @args );
        };
    }

    for my $func (qw(press_append press_mult press_div press_change press_oct press_bksp )) {
        after $func => sub {
            my $self = shift;
            say "$func set Display to :", $self->display_value;
        };
    }

}

sub press_button {
    my $self = shift;
    my ($button) = @_;

    if ( List::Util::any { $button eq $_ } @{ $self->buttons } ) {
        if ( $button eq '[oct]' ) {
            $self->press_oct;
        }
        elsif ( $button eq '[bksp]' ) {
            $self->press_bksp;
        }
        else {
            my ( $op, $val1, $arrow, $val2 ) = $button =~ /\[(\D*)(\d?)(->(\d))?\]/;
            if ( not( $op or $arrow ) ) {
                $self->press_append($val1);
            }
            elsif ( $op eq '*' ) {
                $self->press_mult($val1);
            }
            elsif ( $op eq '/' ) {
                $self->press_div($val1);
            }
            elsif ($val2) {
                $self->press_change( $val1, $val2 );
            }
            else {
                die "invalid Button '$button'";
            }
        }
    }
    else {
        warn "Button '$button' not available, ignored\n";
    }
    return $self->display_value;
}

__PACKAGE__->meta->make_immutable;

package main;

sub generate_next_3_buttons {
    my $available_btns = shift;
    state $first_button = 0;
    state $secnd_button = 0;
    state $third_button = 0;

    say "  1st:$first_button, 2nd:$secnd_button, 3rd:$third_button";
    
    my @buttons = ();

    if ( $first_button == scalar @$available_btns ) {    # Index für ersten über Ende hinaus
        return;
    }
    else {
        push @buttons, $available_btns->[$first_button];

        if ( $secnd_button < scalar @$available_btns ) {    # gibt's noch
            push @buttons, $available_btns->[$secnd_button];

            if ( $third_button < scalar @$available_btns ) {    # gibt's noch
                push @buttons, $available_btns->[$third_button];

                # Zähler weitersetzen
                $third_button++;
            }
            else {    # war leerer Button, 2nd erhöhen und reset
                $secnd_button++;
                if ( $secnd_button < scalar @$available_btns ) {    # es gibt noch mehr
                    $third_button = 0;
                }
            }
        }
        else {
            $first_button++;
            if ( $first_button < scalar @$available_btns ) {    # es gibt noch mehr
                $secnd_button = 0;
		$third_button = 0;
            }
        }
    }
    return \@buttons;
}


for my $line (@lines) {
    say "Zeile $line";
    my @buttons = split( " ", $line );

    my %number;
    my %nos;
    my $machine = FancyMicrowave->new( buttons => \@buttons );

    while ( my $try_buttons = generate_next_3_buttons( \@buttons ) ) {

        # Maschine zurücksetzen
        $machine->press_mult(0);

        foreach my $btn (@$try_buttons) {
            $machine->press_button($btn);    # der letzte ist das Ergebnis
        }
        my $value = $machine->display_value;
	
        printf  "*** Buttons " . join( ', ', @$try_buttons ) . " returned $value,%s\n",
	    exists $number{$value} ? "" : " (new)";
	
        push @{$number{$value}}, join(" ", @$try_buttons);
	$nos{$value} = 1;
    }
    my $sum = 0;
    my $sum_nos = 0;
    say Dumper(\%number);
    my $numbers = join ', ', sort { $a+0 <=> $b+0} keys %number;
    say "Numbers: $numbers";
    for my $number ( keys %number ) {
        $sum += $number;
        $sum_nos += $number;
    }
    say "  Summe: $sum";
    
    say Dumper(\%nos);
    say "  Summe: $sum_nos";
    
}
say "Done";
