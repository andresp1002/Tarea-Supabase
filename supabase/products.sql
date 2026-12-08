-- Tabla de productos para la actividad "Product Manager".
-- Ejecutar en Supabase -> SQL Editor.

create table if not exists public.products (
	id          uuid primary key default gen_random_uuid(),
	name        text        not null,
	description text        not null,
	price       numeric     not null check (price > 0),
	stock       integer     not null check (stock >= 0),
	category    text        not null,
	user_id     uuid        not null references auth.users (id) on delete cascade,
	created_at  timestamptz not null default now()
);

-- Row Level Security
alter table public.products enable row level security;

-- Permisos de tabla para usuarios con sesión (sin esto aparece "permission denied")
grant select, insert on public.products to authenticated;

-- Cada usuario solo puede insertar productos a su nombre
create policy "Usuarios insertan sus propios productos"
	on public.products for insert
	to authenticated
	with check (user_id = auth.uid());

-- Cada usuario solo ve sus propios productos
create policy "Usuarios ven sus propios productos"
	on public.products for select
	to authenticated
	using (user_id = auth.uid());
