#!/usr/bin/env perl

use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/lib";

my $env_file = "$FindBin::Bin/.env";
my %config;
open my $fh, '<', $env_file or die "Cannot open $env_file: $!";
while (my $line = <$fh>) {
    chomp $line;
    next if $line =~ /^\s*#/;
    next if $line =~ /^\s*$/;
    if ($line =~ /^\s*([^=]+?)\s*=\s*(.*)$/) {
        my ($key, $value) = ($1, $2);
        $key =~ s/^\s+|\s+$//g;
        $value =~ s/^\s+|\s+$//g;
        $config{$key} = $value;
    }
}
close $fh;

use DBIx::Class::Schema::Loader qw/ make_schema_at /;

make_schema_at(
    'Schema',
    {
        debug => 1,
        dump_directory => './lib',
        components => ['Helper::Row::ToJSON'],
        use_namespaces => 1,
        result_namespace => 'Result',
        naming => 'current',
        moniker_map => {
            categories => 'Category',
            suppliers => 'Supplier',
            products => 'Product',
        },
    },
    [ $config{DATABASE_DSN}, $config{DATABASE_USER}, $config{DATABASE_PASSWORD} ],
);

print "Schema classes generated successfully!\n";
