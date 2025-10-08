use utf8;
package MyApp::Schema::Result::Product;

use strict;
use warnings;

use base 'DBIx::Class::Core';

__PACKAGE__->load_components("InflateColumn::DateTime");
__PACKAGE__->table("products");

__PACKAGE__->add_columns(
  "id",
  {
    data_type         => "uuid",
    is_nullable       => 0,
    is_auto_increment => 1,
    default_value     => \"gen_random_uuid()",
  },
  "name",
  { data_type => "text", is_nullable => 0 },
  "description",
  { data_type => "text", is_nullable => 1 },
  "sku",
  { data_type => "text", is_nullable => 0 },
  "price",
  { data_type => "numeric", is_nullable => 1 },
  "cost",
  { data_type => "numeric", is_nullable => 1 },
  "category_id",
  { data_type => "uuid", is_nullable => 1 },
  "supplier_id",
  { data_type => "uuid", is_nullable => 1 },
  "created_at",
  {
    data_type     => "timestamp with time zone",
    default_value => \"now()",
    is_nullable   => 1,
  },
  "updated_at",
  {
    data_type     => "timestamp with time zone",
    default_value => \"now()",
    is_nullable   => 1,
  },
);

__PACKAGE__->set_primary_key("id");

__PACKAGE__->belongs_to(
    'category',
    'MyApp::Schema::Result::Category',
    { 'foreign.id' => 'self.category_id' },
    { join_type => 'left', on_delete => 'SET NULL' },
);

__PACKAGE__->belongs_to(
    'supplier',
    'MyApp::Schema::Result::Supplier',
    { 'foreign.id' => 'self.supplier_id' },
    { join_type => 'left', on_delete => 'SET NULL' },
);

1;
