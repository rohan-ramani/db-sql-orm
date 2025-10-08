package MyApp::DB;
use strict;
use warnings;
use MyApp::Schema;
use FindBin;

sub _load_env {
    my $env_file = "$FindBin::Bin/.env";
    
    unless (-f $env_file) {
        die "Error: .env file not found at $env_file\n";
    }
    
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

sub connect {
    my $config = _load_env();
    
    die "DB_HOST not set in .env file\n" unless $config->{DB_HOST};
    die "DB_PASSWORD not set in .env file\n" unless $config->{DB_PASSWORD};
    
    my $schema = MyApp::Schema->connect(
        "dbi:Pg:dbname=$config->{DB_NAME};host=$config->{DB_HOST};port=$config->{DB_PORT};sslmode=require",
        $config->{DB_USER},
        $config->{DB_PASSWORD},
        { 
            AutoCommit => 1,
            RaiseError => 1,
            pg_enable_utf8 => 1,
        }
    );
    return $schema;
}

1;
