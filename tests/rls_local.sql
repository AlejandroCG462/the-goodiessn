-- Simula los roles de Supabase en un Postgres local (no ejecutar en Supabase)
create role anon nologin; create role authenticated nologin;
create role authenticator login password 'local' noinherit; grant anon, authenticated to authenticator;
create schema auth;
create function auth.uid() returns uuid language sql stable as
$$ select nullif(current_setting('request.jwt.claims', true)::json->>'sub','')::uuid $$;
grant usage on schema auth, public to anon, authenticated;
alter default privileges in schema public grant all on tables to anon, authenticated;
