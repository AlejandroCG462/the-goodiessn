-- The Goodies: ejecutar completo en Supabase > SQL Editor
create table public.platillos (
  id bigint generated always as identity primary key,
  categoria text not null check (char_length(categoria) between 2 and 30),
  nombre text not null check (char_length(nombre) between 2 and 80),
  precio int not null check (precio between 1 and 2000),
  disponible boolean not null default true,
  unique (categoria, nombre)
);

create table public.pedidos (
  id bigint generated always as identity primary key,
  nombre text not null check (char_length(btrim(nombre)) between 2 and 60),
  telefono text not null check (telefono ~ '^[0-9]{10}$'),
  tipo text not null check (tipo in ('rosca_reyes','kit_reposteria','menu_especial','domicilio','otro')),
  fecha date not null,
  mensaje text not null check (char_length(btrim(mensaje)) between 5 and 500),
  estado text not null default 'nuevo' check (estado in ('nuevo','confirmado','entregado','cancelado')),
  creado timestamptz not null default now(),
  constraint rosca_fecha check (tipo <> 'rosca_reyes' or
    (fecha <= date '2027-01-09' and fecha > (creado at time zone 'America/Mexico_City')::date))
);
create index on public.pedidos (telefono, creado);
create index on public.pedidos (creado);

create table public.admins (user_id uuid primary key);

-- RLS en TODAS las tablas
alter table public.platillos enable row level security;
alter table public.pedidos  enable row level security;
alter table public.admins   enable row level security;  -- sin políticas: nadie la lee desde la web

create function public.es_admin() returns boolean
language sql stable security definer set search_path = '' as
$$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- Permisos mínimos (Supabase da de más por defecto, así que primero se quitan)
revoke all on public.platillos, public.pedidos, public.admins from anon, authenticated;
grant select on public.platillos to anon, authenticated;
grant insert, update, delete on public.platillos to authenticated;
grant insert (nombre, telefono, tipo, fecha, mensaje) on public.pedidos to anon, authenticated;
grant select, delete on public.pedidos to authenticated;
grant update (estado) on public.pedidos to authenticated;

create policy menu_publico on public.platillos for select using (disponible or public.es_admin());
create policy menu_admin on public.platillos for all to authenticated
  using (public.es_admin()) with check (public.es_admin());

create policy pedido_crear on public.pedidos for insert to anon, authenticated
  with check (fecha between (now() at time zone 'America/Mexico_City')::date
                        and (now() at time zone 'America/Mexico_City')::date + 90);
create policy pedido_ver    on public.pedidos for select to authenticated using (public.es_admin());
create policy pedido_editar on public.pedidos for update to authenticated
  using (public.es_admin()) with check (public.es_admin());
create policy pedido_borrar on public.pedidos for delete to authenticated using (public.es_admin());

-- Anti-spam: 3 por teléfono por hora y 60 en total por minuto
create function public.limitar_pedidos() returns trigger
language plpgsql security definer set search_path = '' as
$$
begin
  perform pg_advisory_xact_lock(712142);  -- evita saltarse el límite con envíos simultáneos
  if (select count(*) from public.pedidos where telefono = new.telefono and creado > now() - interval '1 hour') >= 3
     or (select count(*) from public.pedidos where creado > now() - interval '1 minute') >= 60 then
    raise exception 'Demasiadas solicitudes, intenta más tarde';
  end if;
  return new;
end $$;
create trigger limite_pedidos before insert on public.pedidos
  for each row execute function public.limitar_pedidos();
