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

# Test 1: Create a category using ORM
print "=" x 60 . "\n";
print "TEST 1: Creating a category (ORM CREATE)\n";
print "=" x 60 . "\n";

my $category;
try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories'
    });
    
    print "✓ Category created with ID: " . $category->id . "\n";
    print "  Name: Electronics\n";
    print "  Description: Electronic devices and accessories\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

# Test 2: Create a supplier using ORM
print "=" x 60 . "\n";
print "TEST 2: Creating a supplier (ORM CREATE)\n";
print "=" x 60 . "\n";

my $supplier;
try {
    $supplier = $schema->resultset('Supplier')->create({
        name => 'TechCorp Supplies',
        contact_name => 'John Smith',
        email => 'john@techcorp.com',
        phone => '555-0123',
        city => 'San Francisco',
        state => 'CA'
    });
    
    print "✓ Supplier created with ID: " . $supplier->id . "\n";
    print "  Name: TechCorp Supplies\n";
    print "  Contact: John Smith\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

# Test 3: Create a product using ORM with foreign keys
print "=" x 60 . "\n";
print "TEST 3: Creating a product (ORM CREATE with FKs)\n";
print "=" x 60 . "\n";

my $product;
if ($category && $supplier) {
    try {
        $product = $schema->resultset('Product')->create({
            name => 'Wireless Mouse',
            description => 'Ergonomic wireless mouse with USB receiver',
            sku => 'MOUSE-001',
            price => 29.99,
            cost => 15.50,
            category_id => $category->id,
            supplier_id => $supplier->id
        });
        
        print "✓ Product created with ID: " . $product->id . "\n";
        print "  Name: Wireless Mouse\n";
        print "  SKU: MOUSE-001\n";
        print "  Price: \$29.99\n\n";
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

# Test 4: Read product with prefetch to get category and supplier info
print "=" x 60 . "\n";
print "TEST 4: Reading product with prefetch (ORM SEARCH)\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        my $p = $schema->resultset('Product')->find(
            $product->id,
            { prefetch => ['category', 'supplier'] }
        );
        
        if ($p) {
            print "✓ Product retrieved:\n";
            print "  Product: " . $p->name . " (" . $p->sku . ")\n";
            print "  Description: " . $p->description . "\n";
            printf "  Price: \$%.2f\n", $p->price;
            printf "  Cost: \$%.2f\n", $p->cost;
            print "  Category: " . $p->category->name . "\n";
            print "  Supplier: " . $p->supplier->name . "\n\n";
        }
    } catch {
        print "✗ Failed to read product: $_\n\n";
    };
}

# Test 5: Update product price using ORM
print "=" x 60 . "\n";
print "TEST 5: Updating product price (ORM UPDATE)\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        my $new_price = 24.99;
        $product->update({ 
            price => $new_price,
            updated_at => \"NOW()"
        });
        
        print "✓ Product price updated:\n";
        print "  Old Price: \$29.99\n";
        printf "  New Price: \$%.2f\n\n", $product->price;
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

# Test 6: List all products
print "=" x 60 . "\n";
print "TEST 6: Listing all products (ORM SEARCH)\n";
print "=" x 60 . "\n";

try {
    my @products = $schema->resultset('Product')->search(
        {},
        {
            prefetch => ['category'],
            order_by => 'name'
        }
    );
    
    my $count = 0;
    for my $p (@products) {
        $count++;
        printf "  %d. %s (%s) - \$%.2f [%s]\n",
            $count, $p->name, $p->sku, $p->price, 
            ($p->category ? $p->category->name : 'N/A');
    }
    
    print "\n✓ Found $count product(s)\n\n";
} catch {
    print "✗ Failed to list products: $_\n\n";
};

# Test 7: Clean up - Delete the test data
print "=" x 60 . "\n";
print "TEST 7: Cleaning up test data (ORM DELETE)\n";
print "=" x 60 . "\n";

if ($product) {
    try {
        $product->delete;
        print "✓ Deleted product\n";
    } catch {
        print "✗ Failed to delete product: $_\n";
    };
}

if ($category) {
    try {
        $category->delete;
        print "✓ Deleted category\n";
    } catch {
        print "✗ Failed to delete category: $_\n";
    };
}

if ($supplier) {
    try {
        $supplier->delete;
        print "✓ Deleted supplier\n";
    } catch {
        print "✗ Failed to delete supplier: $_\n";
    };
}

print "\n" . "=" x 60 . "\n";
print "All tests completed!\n";
print "=" x 60 . "\n";
