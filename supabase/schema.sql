-- Gabbit Database Schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT NOT NULL UNIQUE,
    nombre TEXT NOT NULL,
    rol TEXT NOT NULL DEFAULT 'vendedor' CHECK (rol IN ('administrador', 'vendedor')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Products table
CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre TEXT NOT NULL,
    sku TEXT NOT NULL UNIQUE,
    precio DECIMAL(10, 2) NOT NULL,
    activo BOOLEAN DEFAULT true,
    fecha_creacion TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Clients table
CREATE TABLE IF NOT EXISTS clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre TEXT NOT NULL,
    direccion TEXT NOT NULL,
    telefono TEXT NOT NULL,
    activo BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    cliente_id UUID NOT NULL REFERENCES clients(id),
    cliente_nombre TEXT NOT NULL,
    vendedor_id UUID NOT NULL REFERENCES users(id),
    vendedor_nombre TEXT NOT NULL,
    fecha_pedido TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    total_productos INTEGER DEFAULT 0,
    observaciones TEXT DEFAULT '',
    estatus TEXT DEFAULT 'pendiente' CHECK (estatus IN ('pendiente', 'confirmado', 'completado', 'cancelado'))
);

-- Order Details table
CREATE TABLE IF NOT EXISTS order_details (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    order_id UUID NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    producto_id UUID NOT NULL REFERENCES products(id),
    producto_nombre TEXT NOT NULL,
    cantidad INTEGER NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) NOT NULL
);

-- Row Level Security (RLS) Policies

-- Enable RLS on all tables
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_details ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users are viewable by authenticated users"
    ON users FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Users can update their own profile"
    ON users FOR UPDATE
    TO authenticated
    USING (auth.uid() = id);

-- Products policies
CREATE POLICY "Products are viewable by authenticated users"
    ON products FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Only admins can insert products"
    ON products FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

CREATE POLICY "Only admins can update products"
    ON products FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

-- Clients policies
CREATE POLICY "Clients are viewable by authenticated users"
    ON clients FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Only admins can insert clients"
    ON clients FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

CREATE POLICY "Only admins can update clients"
    ON clients FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

-- Orders policies
CREATE POLICY "Admins can view all orders"
    ON orders FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

CREATE POLICY "Sellers can view their own orders"
    ON orders FOR SELECT
    TO authenticated
    USING (vendedor_id = auth.uid());

CREATE POLICY "Sellers can insert orders"
    ON orders FOR INSERT
    TO authenticated
    WITH CHECK (vendedor_id = auth.uid());

CREATE POLICY "Only admins can update orders"
    ON orders FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM users
            WHERE id = auth.uid() AND rol = 'administrador'
        )
    );

-- Order Details policies
CREATE POLICY "Users can view order details for their orders"
    ON order_details FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_id
            AND (
                EXISTS (
                    SELECT 1 FROM users
                    WHERE id = auth.uid() AND rol = 'administrador'
                )
                OR orders.vendedor_id = auth.uid()
            )
        )
    );

CREATE POLICY "Sellers can insert order details"
    ON order_details FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_id AND orders.vendedor_id = auth.uid()
        )
    );

-- Create index for better query performance
CREATE INDEX IF NOT EXISTS idx_orders_vendedor_id ON orders(vendedor_id);
CREATE INDEX IF NOT EXISTS idx_orders_cliente_id ON orders(cliente_id);
CREATE INDEX IF NOT EXISTS idx_orders_fecha_pedido ON orders(fecha_pedido);
CREATE INDEX IF NOT EXISTS idx_order_details_order_id ON order_details(order_id);

-- Function to create admin user (run this manually after creating the project)
-- INSERT INTO users (id, email, nombre, rol) VALUES ('your-auth-uid', 'admin@gabbit.com', 'Administrador', 'administrador');