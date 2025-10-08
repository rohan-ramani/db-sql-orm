#!/usr/bin/env perl

use Mojolicious::Lite -signatures;
use lib 'lib';
use lib "$ENV{HOME}/perl5/lib/perl5";
use MyApp::DB;
use Try::Tiny;

# Initialize database schema
my $schema = MyApp::DB->connect();

# Home page with UI
get '/' => sub ($c) {
    $c->render(template => 'index');
};

# Get all products (with categories and suppliers)
get '/api/products' => sub ($c) {
    try {
        my @products = $schema->resultset('Product')->search(
            {},
            {
                prefetch => ['category', 'supplier'],
                order_by => 'me.name',
                rows => 100,
            }
        );
        
        my @product_data = map {
            {
                id => $_->id,
                name => $_->name,
                sku => $_->sku,
                price => $_->price,
                cost => $_->cost,
                description => $_->description,
                categories => $_->category ? { id => $_->category->id, name => $_->category->name } : undef,
                suppliers => $_->supplier ? { id => $_->supplier->id, name => $_->supplier->name } : undef,
            }
        } @products;
        
        $c->render(json => { success => 1, data => \@product_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Get all categories
get '/api/categories' => sub ($c) {
    try {
        my @categories = $schema->resultset('Category')->search(
            {},
            { order_by => 'name' }
        );
        
        my @category_data = map {
            { id => $_->id, name => $_->name, description => $_->description }
        } @categories;
        
        $c->render(json => { success => 1, data => \@category_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Get all suppliers
get '/api/suppliers' => sub ($c) {
    try {
        my @suppliers = $schema->resultset('Supplier')->search(
            {},
            { order_by => 'name' }
        );
        
        my @supplier_data = map {
            {
                id => $_->id,
                name => $_->name,
                contact_name => $_->contact_name,
                email => $_->email,
                phone => $_->phone,
                city => $_->city,
                state => $_->state,
            }
        } @suppliers;
        
        $c->render(json => { success => 1, data => \@supplier_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Create new product
post '/api/products' => sub ($c) {
    try {
        my $data = $c->req->json;
        my $product = $schema->resultset('Product')->create($data);
        
        my $product_data = {
            id => $product->id,
            name => $product->name,
            sku => $product->sku,
            price => $product->price,
            cost => $product->cost,
            description => $product->description,
            category_id => $product->category_id,
            supplier_id => $product->supplier_id,
        };
        
        $c->render(json => { success => 1, data => $product_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Create new category
post '/api/categories' => sub ($c) {
    try {
        my $data = $c->req->json;
        my $category = $schema->resultset('Category')->create($data);
        
        my $category_data = {
            id => $category->id,
            name => $category->name,
            description => $category->description,
        };
        
        $c->render(json => { success => 1, data => $category_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Create new supplier
post '/api/suppliers' => sub ($c) {
    try {
        my $data = $c->req->json;
        my $supplier = $schema->resultset('Supplier')->create($data);
        
        my $supplier_data = {
            id => $supplier->id,
            name => $supplier->name,
            contact_name => $supplier->contact_name,
            email => $supplier->email,
            phone => $supplier->phone,
            city => $supplier->city,
            state => $supplier->state,
        };
        
        $c->render(json => { success => 1, data => $supplier_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Update product
put '/api/products/:id' => sub ($c) {
    try {
        my $id = $c->param('id');
        my $data = $c->req->json;
        
        my $product = $schema->resultset('Product')->find($id);
        die "Product not found" unless $product;
        
        $product->update($data);
        
        my $product_data = {
            id => $product->id,
            name => $product->name,
            sku => $product->sku,
            price => $product->price,
            cost => $product->cost,
            description => $product->description,
            category_id => $product->category_id,
            supplier_id => $product->supplier_id,
        };
        
        $c->render(json => { success => 1, data => $product_data });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Delete product
del '/api/products/:id' => sub ($c) {
    try {
        my $id = $c->param('id');
        my $product = $schema->resultset('Product')->find($id);
        die "Product not found" unless $product;
        
        $product->delete;
        $c->render(json => { success => 1 });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Delete category
del '/api/categories/:id' => sub ($c) {
    try {
        my $id = $c->param('id');
        my $category = $schema->resultset('Category')->find($id);
        die "Category not found" unless $category;
        
        $category->delete;
        $c->render(json => { success => 1 });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

# Delete supplier
del '/api/suppliers/:id' => sub ($c) {
    try {
        my $id = $c->param('id');
        my $supplier = $schema->resultset('Supplier')->find($id);
        die "Supplier not found" unless $supplier;
        
        $supplier->delete;
        $c->render(json => { success => 1 });
    } catch {
        $c->render(json => { success => 0, error => $_ }, status => 500);
    };
};

app->start;

__DATA__

@@ index.html.ep
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Product Management - Raw SQL Demo</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1400px;
            margin: 0 auto;
        }
        .header {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            margin-bottom: 30px;
            text-align: center;
        }
        h1 {
            color: #333;
            font-size: 2.5em;
            margin-bottom: 10px;
        }
        .subtitle {
            color: #666;
            font-size: 1.1em;
        }
        .badge {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            font-size: 0.9em;
            margin-top: 10px;
        }
        .tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
        }
        .tab {
            flex: 1;
            padding: 15px;
            background: white;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            font-size: 1.1em;
            font-weight: 600;
            transition: all 0.3s;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .tab:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 12px rgba(0,0,0,0.15);
        }
        .tab.active {
            background: #667eea;
            color: white;
        }
        .tab-content {
            display: none;
        }
        .tab-content.active {
            display: block;
        }
        .section {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            margin-bottom: 20px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #333;
        }
        input, select, textarea {
            width: 100%;
            padding: 12px;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            font-size: 1em;
            transition: border-color 0.3s;
        }
        input:focus, select:focus, textarea:focus {
            outline: none;
            border-color: #667eea;
        }
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        button {
            background: #667eea;
            color: white;
            border: none;
            padding: 12px 30px;
            border-radius: 8px;
            font-size: 1em;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
        }
        button:hover {
            background: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(102,126,234,0.4);
        }
        .btn-danger {
            background: #e74c3c;
        }
        .btn-danger:hover {
            background: #c0392b;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        th, td {
            padding: 15px;
            text-align: left;
            border-bottom: 1px solid #e0e0e0;
        }
        th {
            background: #f8f9fa;
            font-weight: 600;
            color: #333;
        }
        tr:hover {
            background: #f8f9fa;
        }
        .actions {
            display: flex;
            gap: 10px;
        }
        .btn-small {
            padding: 6px 15px;
            font-size: 0.9em;
        }
        .loading {
            text-align: center;
            padding: 40px;
            color: #666;
            font-size: 1.2em;
        }
        .success {
            background: #2ecc71;
            color: white;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: none;
        }
        .error {
            background: #e74c3c;
            color: white;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: none;
        }
        .stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }
        .stat-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 25px;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        }
        .stat-value {
            font-size: 2.5em;
            font-weight: 700;
            margin-bottom: 5px;
        }
        .stat-label {
            font-size: 1em;
            opacity: 0.9;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🛍️ Product Management System</h1>
            <p class="subtitle">PERL Raw Query Demo - Before ORM Migration</p>
            <span class="badge">Raw SQL/API Queries</span>
        </div>

        <div class="stats">
            <div class="stat-card">
                <div class="stat-value" id="productCount">-</div>
                <div class="stat-label">Products</div>
            </div>
            <div class="stat-card">
                <div class="stat-value" id="categoryCount">-</div>
                <div class="stat-label">Categories</div>
            </div>
            <div class="stat-card">
                <div class="stat-value" id="supplierCount">-</div>
                <div class="stat-label">Suppliers</div>
            </div>
        </div>

        <div class="tabs">
            <button class="tab active" onclick="switchTab('products')">Products</button>
            <button class="tab" onclick="switchTab('categories')">Categories</button>
            <button class="tab" onclick="switchTab('suppliers')">Suppliers</button>
        </div>

        <!-- Products Tab -->
        <div id="products-tab" class="tab-content active">
            <div class="section">
                <h2>Add New Product</h2>
                <div class="success" id="product-success"></div>
                <div class="error" id="product-error"></div>
                <form id="product-form">
                    <div class="form-row">
                        <div class="form-group">
                            <label>Product Name *</label>
                            <input type="text" name="name" required>
                        </div>
                        <div class="form-group">
                            <label>SKU *</label>
                            <input type="text" name="sku" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Description</label>
                        <textarea name="description" rows="3"></textarea>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Price *</label>
                            <input type="number" name="price" step="0.01" required>
                        </div>
                        <div class="form-group">
                            <label>Cost *</label>
                            <input type="number" name="cost" step="0.01" required>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Category</label>
                            <select name="category_id" id="product-category"></select>
                        </div>
                        <div class="form-group">
                            <label>Supplier</label>
                            <select name="supplier_id" id="product-supplier"></select>
                        </div>
                    </div>
                    <button type="submit">Add Product</button>
                </form>
            </div>

            <div class="section">
                <h2>Product List</h2>
                <div id="products-list" class="loading">Loading products...</div>
            </div>
        </div>

        <!-- Categories Tab -->
        <div id="categories-tab" class="tab-content">
            <div class="section">
                <h2>Add New Category</h2>
                <div class="success" id="category-success"></div>
                <div class="error" id="category-error"></div>
                <form id="category-form">
                    <div class="form-group">
                        <label>Category Name *</label>
                        <input type="text" name="name" required>
                    </div>
                    <div class="form-group">
                        <label>Description</label>
                        <textarea name="description" rows="3"></textarea>
                    </div>
                    <button type="submit">Add Category</button>
                </form>
            </div>

            <div class="section">
                <h2>Category List</h2>
                <div id="categories-list" class="loading">Loading categories...</div>
            </div>
        </div>

        <!-- Suppliers Tab -->
        <div id="suppliers-tab" class="tab-content">
            <div class="section">
                <h2>Add New Supplier</h2>
                <div class="success" id="supplier-success"></div>
                <div class="error" id="supplier-error"></div>
                <form id="supplier-form">
                    <div class="form-row">
                        <div class="form-group">
                            <label>Company Name *</label>
                            <input type="text" name="name" required>
                        </div>
                        <div class="form-group">
                            <label>Contact Name</label>
                            <input type="text" name="contact_name">
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Email</label>
                            <input type="email" name="email">
                        </div>
                        <div class="form-group">
                            <label>Phone</label>
                            <input type="tel" name="phone">
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>City</label>
                            <input type="text" name="city">
                        </div>
                        <div class="form-group">
                            <label>State</label>
                            <input type="text" name="state">
                        </div>
                    </div>
                    <button type="submit">Add Supplier</button>
                </form>
            </div>

            <div class="section">
                <h2>Supplier List</h2>
                <div id="suppliers-list" class="loading">Loading suppliers...</div>
            </div>
        </div>
    </div>

    <script>
        // Tab switching
        function switchTab(tab) {
            document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            
            event.target.classList.add('active');
            document.getElementById(tab + '-tab').classList.add('active');
        }

        // Load data on page load
        document.addEventListener('DOMContentLoaded', () => {
            loadProducts();
            loadCategories();
            loadSuppliers();
        });

        // Load products
        async function loadProducts() {
            try {
                const res = await fetch('/api/products');
                const data = await res.json();
                
                if (data.success) {
                    const products = data.data;
                    document.getElementById('productCount').textContent = products.length;
                    
                    const html = `
                        <table>
                            <thead>
                                <tr>
                                    <th>Name</th>
                                    <th>SKU</th>
                                    <th>Price</th>
                                    <th>Cost</th>
                                    <th>Category</th>
                                    <th>Supplier</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                ${products.map(p => `
                                    <tr>
                                        <td>${p.name}</td>
                                        <td>${p.sku}</td>
                                        <td>$${parseFloat(p.price).toFixed(2)}</td>
                                        <td>$${parseFloat(p.cost).toFixed(2)}</td>
                                        <td>${p.categories?.name || 'N/A'}</td>
                                        <td>${p.suppliers?.name || 'N/A'}</td>
                                        <td class="actions">
                                            <button class="btn-small btn-danger" onclick="deleteProduct('${p.id}')">Delete</button>
                                        </td>
                                    </tr>
                                `).join('')}
                            </tbody>
                        </table>
                    `;
                    document.getElementById('products-list').innerHTML = html;
                }
            } catch (error) {
                document.getElementById('products-list').innerHTML = `<p class="error" style="display:block">Error loading products: ${error.message}</p>`;
            }
        }

        // Load categories
        async function loadCategories() {
            try {
                const res = await fetch('/api/categories');
                const data = await res.json();
                
                if (data.success) {
                    const categories = data.data;
                    document.getElementById('categoryCount').textContent = categories.length;
                    
                    // Update select dropdown
                    const select = document.getElementById('product-category');
                    select.innerHTML = '<option value="">-- Select Category --</option>' +
                        categories.map(c => `<option value="${c.id}">${c.name}</option>`).join('');
                    
                    // Update list
                    const html = `
                        <table>
                            <thead>
                                <tr>
                                    <th>Name</th>
                                    <th>Description</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                ${categories.map(c => `
                                    <tr>
                                        <td><strong>${c.name}</strong></td>
                                        <td>${c.description || 'No description'}</td>
                                        <td class="actions">
                                            <button class="btn-small btn-danger" onclick="deleteCategory('${c.id}')">Delete</button>
                                        </td>
                                    </tr>
                                `).join('')}
                            </tbody>
                        </table>
                    `;
                    document.getElementById('categories-list').innerHTML = html;
                }
            } catch (error) {
                document.getElementById('categories-list').innerHTML = `<p class="error" style="display:block">Error loading categories</p>`;
            }
        }

        // Load suppliers
        async function loadSuppliers() {
            try {
                const res = await fetch('/api/suppliers');
                const data = await res.json();
                
                if (data.success) {
                    const suppliers = data.data;
                    document.getElementById('supplierCount').textContent = suppliers.length;
                    
                    // Update select dropdown
                    const select = document.getElementById('product-supplier');
                    select.innerHTML = '<option value="">-- Select Supplier --</option>' +
                        suppliers.map(s => `<option value="${s.id}">${s.name}</option>`).join('');
                    
                    // Update list
                    const html = `
                        <table>
                            <thead>
                                <tr>
                                    <th>Company</th>
                                    <th>Contact</th>
                                    <th>Email</th>
                                    <th>Phone</th>
                                    <th>Location</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                ${suppliers.map(s => `
                                    <tr>
                                        <td><strong>${s.name}</strong></td>
                                        <td>${s.contact_name || 'N/A'}</td>
                                        <td>${s.email || 'N/A'}</td>
                                        <td>${s.phone || 'N/A'}</td>
                                        <td>${s.city || ''} ${s.state || ''}</td>
                                        <td class="actions">
                                            <button class="btn-small btn-danger" onclick="deleteSupplier('${s.id}')">Delete</button>
                                        </td>
                                    </tr>
                                `).join('')}
                            </tbody>
                        </table>
                    `;
                    document.getElementById('suppliers-list').innerHTML = html;
                }
            } catch (error) {
                document.getElementById('suppliers-list').innerHTML = `<p class="error" style="display:block">Error loading suppliers</p>`;
            }
        }

        // Form submissions
        document.getElementById('product-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            const data = Object.fromEntries(formData);
            
            // Convert price and cost to numbers
            data.price = parseFloat(data.price);
            data.cost = parseFloat(data.cost);
            
            // Remove empty fields
            if (!data.category_id) delete data.category_id;
            if (!data.supplier_id) delete data.supplier_id;
            if (!data.description) delete data.description;
            
            try {
                const res = await fetch('/api/products', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });
                const result = await res.json();
                
                if (result.success) {
                    showMessage('product-success', 'Product added successfully!');
                    e.target.reset();
                    loadProducts();
                } else {
                    showMessage('product-error', result.error);
                }
            } catch (error) {
                showMessage('product-error', error.message);
            }
        });

        document.getElementById('category-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            const data = Object.fromEntries(formData);
            
            if (!data.description) delete data.description;
            
            try {
                const res = await fetch('/api/categories', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });
                const result = await res.json();
                
                if (result.success) {
                    showMessage('category-success', 'Category added successfully!');
                    e.target.reset();
                    loadCategories();
                } else {
                    showMessage('category-error', result.error);
                }
            } catch (error) {
                showMessage('category-error', error.message);
            }
        });

        document.getElementById('supplier-form').addEventListener('submit', async (e) => {
            e.preventDefault();
            const formData = new FormData(e.target);
            const data = Object.fromEntries(formData);
            
            // Remove empty fields
            Object.keys(data).forEach(key => {
                if (!data[key]) delete data[key];
            });
            
            try {
                const res = await fetch('/api/suppliers', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(data)
                });
                const result = await res.json();
                
                if (result.success) {
                    showMessage('supplier-success', 'Supplier added successfully!');
                    e.target.reset();
                    loadSuppliers();
                } else {
                    showMessage('supplier-error', result.error);
                }
            } catch (error) {
                showMessage('supplier-error', error.message);
            }
        });

        // Delete functions
        async function deleteProduct(id) {
            if (!confirm('Delete this product?')) return;
            
            try {
                const res = await fetch(`/api/products/${id}`, { method: 'DELETE' });
                const result = await res.json();
                
                if (result.success) {
                    loadProducts();
                } else {
                    alert('Error deleting product: ' + result.error);
                }
            } catch (error) {
                alert('Error: ' + error.message);
            }
        }

        async function deleteCategory(id) {
            if (!confirm('Delete this category? Products using this category will need to be updated.')) return;
            
            try {
                const res = await fetch(`/api/categories/${id}`, { method: 'DELETE' });
                const result = await res.json();
                
                if (result.success) {
                    loadCategories();
                    loadProducts();
                } else {
                    alert('Error deleting category: ' + result.error);
                }
            } catch (error) {
                alert('Error: ' + error.message);
            }
        }

        async function deleteSupplier(id) {
            if (!confirm('Delete this supplier? Products using this supplier will need to be updated.')) return;
            
            try {
                const res = await fetch(`/api/suppliers/${id}`, { method: 'DELETE' });
                const result = await res.json();
                
                if (result.success) {
                    loadSuppliers();
                    loadProducts();
                } else {
                    alert('Error deleting supplier: ' + result.error);
                }
            } catch (error) {
                alert('Error: ' + error.message);
            }
        }

        // Show success/error messages
        function showMessage(elementId, message) {
            const el = document.getElementById(elementId);
            el.textContent = message;
            el.style.display = 'block';
            setTimeout(() => {
                el.style.display = 'none';
            }, 5000);
        }
    </script>
</body>
</html>
