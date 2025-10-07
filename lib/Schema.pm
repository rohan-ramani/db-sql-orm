package Schema;

use strict;
use warnings;
use base 'DBIx::Class::Schema';
use FindBin;

__PACKAGE__->load_namespaces;

sub _load_env {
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
    
    return \%config;
}

sub get_schema {
    my $config = _load_env();
    
    die "DATABASE_DSN not set in .env file\n" unless $config->{DATABASE_DSN};
    die "DATABASE_USER not set in .env file\n" unless $config->{DATABASE_USER};
    die "DATABASE_PASSWORD not set in .env file\n" unless $config->{DATABASE_PASSWORD};
    
    return __PACKAGE__->connect(
        $config->{DATABASE_DSN},
        $config->{DATABASE_USER},
        $config->{DATABASE_PASSWORD},
        { pg_enable_utf8 => 1 }
    );
}

1;
