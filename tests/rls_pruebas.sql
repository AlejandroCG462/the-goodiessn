-- Cada línea dice qué DEBE pasar
\set ON_ERROR_STOP off
insert into public.admins values ('11111111-1111-1111-1111-111111111111');
set role anon;
\echo '1 anon lee menu (OK)'
select count(*) from platillos;
\echo '2 anon crea pedido (OK)'
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','7120000000','otro',current_date+1,'un kit por favor');
\echo '3 anon lee pedidos (ERROR)'
select * from pedidos;
\echo '4 anon cambia precios (ERROR)'
update platillos set precio=1;
\echo '5 anon pone estado (ERROR)'
insert into pedidos(nombre,telefono,tipo,fecha,mensaje,estado) values ('Ana','7120000001','otro',current_date+1,'un kit por favor','confirmado');
\echo '6 telefono invalido (ERROR)'
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','abc','otro',current_date+1,'un kit por favor');
\echo '7 fecha pasada (ERROR)'
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','7120000002','otro',current_date-5,'un kit por favor');
\echo '8 anon lee admins (ERROR)'
select * from admins;
\echo '9 cuarto pedido del mismo telefono (ERROR en el 4to)'
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','7120000000','otro',current_date+1,'pedido dos');
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','7120000000','otro',current_date+1,'pedido tres');
insert into pedidos(nombre,telefono,tipo,fecha,mensaje) values ('Ana','7120000000','otro',current_date+1,'pedido cuatro');
reset role; set role authenticated;
set request.jwt.claims = '{"sub":"22222222-2222-2222-2222-222222222222"}';
\echo '10 usuario NO admin ve pedidos (0 filas) y cambia precios (0 filas)'
select count(*) from pedidos;
update platillos set precio=1;
set request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111"}';
\echo '11 admin ve pedidos (3) y cambia estado (OK)'
select count(*) from pedidos;
update pedidos set estado='confirmado';
