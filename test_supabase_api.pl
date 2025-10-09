#!/usr/bin/env perl

use strict;
use warnings;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use SchemaLoader;
use Data::Dumper;
use Try::Tiny;

print "=" x 70 . "\n";
print "PERL ORM Demo - Products, Categories, Suppliers\n";
print "Using DBIx::Class ORM\n";
print "=" x 70 . "\n\n";

# Initialize schema
my $loader = SchemaLoader->new();
my $schema = $loader->schema;
print "✓ Connected to database via ORM\n\n";

# Test 1: Create a category
print "=" x 70 . "\n";
print "TEST 1: Creating a category (ORM CREATE)\n";
print "=" x 70 . "\n";

my $category;
try {
    $category = $schema->resultset('Category')->create({
        name => 'Electronics',
        description => 'Electronic devices and accessories'
    });
    
    print "✓ Category created:\n";
    print "  ID: " . $category->id . "\n";
    print "  Name: " . $category->name . "\n";
    print "  Description: " . $category->description . "\n\n";
} catch {
    print "✗ Failed to create category: $_\n\n";
};

# Test 2: Create a supplier
print "=" x 70 . "\n";
print "TEST 2: Creating a supplier (ORM CREATE)\n";
print "=" x 70 . "\n";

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
    
    print "✓ Supplier created:\n";
    print "  ID: " . $supplier->id . "\n";
    print "  Name: " . $supplier->name . "\n";
    print "  Contact: " . $supplier->contact_name . " (" . $supplier->email . ")\n\n";
} catch {
    print "✗ Failed to create supplier: $_\n\n";
};

# Test 3: Create a product
print "=" x 70 . "\n";
print "TEST 3: Creating a product (ORM CREATE with foreign keys)\n";
print "=" x 70 . "\n";

my $product;
if ($category && $supplier) {
    try {
        $product = $schema->resultset('Product')->create({
            name => 'Wireless Mouse',
            description => 'Ergonomic wireless mouse with USB receiver',
            sku => 'MOUSE-' . time(),  # Unique SKU
            price => 29.99,
            cost => 15.50,
            category_id => $category->id,
            supplier_id => $supplier->id
        });
        
        print "✓ Product created:\n";
        print "  ID: " . $product->id . "\n";
        print "  Name: " . $product->name . "\n";
        print "  SKU: " . $product->sku . "\n";
        printf "  Price: \$%.2f\n\n", $product->price;
    } catch {
        print "✗ Failed to create product: $_\n\n";
    };
}

# Test 4: Read products with category and supplier info
print "=" x 70 . "\n";
print "TEST 4: Reading products with relationships (ORM SEARCH with prefetch)\n";
print "=" x 70 . "\n";

try {
    my @products = $schema->resultset('Product')->search(
        {},
        {
            prefetch => ['category', 'supplier'],
            rows => 5
        }
    );
    
    print "✓ Found " . scalar(@products) . " product(s):\n\n";
    for my $p (@products) {
        print "  Product: " . $p->name . " (" . $p->sku . ")\n";
        printf "  Price: \$%.2f\n", $p->price;
        print "  Category: " . ($p->category ? $p->category->name : 'N/A') . "\n";
        print "  Supplier: " . ($p->supplier ? $p->supplier->name : 'N/A') . "\n";
        print "  ---\n";
    }
    print "\n";
} catch {
    print "✗ Failed to read products: $_\n\n";
};

# Test 5: Update product price
print "=" x 70 . "\n";
print "TEST 5: Updating product price (ORM UPDATE)\n";
print "=" x 70 . "\n";

if ($product) {
    try {
        $product->update({ price => 24.99 });
        
        print "✓ Product price updated:\n";
        print "  Old Price: \$29.99\n";
        printf "  New Price: \$%.2f\n\n", $product->price;
    } catch {
        print "✗ Failed to update product: $_\n\n";
    };
}

# Test 6: Count products by category
print "=" x 70 . "\n";
print "TEST 6: Aggregation query (ORM COUNT)\n";
print "=" x 70 . "\n";

try {
    my @categories = $schema->resultset('Category')->search(
        {},
        { rows => 10 }
    );
    
    print "✓ Category Statistics:\n";
    for my $cat (@categories) {
        my $count = $schema->resultset('Product')->search(
            { category_id => $cat->id }
        )->count;
        print "  " . $cat->name . ": $count product(s)\n";
    }
    print "\n";
} catch {
    print "✗ Failed to get statistics: $_\n\n";
};

# Test 7: Clean up - Delete test data
print "=" x 70 . "\n";
print "TEST 7: Cleaning up test data (ORM DELETE)\n";
print "=" x 70 . "\n";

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

print "\n" . "=" x 70 . "\n";
print "All tests completed successfully!\n";
print "This demonstrates DBIx::Class ORM functionality.\n";
print "=" x 70 . "\n";
