-- SOLO si ya habías ejecutado el schema.sql anterior
alter table public.pedidos drop constraint pedidos_tipo_check;
alter table public.pedidos add constraint pedidos_tipo_check
  check (tipo in ('rosca_reyes','kit_reposteria','menu_especial','domicilio','otro'));
alter table public.pedidos add constraint rosca_fecha check (tipo <> 'rosca_reyes' or
  (fecha <= date '2027-01-09' and fecha > (creado at time zone 'America/Mexico_City')::date));
