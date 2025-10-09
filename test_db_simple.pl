#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use SchemaLoader;
use Data::Dumper;
use Try::Tiny;

print "=" x 60 . "\n";
print "PERL ORM Demo - Products, Categories, Suppliers\n";
print "=" x 60 . "\n\n";

# Initialize schema
my $loader = SchemaLoader->new();
my $schema = $loader->schema;

# Test 1: Count existing categories
print "=" x 60 . "\n";
print "TEST 1: Counting existing categories (ORM COUNT)\n";
print "=" x 60 . "\n";

try {
    my $count = $schema->resultset('Category')->count;
    print "✓ Found $count categories in database\n\n";
} catch {
    print "✗ Failed to count categories: $_\n\n";
};

# Test 2: List all categories
print "=" x 60 . "\n";
print "TEST 2: Listing categories (ORM SEARCH)\n";
print "=" x 60 . "\n";

try {
    my @categories = $schema->resultset('Category')->search(
        {},
        { rows => 5 }
    );
    
    my $count = 0;
    for my $cat (@categories) {
        $count++;
        print "  $count. " . $cat->name;
        print " - " . $cat->description if $cat->description;
        print "\n";
    }
    
    if ($count == 0) {
        print "  (No categories found)\n";
    }
    print "\n";
} catch {
    print "✗ Failed to list categories: $_\n\n";
};

# Test 3: Count products
print "=" x 60 . "\n";
print "TEST 3: Counting products with aggregates (ORM)\n";
print "=" x 60 . "\n";

try {
    my $total_products = $schema->resultset('Product')->count;
    my $categories_used = $schema->resultset('Product')->search(
        { category_id => { '!=' => undef } },
        { columns => ['category_id'], distinct => 1 }
    )->count;
    my $suppliers_used = $schema->resultset('Product')->search(
        { supplier_id => { '!=' => undef } },
        { columns => ['supplier_id'], distinct => 1 }
    )->count;
    
    print "✓ Database Statistics:\n";
    print "  Total Products: $total_products\n";
    print "  Categories Used: $categories_used\n";
    print "  Suppliers Used: $suppliers_used\n\n";
} catch {
    print "✗ Failed to get product statistics: $_\n\n";
};

print "=" x 60 . "\n";
print "Connection test completed successfully!\n";
print "=" x 60 . "\n";
