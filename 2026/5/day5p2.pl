#!/usr/bin/env perl
# Advent of Code — Tagesvorlage
# Aufruf:  perl day.pl            (liest input.txt neben dem Skript)
#          perl day.pl example.txt
use v5.40;
no warnings 'recursion';

# use List::Util qw(sum0 max min first reduce any all uniq);
use Getopt::Long;
use File::Basename qw(dirname);
use Data::Dumper;
$Data::Dumper::Sortkeys = 1;
$Data::Dumper::Indent   = 1;

my $file         = dirname(__FILE__) . '/input.txt';
my $debug        = 0;
my $max_disp_len = 4;                                  # max. Anzahl Ziffern im Display
my $max_number   = 4;                                  # größte zu findende Nummer (Ziffern)

GetOptions(
    "file=s"           => \$file,
    "maxdisplaysize=i" => \$max_disp_len,
    "maxnumber=i"      => \$max_number,
    "debug|verbose"    => \$debug,
) or die "Error in Commandline arguments\n";

my @lines = read_lines($file);

# ---------------------------------------------------------------- Helfer

sub read_lines ($path) {
    open my $fh, '<', $path or die "Kann $path nicht öffnen: $!\n";
    chomp( my @l = <$fh> );
    return @l;
}

#  [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.)
sub op_append( $disp_value, $A ) {
    if ( $disp_value + 0 == 0 ) {
        return $A;
    }
    else {
        return "$disp_value$A" + 0;
    }
}

# [*A]: When pressed, multiplies the displayed value by A.
# If the screen currently shows 0, pushing [*11] once would leave the value as 0

sub op_mult ( $disp_value, $A ) {
    return $A * $disp_value;
}

# [/A]: When pressed, divides the displayed value by A, rounded down.
sub op_div ( $disp_value, $A ) {
    return int( $disp_value / $A );
}

# [A->B]: When pressed, replaces all instances of A in the displayed value with B.
sub op_change ( $disp_value, $A, $B ) {
    my $str = "" . $disp_value;
    $str =~ s/$A/$B/g;
    return 0 + $str;
}

# [oct]: When pressed, replaces the displayed value with the digits of its octal representation.
sub op_oct ($disp_value) {
    my $value = sprintf "%o", 0 + $disp_value;
    return 0 + $value;
}

# [bksp]: When pressed, removes the rightmost digit of the displayed value.
# If the displayed value only had one digit, the value becomes 0 instead.
sub op_bksp ($disp_value) {
    my $str = $disp_value . "";
    if ( length($str) > 1 ) {
        chop $str;
    }
    else {
        $str = 0;
    }
    return $str + 0;
}

sub operate ( $disp_value, $button ) {
    my $value;
    if ( $button eq '[oct]' ) {
        $value = op_oct($disp_value);
    }
    elsif ( $button eq '[bksp]' ) {
        $value = op_bksp($disp_value);
    }
    else {
        my ( $op, $val1, $arrow, $val2 ) = $button =~ /\[(\D*)(\d?)(->(\d))?\]/;
        if ( not( $op or $arrow ) ) {
            $value = op_append( $disp_value, $val1 );
        }
        elsif ( $op eq '*' ) {
            $value = op_mult( $disp_value, $val1 );
        }
        elsif ( $op eq '/' ) {
            $value = op_div( $disp_value, $val1 );
        }
        elsif ($val2) {
            $value = op_change( $disp_value, $val1, $val2 );
        }
        else {
            die "invalid Button '$button'";
        }
    }
    return $value;
}

my @available_buttons;
my %number;

# Rekursion, Tiefe zuerst
sub deep_dive ( $value, $level ) {
    if ( exists $number{$value} ) {
        return;                 # kennen  wir schon, Abbruch
    } else {
	$number{$value} = 1;    # merken
	say "Add number $value at depth $level";
    }

    for my $btn (@available_buttons) {
        say "  " x $level . $btn if $debug;
        my $new_value = operate( $value, $btn );

        # wie groß ist sie?
        if ( length("$new_value") <= $max_disp_len ) {
            say "  " x ( $level + 1 ), $new_value if $debug;
            deep_dive( $new_value, $level + 1 );    # Rekursion
        }
        else {
            say "  " x ( $level + 1 ) . $new_value . " too big" if $debug;
        }

        # Abbruchbedingung, zu groß
    }
}

for my $line (@lines) {
    say "Zeile $line";
    @available_buttons = split( " ", $line );

    %number = ();
    deep_dive( 0, 0 );

    my $sum = 0;
    my $count = 0;
#    say Dumper( \%number );
    my $numbers = join ', ', sort { $a + 0 <=> $b + 0 } keys %number;
    say "Numbers: $numbers";
    for my $number ( keys %number ) {
        if ( length("$number") <= $max_number ) {
            $sum += $number;
	    $count ++;
        }
    }
    say "  $count Zahlen, Summe: $sum";
}
say "Done";
