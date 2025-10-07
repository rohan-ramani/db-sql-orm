package Schema::Result::Supplier;

use strict;
use warnings;
use base 'DBIx::Class::Core';

__PACKAGE__->load_components('Helper::Row::ToJSON');

__PACKAGE__->table('suppliers');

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
    'contact_name' => {
        data_type => 'varchar',
        size => 255,
        is_nullable => 1,
    },
    'email' => {
        data_type => 'varchar',
        size => 255,
        is_nullable => 1,
    },
    'phone' => {
        data_type => 'varchar',
        size => 50,
        is_nullable => 1,
    },
    'city' => {
        data_type => 'varchar',
        size => 100,
        is_nullable => 1,
    },
    'state' => {
        data_type => 'varchar',
        size => 100,
        is_nullable => 1,
    },
    'created_at' => {
        data_type => 'timestamp with time zone',
        is_nullable => 0,
        default_value => \"now()",
    },
);

__PACKAGE__->set_primary_key('id');

__PACKAGE__->add_unique_constraint('suppliers_name_key', ['name']);

__PACKAGE__->has_many(
    'products',
    'Schema::Result::Product',
    { 'foreign.supplier_id' => 'self.id' },
);

1;
