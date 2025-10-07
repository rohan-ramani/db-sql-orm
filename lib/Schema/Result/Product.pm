package Schema::Result::Product;

use strict;
use warnings;
use base 'DBIx::Class::Core';

__PACKAGE__->load_components('Helper::Row::ToJSON');

__PACKAGE__->table('products');

__PACKAGE__->add_columns(
    'id' => {
        data_type => 'uuid',
        is_nullable => 0,
        default_value => \"gen_random_uuid()",
    },
    'name' => {
        data_type => 'varchar',
        size => 255,
        is_nullable => 0,
    },
    'description' => {
        data_type => 'text',
        is_nullable => 1,
    },
    'sku' => {
        data_type => 'varchar',
        size => 100,
        is_nullable => 0,
    },
    'price' => {
        data_type => 'numeric',
        size => [10, 2],
        is_nullable => 0,
    },
    'cost' => {
        data_type => 'numeric',
        size => [10, 2],
        is_nullable => 1,
    },
    'category_id' => {
        data_type => 'uuid',
        is_nullable => 1,
    },
    'supplier_id' => {
        data_type => 'uuid',
        is_nullable => 1,
    },
    'created_at' => {
        data_type => 'timestamp with time zone',
        is_nullable => 0,
        default_value => \"now()",
    },
);

__PACKAGE__->set_primary_key('id');

__PACKAGE__->add_unique_constraint('products_sku_key', ['sku']);

__PACKAGE__->belongs_to(
    'category',
    'Schema::Result::Category',
    { 'foreign.id' => 'self.category_id' },
    { join_type => 'left', on_delete => 'SET NULL' },
);

__PACKAGE__->belongs_to(
    'supplier',
    'Schema::Result::Supplier',
    { 'foreign.id' => 'self.supplier_id' },
    { join_type => 'left', on_delete => 'SET NULL' },
);

1;
