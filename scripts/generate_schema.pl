#!/usr/bin/env perl
use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/../lib";

my $env_file = "$FindBin::Bin/../.env";
open my $fh, '<', $env_file or die "Cannot open $env_file: $!";
my %env;
while (my $line = <$fh>) {
    chomp $line;
    next if $line =~ /^\s*#/ || $line =~ /^\s*$/;
    if ($line =~ /^\s*([^=]+?)\s*=\s*(.*)$/) {
        my ($key, $value) = ($1, $2);
        $key =~ s/^\s+|\s+$//g;
        $value =~ s/^\s+|\s+$//g;
        $env{$key} = $value;
    }
}
close $fh;

use DBIx::Class::Schema::Loader qw/make_schema_at/;

make_schema_at(
    'MyApp::Schema',
    { 
        debug => 1,
        dump_directory => "$FindBin::Bin/../lib",
        components => ['InflateColumn::DateTime'],
        use_namespaces => 1,
    },
    [
        "dbi:Pg:dbname=$env{DB_NAME};host=$env{DB_HOST};port=$env{DB_PORT};sslmode=require",
        $env{DB_USER},
        $env{DB_PASSWORD},
    ],
);

print "Schema classes generated successfully!\n";
