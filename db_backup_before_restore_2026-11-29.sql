--
-- PostgreSQL database dump
--

\restrict j0XfyZjDHTtqC1lbd48EWxszXpUq4YN75ZzVUz7eaXiKKWoGvg2FrCftV9tJWSs

-- Dumped from database version 17.12
-- Dumped by pg_dump version 19.0

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone',
    'recovery_code'
);


--
-- Name: oauth_authorization_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending',
    'approved',
    'denied',
    'expired'
);


--
-- Name: oauth_client_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public',
    'confidential'
);


--
-- Name: oauth_registration_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_registration_type AS ENUM (
    'dynamic',
    'manual'
);


--
-- Name: oauth_response_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_response_type AS ENUM (
    'code'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


--
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in',
    'like',
    'ilike',
    'is',
    'match',
    'imatch',
    'isdistinct'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text,
	negate boolean
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: buckettype; Type: TYPE; Schema: storage; Owner: -
--

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
    revoke trigger on cron.job_run_details from postgres;
  END IF;
END;
$$;


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
begin
    if not exists (
        select 1
        from pg_catalog.pg_event_trigger_ddl_commands() ev
        join pg_catalog.pg_extension e on ev.objid = e.oid
        where e.extname = 'pg_graphql'
    ) then
        return;
    end if;

    drop function if exists graphql_public.graphql;
    create or replace function graphql_public.graphql(
        "operationName" text default null,
        query text default null,
        variables jsonb default null,
        extensions jsonb default null
    )
        returns jsonb
        language sql
    as $$
        select graphql.resolve(
            query := query,
            variables := coalesce(variables, '{}'),
            "operationName" := "operationName",
            extensions := extensions
        );
    $$;

    -- Attach the wrapper to the extension so DROP EXTENSION cascades to it,
    -- which in turn triggers set_graphql_placeholder to reinstall the "not enabled" stub.
    alter extension pg_graphql add function graphql_public.graphql(text, text, jsonb, jsonb);

    grant usage on schema graphql to postgres, anon, authenticated, service_role;
    grant execute on function graphql.resolve to postgres, anon, authenticated, service_role;
    grant usage on schema graphql to postgres with grant option;
    grant usage on schema graphql_public to postgres with grant option;
end;
$_$;


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8.0', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  cmd record;
  obj_schema text;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belong to
    obj_schema := CASE
      WHEN cmd.object_type IN ('trigger', 'rule')
        THEN (pg_identify_object_as_address(cmd.classid, cmd.objid, cmd.objsubid)).object_names[1]
      ELSE cmd.schema_name
    END;

    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  obj record;
  obj_schema text;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belonged to
    obj_schema := CASE
      WHEN obj.object_type IN ('trigger', 'rule') THEN obj.address_names[1]
      ELSE obj.schema_name
    END;

    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
            set search_path to ''
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: graphql(text, text, jsonb, jsonb); Type: FUNCTION; Schema: graphql_public; Owner: -
--

CREATE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL::text, query text DEFAULT NULL::text, variables jsonb DEFAULT NULL::jsonb, extensions jsonb DEFAULT NULL::jsonb) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $_$
  BEGIN
      RAISE DEBUG 'PgBouncer auth request: %', p_usename;

      RETURN QUERY
      SELECT
          rolname::text,
          CASE WHEN rolvaliduntil < now()
              THEN null
              ELSE rolpassword::text
          END
      FROM pg_authid
      WHERE rolname=$1 and rolcanlogin;
  END;
  $_$;


--
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
    -- Regclass of the table e.g. public.notes
    entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

    -- I, U, D, T: insert, update ...
    action realtime.action = (
        case wal ->> 'action'
            when 'I' then 'INSERT'
            when 'U' then 'UPDATE'
            when 'D' then 'DELETE'
            else 'ERROR'
        end
    );

    -- Is row level security enabled for the table
    is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

    subscriptions realtime.subscription[] = array_agg(subs)
        from
            realtime.subscription subs
        where
            subs.entity = entity_
            -- Filter by action early - only get subscriptions interested in this action
            -- action_filter column can be: '*' (all), 'INSERT', 'UPDATE', or 'DELETE'
            and (subs.action_filter = '*' or subs.action_filter = action::text);

    -- Subscription vars
    working_role regrole;
    working_selected_columns text[];
    claimed_role regrole;
    claims jsonb;

    subscription_id uuid;
    subscription_has_access bool;
    visible_to_subscription_ids uuid[] = '{}';

    -- structured info for wal's columns
    columns realtime.wal_column[];
    -- previous identity values for update/delete
    old_columns realtime.wal_column[];

    -- the same values as wal2json sent them, which is what filters compare against
    raw_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'columns') x;
    raw_old_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'identity') x;

    error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

    -- Primary jsonb output for record
    output jsonb;

    -- Loop record for iterating unique roles (outer loop)
    role_record record;
    -- Loop record for iterating unique selected_columns within a role (inner loop)
    cols_record record;
    -- Subscription ids visible at the role level (before fanning out by selected_columns)
    visible_role_sub_ids uuid[] = '{}';

begin
    perform set_config('role', null, true);

    columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'columns') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    old_columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'identity') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    for role_record in
        select claims_role
        from (select distinct claims_role from unnest(subscriptions)) t
        order by claims_role::text
    loop
        working_role := role_record.claims_role;

        -- Update `is_selectable` for columns and old_columns (once per role)
        columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(columns) c;

        old_columns =
                array_agg(
                    (
                        c.name,
                        c.type_name,
                        c.type_oid,
                        c.value,
                        c.is_pkey,
                        pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                    )::realtime.wal_column
                )
                from
                    unnest(old_columns) c;

        if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
            -- Fan out 400 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 400: Bad Request, no primary key']
                )::realtime.wal_rls;
            end loop;

        -- The claims role does not have SELECT permission to the primary key of entity
        elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
            -- Fan out 401 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 401: Unauthorized']
                )::realtime.wal_rls;
            end loop;

        else
            -- Create the prepared statement (once per role)
            if is_rls_enabled and action <> 'DELETE' then
                if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                    deallocate walrus_rls_stmt;
                end if;
                execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
            end if;

            -- Collect all visible subscription IDs for this role (filter check + RLS check)
            visible_role_sub_ids = '{}';

            for subscription_id, claims in (
                    select
                        subs.subscription_id,
                        subs.claims
                    from
                        unnest(subscriptions) subs
                    where
                        subs.entity = entity_
                        and subs.claims_role = working_role
                        and (
                            realtime.is_visible_through_filters(raw_columns, subs.filters)
                            or (
                              action = 'DELETE'
                              and realtime.is_visible_through_filters(raw_old_columns, subs.filters)
                            )
                        )
            ) loop

                if not is_rls_enabled or action = 'DELETE' then
                    visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                else
                    -- Check if RLS allows the role to see the record
                    perform
                        -- Trim leading and trailing quotes from working_role because set_config
                        -- doesn't recognize the role as valid if they are included
                        set_config('role', trim(both '"' from working_role::text), true),
                        set_config('request.jwt.claims', claims::text, true);

                    execute 'execute walrus_rls_stmt' into subscription_has_access;

                    -- Reset the role on every FOR..LOOP batch execution.
                    -- The first batch of 10 rows is pre-fetched using the current connection role (PG internal behaviour)
                    -- then we have to reset it again otherwise it would use the role defined in the `set_config` above
                    -- to fetch the remaining rows when rows>10, which could be a user-defined role that lacks execution grants.
                    -- The flow is:
                    --   1. run batch with conn role
                    --   2. set_config working_role
                    --   3. execute walrus
                    --   4. reset role (revert)
                    --   5. repeat
                    perform set_config('role', null, true);

                    if subscription_has_access then
                        visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                    end if;
                end if;
            end loop;

            perform set_config('role', null, true);

            -- Inner loop: per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;

                output = jsonb_build_object(
                    'schema', wal ->> 'schema',
                    'table', wal ->> 'table',
                    'type', action,
                    'commit_timestamp', to_char(
                        ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                        'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
                    ),
                    'columns', (
                        select
                            jsonb_agg(
                                jsonb_build_object(
                                    'name', pa.attname,
                                    'type', pt.typname
                                )
                                order by pa.attnum asc
                            )
                        from
                            pg_attribute pa
                            join pg_type pt
                                on pa.atttypid = pt.oid
                            left join (
                                select unnest(conkey) as pkey_attnum
                                from pg_constraint
                                where conrelid = entity_ and contype = 'p'
                            ) pk on pk.pkey_attnum = pa.attnum
                        where
                            attrelid = entity_
                            and attnum > 0
                            and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
                            and (working_selected_columns is null or pa.attname = any(working_selected_columns) or pk.pkey_attnum is not null)
                    )
                )
                -- Add "record" key for insert and update
                || case
                    when action in ('INSERT', 'UPDATE') then
                        jsonb_build_object(
                            'record',
                            (
                                select
                                    jsonb_object_agg(
                                        -- if unchanged toast, get column name and value from old record
                                        coalesce((c).name, (oc).name),
                                        case
                                            when (c).name is null then (oc).value
                                            else (c).value
                                        end
                                    )
                                from
                                    unnest(columns) c
                                    full outer join unnest(old_columns) oc
                                        on (c).name = (oc).name
                                where
                                    coalesce((c).is_selectable, (oc).is_selectable)
                                    and (working_selected_columns is null or coalesce((c).name, (oc).name) = any(working_selected_columns) or coalesce((c).is_pkey, (oc).is_pkey))
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            )
                        )
                    else '{}'::jsonb
                end
                -- Add "old_record" key for update and delete
                || case
                    when action = 'UPDATE' then
                        jsonb_build_object(
                                'old_record',
                                (
                                    select jsonb_object_agg((c).name, (c).value)
                                    from unnest(old_columns) c
                                    where
                                        (c).is_selectable
                                        and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                        and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                )
                            )
                    when action = 'DELETE' then
                        jsonb_build_object(
                            'old_record',
                            (
                                select jsonb_object_agg((c).name, (c).value)
                                from unnest(old_columns) c
                                where
                                    (c).is_selectable
                                    and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                    and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                            )
                        )
                    else '{}'::jsonb
                end;

                -- Filter visible_role_sub_ids to those matching the current selected_columns group
                visible_to_subscription_ids = coalesce(
                    (
                        select array_agg(s.subscription_id)
                        from unnest(subscriptions) s
                        where s.claims_role = working_role
                          and (s.selected_columns is not distinct from working_selected_columns)
                          and s.subscription_id = any(visible_role_sub_ids)
                    ),
                    '{}'::uuid[]
                );

                return next (
                    output,
                    is_rls_enabled,
                    visible_to_subscription_ids,
                    case
                        when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                        else '{}'
                    end
                )::realtime.wal_rls;
            end loop;

        end if;
    end loop;

    perform set_config('role', null, true);
end;
$$;


--
-- Name: authorize(text, text, text, text, text, text[], text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.authorize(role_name text, topic_name text, claims text, sub text, headers text, read_extensions text[], write_extensions text[], OUT read_allowed boolean[], OUT write_allowed boolean[]) RETURNS record
    LANGUAGE plpgsql
    AS $$
declare
  probe_ids uuid[];
  probe_inserted_at timestamp := now() at time zone 'utc';
  visible_ids uuid[];
  ext text;
  allowed boolean;
begin
  -- The probe inserts are rolled back, but they still give the transaction an xid, so it ends
  -- in a commit. Nothing durable was written, so skip waiting on the WAL flush and sync standbys.
  -- Set outside the block below, whose rollback would undo it.
  perform set_config('synchronous_commit', 'off', true);

  -- The RAISE at the end of this block rolls back everything in it.
  begin
    probe_ids := array(select gen_random_uuid() from unnest(read_extensions));

    insert into realtime.messages (id, topic, extension, inserted_at, updated_at)
    select p.id, topic_name, p.extension, probe_inserted_at, probe_inserted_at
    from unnest(probe_ids, read_extensions) as p(id, extension);

    perform set_config('role', role_name, true),
            set_config('realtime.topic', topic_name, true),
            set_config('request.jwt.claims', claims, true),
            set_config('request.jwt.claim.sub', sub, true),
            set_config('request.jwt.claim.role', role_name, true),
            set_config('request.headers', headers, true);

    -- One lookup for every probe, by the full primary key. Skipped without probes, so the
    -- SELECT policies are not planned for a write.
    if cardinality(probe_ids) > 0 then
      visible_ids := array(
        select m.id
        from realtime.messages m
        where m.inserted_at = probe_inserted_at
          and m.id = any(probe_ids));
    end if;

    read_allowed := array(
      select p.id = any(visible_ids)
      from unnest(probe_ids) with ordinality as p(id, n)
      order by p.n);

    write_allowed := '{}';

    foreach ext in array write_extensions loop
      begin
        insert into realtime.messages (topic, extension, inserted_at, updated_at)
        values (topic_name, ext, now() at time zone 'utc', now() at time zone 'utc');

        allowed := true;
      exception when insufficient_privilege then
        allowed := false;
      end;

      write_allowed := write_allowed || allowed;
    end loop;

    raise sqlstate 'RTA01';
  exception when sqlstate 'RTA01' then
    null;
  end;
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
declare
  res jsonb;
begin
  if type_::text = 'bytea' then
    return to_jsonb(val);
  end if;
  execute format('select to_jsonb(%L::'|| type_::text || ')', val) into res;
  return res;
end
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
/*
Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
*/
declare
    op_symbol text = (
        case
            when op = 'eq' then '='
            when op = 'neq' then '!='
            when op = 'lt' then '<'
            when op = 'lte' then '<='
            when op = 'gt' then '>'
            when op = 'gte' then '>='
            when op = 'in' then '= any'
            else 'UNKNOWN OP'
        end
    );
    res boolean;
begin
    execute format(
        'select %L::'|| type_::text || ' ' || op_symbol
        || ' ( %L::'
        || (
            case
                when op = 'in' then type_::text || '[]'
                else type_::text end
        )
        || ')', val_1, val_2) into res;
    return res;
end;
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text, negate boolean) RETURNS boolean
    LANGUAGE plpgsql STABLE
    AS $$
declare
    op_symbol text;
    res boolean;
begin
    -- IS DISTINCT FROM / IS NOT DISTINCT FROM: infix, both sides typed literals
    if op = 'isdistinct' then
        execute format(
            'select %L::%s %s %L::%s',
            val_1,
            type_::text,
            case when negate then 'IS NOT DISTINCT FROM' else 'IS DISTINCT FROM' end,
            val_2,
            type_::text
        ) into res;
        return res;
    end if;

    -- IS requires a keyword RHS (NULL, TRUE, FALSE, UNKNOWN), not a typed literal
    if op = 'is' then
        if val_2 not in ('null', 'true', 'false', 'unknown') then
            raise exception 'invalid value for is filter: must be null, true, false, or unknown';
        end if;
        execute format(
            'select %L::%s %s %s',
            val_1,
            type_::text,
            case when negate then 'IS NOT' else 'IS' end,
            upper(val_2)
        ) into res;
        return res;
    end if;

    op_symbol = case
        when op = 'eq'    then '='
        when op = 'neq'   then '!='
        when op = 'lt'    then '<'
        when op = 'lte'   then '<='
        when op = 'gt'    then '>'
        when op = 'gte'   then '>='
        when op = 'in'    then '= any'
        when op = 'like'   then 'LIKE'
        when op = 'ilike'  then 'ILIKE'
        when op = 'match'  then '~'
        when op = 'imatch' then '~*'
        else null
    end;

    if op_symbol is null then
        raise exception 'unsupported equality operator: %', op::text;
    end if;

    execute format(
        'select %L::%s %s (%L::%s)',
        val_1,
        type_::text,
        op_symbol,
        val_2,
        case when op = 'in' then type_::text || '[]' else type_::text end
    ) into res;

    return case when negate then not res else res end;
end;
$$;


--
-- Name: filters_hash(realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.filters_hash(filters realtime.user_defined_filter[]) RETURNS bytea
    LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
  select pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 0))
      || pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 1))
$$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
    select
        filters is null
        or array_length(filters, 1) is null
        or coalesce(
            count(col.name) = count(1)
            and sum(
                realtime.check_equality_op(
                    op:=f.op,
                    type_:=coalesce(col.type_oid::regtype, col.type_name::regtype),
                    val_1:=col.value #>> '{}',
                    val_2:=f.value,
                    negate:=coalesce(f.negate, false)
                )::int
            ) filter (where col.name is not null) = count(col.name),
            false
        )
    from
        unnest(filters) f
        left join unnest(columns) col
            on f.column_name = col.name;
$$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures pg_logical_slot_get_changes is called exactly once
  w2j AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         pg_logical_slot_get_changes(
           slot_name, null, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM w2j
    WHERE w2j.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM w2j,
         realtime.apply_rls(
           wal := w2j.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE w2j.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: list_changes_sync(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes_sync(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures the slot is read exactly once.
  consumed AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         realtime.settled_changes(
           slot_name, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM consumed
    WHERE consumed.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM consumed,
         realtime.apply_rls(
           wal := consumed.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE consumed.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  SELECT
    realtime.wal2json_escape_identifier(nsp.nspname::text)
    || '.'
    || realtime.wal2json_escape_identifier(pc.relname::text)
  FROM pg_class pc
  JOIN pg_namespace nsp ON pc.relnamespace = nsp.oid
  WHERE pc.oid = entity
$$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
  final_payload jsonb;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    -- Check if payload has an 'id' key, if not, add the generated UUID
    IF payload ? 'id' THEN
      final_payload := payload;
    ELSE
      final_payload := jsonb_set(payload, '{id}', to_jsonb(generated_id));
    END IF;

    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, payload, event, topic, private, extension)
    VALUES (generated_id, final_payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: send_binary(bytea, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send_binary(payload bytea, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, binary_payload, event, topic, private, extension)
    VALUES (generated_id, payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: settled_changes(name, integer, text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.settled_changes(slot_name name, max_changes integer, VARIADIC opts text[]) RETURNS TABLE(lsn pg_lsn, xid xid, data text)
    LANGUAGE plpgsql
    AS $$
declare
  upto pg_lsn;
  total bigint;
  xids xid[];
  starts bigint[];
  snapshot pg_snapshot;
  running_xids xid[];
  xmax_age int;
  cut bigint;
begin
  -- Each statement in a volatile function takes its own snapshot, which is what lets the
  -- check below see a writer that was still in flight when the peek ran. Under REPEATABLE
  -- READ the snapshot never advances, so a deferred change would never be released.
  if current_setting('transaction_isolation') <> 'read committed' then
    raise exception 'realtime.settled_changes requires READ COMMITTED';
  end if;

  -- The peek and the read below cover the same WAL, so the read cannot reach a commit the
  -- check never saw.
  upto := pg_current_wal_flush_lsn();

  -- One entry per transaction, in commit order: its xid and the position of its first
  -- change. The peek uses the caller's own options, so max_changes counts exactly what the
  -- read counts. A non-transactional logical message is emitted as soon as it is decoded,
  -- tagged with the xid of whatever transaction wrote it, so it does not mark where that
  -- transaction starts.
  select coalesce(sum(g.n), 0),
         array_agg(g.x order by g.first) filter (where g.first is not null),
         array_agg(g.first order by g.first) filter (where g.first is not null)
    into total, xids, starts
    from (
      select p.xid as x, count(*) as n,
             min(p.ord) filter (where not case
               when starts_with(p.data, '{"action":"M"') then (p.data::jsonb->>'transactional')::boolean is false
               else false
             end) as first
      from pg_logical_slot_peek_changes(slot_name, upto, max_changes, variadic opts)
           with ordinality as p(lsn, xid, data, ord)
      group by p.xid
    ) g;

  -- Nothing for the caller, but the slot still has to move past what the peek covered.
  if total = 0 then
    perform pg_replication_slot_advance(slot_name, upto);
    return;
  end if;

  if xids is not null then
    -- Taken after the peek is materialized, so a writer that was still in flight during
    -- decoding is guaranteed to show up here.
    snapshot := pg_current_snapshot();

    -- A commit record reaches the WAL before the writer leaves the proc array, so a change
    -- can be decoded while its row is invisible. apply_rls would resolve a policy against a
    -- row it cannot see and authorize it for nobody, while the read consumed it regardless.
    --
    -- xip lists transactions running when the snapshot was taken. It does not cover a writer
    -- whose xid sits at or beyond xmax, which never appears there, so the horizon is checked
    -- too. age() counts backwards from the current xid and so compares correctly across
    -- wraparound.
    select coalesce(array_agg(running.x::xid), array[]::xid[])
      into running_xids
      from pg_snapshot_xip(snapshot) running(x);
    xmax_age := age(pg_snapshot_xmax(snapshot)::xid);

    select min(u.s) into cut
      from unnest(xids, starts) as u(x, s)
      where u.x = any(running_xids) or age(u.x) <= xmax_age;
  end if;

  -- The read stops right after the commit that brings its count to upto_nchanges, so the
  -- count of changes in front of the first unsettled transaction stops it just before that
  -- transaction.
  if cut is null then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, max_changes, variadic opts) p;
  elsif cut > 1 then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, (cut - 1)::int, variadic opts) p;
  end if;
end;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare
    col_names text[] = coalesce(
            array_agg(a.attname order by a.attnum),
            '{}'::text[]
        )
        from
            pg_catalog.pg_attribute a
        where
            a.attrelid = new.entity
            and a.attnum > 0
            and not a.attisdropped
            and pg_catalog.has_column_privilege(
                (new.claims ->> 'role'),
                a.attrelid,
                a.attnum,
                'SELECT'
            );
    filter realtime.user_defined_filter;
    col_type regtype;
    in_val jsonb;
    selected_col text;
begin
    for filter in select * from unnest(new.filters) loop
        if not filter.column_name = any(col_names) then
            raise exception 'invalid column for filter %', filter.column_name;
        end if;

        col_type = (
            select atttypid::regtype
            from pg_catalog.pg_attribute
            where attrelid = new.entity
                  and attname = filter.column_name
        );
        if col_type is null then
            raise exception 'failed to lookup type for column %', filter.column_name;
        end if;

        if filter.op = 'in'::realtime.equality_op then
            in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
            if coalesce(jsonb_array_length(in_val), 0) > 100 then
                raise exception 'too many values for `in` filter. Maximum 100';
            end if;
        elsif filter.op = 'is'::realtime.equality_op then
            -- `is` requires a keyword RHS rather than a typed literal
            if filter.value not in ('null', 'true', 'false', 'unknown') then
                raise exception 'invalid value for is filter: must be null, true, false, or unknown';
            end if;
            -- IS NULL works for any type, but IS TRUE/FALSE/UNKNOWN require a boolean
            -- operand. Reject the non-null keywords on non-boolean columns here so they
            -- don't abort apply_rls at WAL time.
            if filter.value <> 'null' and col_type <> 'boolean'::regtype then
                raise exception 'is % filter requires a boolean column, got %', filter.value, col_type::text;
            end if;
        elsif filter.op in ('like'::realtime.equality_op, 'ilike'::realtime.equality_op) then
            -- like/ilike apply the text pattern operator (~~); reject column types that
            -- have no such operator instead of failing at WAL time
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = '~~' and oprleft = col_type
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
        elsif filter.op in ('match'::realtime.equality_op, 'imatch'::realtime.equality_op) then
            -- match/imatch apply the regex operators ~ / ~*; reject column types that have
            -- no such operator (e.g. integer) instead of failing at WAL time, mirroring the
            -- like/ilike guard above.
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = case when filter.op = 'imatch'::realtime.equality_op then '~*' else '~' end
                  and oprleft = col_type
                  and oprright = col_type
                  and oprresult = 'boolean'::regtype
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
            -- validate the regex eagerly so a bad pattern is rejected here, not inside
            -- apply_rls where it would abort the WAL stream for the entity
            begin
                perform '' ~ filter.value;
            exception when others then
                raise exception 'invalid regular expression for % filter: %', filter.op::text, sqlerrm;
            end;
        else
            -- eq/neq/lt/lte/gt/gte: value must be coercable to the type
            perform realtime.cast(filter.value, col_type);
        end if;
    end loop;

    if new.selected_columns is not null then
        for selected_col in select * from unnest(new.selected_columns) loop
            if not selected_col = any(col_names) then
                raise exception 'invalid column for select %', selected_col;
            end if;
        end loop;
    end if;

    -- Apply consistent order to filters so the unique constraint can't be tricked by a
    -- different filter order. negate is part of the sort key.
    new.filters = coalesce(
        array_agg(f order by f.column_name, f.op, f.value, f.negate),
        '{}'
    ) from unnest(new.filters) f;

    -- Normalize selected_columns order so ARRAY['a','b'] and ARRAY['b','a'] are treated
    -- as the same subscription group in apply_rls. Preserve an empty array as '{}'
    -- ("primary keys only") so it stays distinct from NULL ("all columns"); array_agg
    -- over an empty set would otherwise collapse '{}' back to NULL.
    if new.selected_columns is not null then
        new.selected_columns = coalesce(
            (
                select array_agg(c order by c)
                from unnest(new.selected_columns) c
            ),
            '{}'::text[]
        );
    end if;

    return new;
end;
$$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: wal2json_escape_identifier(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.wal2json_escape_identifier(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  -- Prefix `\`, `,`, `.`, and any whitespace with `\`
  SELECT regexp_replace(name, '([\\,.[:space:]])', '\\\1', 'g')
$$;


--
-- Name: allow_any_operation(text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_any_operation(expected_operations text[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT CASE
      WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
      ELSE raw_operation
    END AS current_operation
    FROM current_operation
  )
  SELECT EXISTS (
    SELECT 1
    FROM normalized n
    CROSS JOIN LATERAL unnest(expected_operations) AS expected_operation
    WHERE expected_operation IS NOT NULL
      AND expected_operation <> ''
      AND n.current_operation = CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END
  );
$$;


--
-- Name: allow_only_operation(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_only_operation(expected_operation text) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT
      CASE
        WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
        ELSE raw_operation
      END AS current_operation,
      CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END AS requested_operation
    FROM current_operation
  )
  SELECT CASE
    WHEN requested_operation IS NULL OR requested_operation = '' THEN FALSE
    ELSE COALESCE(current_operation = requested_operation, FALSE)
  END
  FROM normalized;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_lifecycle_objects(uuid[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_lifecycle_objects(object_ids uuid[]) RETURNS TABLE(id uuid, is_delete_marker boolean, metadata jsonb)
    LANGUAGE plpgsql
    AS $$
DECLARE
    object_id uuid;
    deleted_row storage.objects%ROWTYPE;
    deleted_ids uuid[];
    deleted_markers boolean[];
    deleted_metadata jsonb[];
    bulk_deleted boolean := false;
BEGIN
    -- Surface pre-existing deferred violations instead of treating them as blocked rows.
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM set_config('storage.allow_delete_query', 'true', true);

    -- One subxact keeps the subxid cache from overflowing; rows return only once it commits.
    BEGIN
        WITH deleted AS (
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = ANY(object_ids) AND object_row.archived_at IS NOT NULL
              RETURNING object_row.id, object_row.is_delete_marker, object_row.metadata
        )
        SELECT array_agg(deleted.id), array_agg(deleted.is_delete_marker), array_agg(deleted.metadata)
          INTO deleted_ids, deleted_markers, deleted_metadata
          FROM deleted;
        bulk_deleted := true;
    EXCEPTION
        WHEN OTHERS THEN
            -- User triggers may use insufficient_privilege to block a row.
            IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                RAISE;
            END IF;
    END;
    IF bulk_deleted THEN
        RETURN QUERY SELECT * FROM unnest(deleted_ids, deleted_markers, deleted_metadata);
        RETURN;
    END IF;

    FOREACH object_id IN ARRAY object_ids LOOP
        BEGIN
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = object_id AND object_row.archived_at IS NOT NULL
              RETURNING object_row.* INTO deleted_row;
            IF FOUND THEN
                id := deleted_row.id;
                is_delete_marker := deleted_row.is_delete_marker;
                metadata := deleted_row.metadata;
                RETURN NEXT;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
$$;


--
-- Name: enforce_bucket_lifecycle_service_role(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_lifecycle_service_role() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
  IF current_user::text IS DISTINCT FROM TG_ARGV[0] THEN
    -- Keep this check AFTER caller RLS accepts the proposed row. The API
    -- recognizes this exact signal after rolling back its permission probe.
    RAISE EXCEPTION 'bucket control columns may only be changed by the configured storage service role'
      USING ERRCODE = 'PST01',
            SCHEMA = TG_TABLE_SCHEMA,
            TABLE = TG_TABLE_NAME,
            CONSTRAINT = TG_NAME;
  END IF;

  RETURN NULL;
END;
$$;


--
-- Name: enforce_bucket_name_length(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_name_length() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


--
-- Name: enforce_versioning_status_transition(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_versioning_status_transition() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.versioning_status = OLD.versioning_status THEN
        RETURN NEW;
    END IF;

    IF NEW.versioning_status = 'DISABLED' OR
       (OLD.versioning_status = 'DISABLED' AND NEW.versioning_status = 'SUSPENDED') THEN
        RAISE EXCEPTION 'Cannot transition bucket versioning status from % to %',
            OLD.versioning_status, NEW.versioning_status;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Get the last path segment (the actual filename)
    SELECT _parts[array_length(_parts, 1)] INTO _filename;
    -- Extract extension: reverse, split on '.', then reverse again
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    RETURN _parts[array_length(_parts, 1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


--
-- Name: get_common_prefix(text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_common_prefix(p_key text, p_prefix text, p_delimiter text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
SELECT CASE
    WHEN p_delimiter <> ''
         AND position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1)) > 0
    THEN left(
        p_key,
        length(p_prefix)
            + position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1))
            + length(p_delimiter) - 1
    )
    ELSE NULL
END;
$$;


--
-- Name: get_size_by_bucket(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket(noncurrent_versions text DEFAULT 'include'::text, delete_markers text DEFAULT 'include'::text) RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'include');
    delete_markers := COALESCE(delete_markers, 'include');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'include';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'include';
    END IF;

    return query
        select sum((metadata->>'size')::bigint)::bigint as size, obj.bucket_id
        from "storage".objects as obj
        where (noncurrent_versions != 'exclude' OR obj.archived_at IS NULL)
          and (noncurrent_versions != 'only' OR obj.archived_at IS NOT NULL)
          and (delete_markers != 'exclude' OR NOT obj.is_delete_marker)
          and (delete_markers != 'only' OR obj.is_delete_marker)
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text, raw_prefix_param text DEFAULT NULL::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE sql STABLE
    AS $_$
WITH candidates AS (
    SELECT
        upload.key AS object_key,
        CASE
            WHEN position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0
            THEN left(
                upload.key,
                length(coalesce($7, $2))
                    + position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1))
                    + length($3) - 1
            )
            ELSE upload.key
        END AS result_key,
        upload.id,
        upload.created_at,
        position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0 AS is_common_prefix
    FROM storage.s3_multipart_uploads AS upload
    WHERE upload.bucket_id = $1
      AND upload.key COLLATE "C" LIKE $2 || '%'
), filtered AS (
    SELECT candidate.*
    FROM candidates AS candidate
    WHERE $5 = ''
       OR candidate.result_key COLLATE "C" > $5
       OR (
           candidate.result_key COLLATE "C" = $5
           AND NOT candidate.is_common_prefix
           AND $6 <> ''
           -- A completed or aborted marker repeats the remaining same-key uploads.
           AND COALESCE(
               (candidate.created_at, candidate.id COLLATE "C") > (
                   SELECT marker.created_at, marker.id COLLATE "C"
                   FROM storage.s3_multipart_uploads AS marker
                   WHERE marker.bucket_id = $1
                     AND marker.key COLLATE "C" = $5
                     AND marker.id = $6
               ),
               TRUE
           )
       )
), ranked AS (
    SELECT
        filtered.*,
        row_number() OVER (
            PARTITION BY filtered.result_key COLLATE "C"
            ORDER BY filtered.created_at, filtered.id COLLATE "C"
        ) AS prefix_rank
    FROM filtered
)
SELECT ranked.result_key, ranked.id, ranked.created_at
FROM ranked
WHERE NOT ranked.is_common_prefix OR ranked.prefix_rank = 1
ORDER BY ranked.result_key COLLATE "C", ranked.created_at, ranked.id COLLATE "C"
LIMIT $4;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text, text, text, text, timestamp with time zone, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(_bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, next_token_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, next_token_version text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;

    -- Configuration
    v_is_asc BOOLEAN;
    v_prefix TEXT;
    v_start TEXT;
    v_start_relative TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;

    -- true when noncurrent_versions can return >1 row per name; keeps them
    -- ordered most-recent-first and lets pagination resume mid-key
    v_multi_row BOOLEAN;
    v_name_order TEXT;
    v_exact_range_predicate TEXT;
    v_strict_range_predicate TEXT;
    v_inclusive_range_predicate TEXT;

    -- Seek state for the current name. archived_at is normalized to JavaScript's
    -- millisecond precision and version breaks ties within the same millisecond.
    -- Current rows use 'infinity'; NULL means no tiebreak has been established.
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_cursor_is_folder BOOLEAN;
    v_count INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_batch_query_strict TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_is_asc := lower(coalesce(sort_order, 'asc')) = 'asc';
    v_prefix := coalesce(prefix_param, '');
    v_start := CASE WHEN coalesce(next_token, '') <> '' THEN next_token ELSE coalesce(start_after, '') END;
    v_file_batch_size := LEAST(GREATEST(max_keys * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');
    v_name_order := CASE WHEN v_is_asc THEN 'ASC' ELSE 'DESC' END;

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Calculate upper bound for prefix filtering (bytewise, using COLLATE "C")
    IF v_prefix = '' THEN
        v_upper_bound := NULL;
    ELSE
        v_upper_bound := left(v_prefix, -1) || chr(ascii(right(v_prefix, 1)) + 1);
    END IF;

    -- Keep caller-provided cursors inside the requested prefix range.
    IF v_start <> '' AND v_upper_bound IS NOT NULL THEN
        IF v_is_asc THEN
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                v_start := '';
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                RETURN;
            END IF;
        ELSE
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                RETURN;
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                v_start := '';
            END IF;
        END IF;
    END IF;

    v_start_relative := substring(v_start FROM length(v_prefix) + 1);

    -- Direction affects only the indexed name range and its ordering. Cursor
    -- state transitions and within-key version ordering stay shared.
    IF v_is_asc THEN
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" > $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" >= $2';
        IF v_upper_bound IS NOT NULL THEN
            v_exact_range_predicate := 'o.name COLLATE "C" < $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" < $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" < $3';
        END IF;
    ELSE
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" < $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" < $2';
        IF v_prefix <> '' THEN
            v_exact_range_predicate := 'o.name COLLATE "C" >= $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" >= $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" >= $3';
        END IF;
    END IF;

    -- Build batch query (dynamic SQL - called infrequently, amortized over many rows)
    -- The multi-row order matches the externally serialized cursor exactly:
    -- archived_at at millisecond precision, then version as the final tiebreak.
    --
    -- When v_multi_row, the seek is a keyset tuple comparison ("name > $2 OR
    -- (name = $2 AND tiebreak)") - Postgres won't split that OR into indexable
    -- form (confirmed even with fully literal values), so as one WHERE clause
    -- it forces a full bucket scan filtered row-by-row. Splitting it into two
    -- independently-indexable branches (exact name match with the tiebreak
    -- filter, vs. strictly-past names) combined with UNION ALL lets each
    -- branch keep name as a real index condition; the outer ORDER BY/LIMIT
    -- re-merges them into the same page the single query used to produce.
    IF v_multi_row THEN
        v_batch_query := format(
            $sql$
            SELECT *
            FROM (
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND o.name COLLATE "C" = $2
                      AND %s
                      AND NOT $7::boolean
                      AND (
                          $5::timestamptz IS NULL
                          OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < $5
                          OR (
                              COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = $5
                              AND COALESCE(o.version, '') > $6
                          )
                      )
                      %s
                    ORDER BY
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
                UNION ALL
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND %s
                      %s
                    ORDER BY
                        o.name COLLATE "C" %s,
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
            ) sub
            ORDER BY
                sub.name COLLATE "C" %s,
                COALESCE(date_trunc('milliseconds', sub.archived_at), 'infinity'::timestamptz) DESC,
                COALESCE(sub.version, '') ASC
            LIMIT $4
            $sql$,
            v_exact_range_predicate,
            v_version_filter,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order,
            v_name_order
        );
    ELSE
        v_batch_query := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_inclusive_range_predicate,
            v_version_filter,
            v_name_order
        );

        -- Strict counterpart of the query above: used once the single-row
        -- ASC batch advance (below) has left v_next_seek pointing at the
        -- last row already emitted, so an inclusive predicate would
        -- re-match it forever. Only single-row mode ever sets strict mode,
        -- so this variant is never needed when v_multi_row.
        v_batch_query_strict := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order
        );
    END IF;

    -- The static peek predicates cannot use the partial delete-marker index
    -- once PL/pgSQL switches to a generic plan because whether
    -- is_delete_marker is required remains parameter-dependent. Reuse the
    -- already-specialized batch query with a one-row limit for this sparse
    -- filter so the plan sees a literal `o.is_delete_marker` predicate.
    IF delete_markers = 'only' THEN
        v_delete_marker_peek_query :=
            'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        IF NOT v_multi_row THEN
            v_delete_marker_peek_query_strict :=
                'SELECT marker_page.name FROM (' || v_batch_query_strict || ') marker_page LIMIT 1';
        END IF;
    END IF;

    -- ========================================================================
    -- SEEK INITIALIZATION: Determine starting position
    -- ========================================================================
    IF v_start = '' THEN
        IF v_is_asc THEN
            v_next_seek := v_prefix;
        ELSE
            -- DESC without cursor performs one specialized initial seek so
            -- partial current-version and delete-marker indexes remain available.
            EXECUTE format(
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY o.name COLLATE "C" DESC LIMIT 1',
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND o.name COLLATE "C" >= $2 AND o.name COLLATE "C" < $3'
                    ELSE ''
                END,
                v_version_filter
            )
            INTO v_next_seek
            USING _bucket_id, v_prefix, v_upper_bound;

            IF v_next_seek IS NOT NULL THEN
                v_next_seek := v_next_seek || delimiter_param;
            ELSE
                RETURN;
            END IF;
        END IF;
    ELSE
        -- Folder continuation tokens retain their trailing delimiter. A
        -- delimiter-less startAfter is always a literal key boundary.
        v_cursor_is_folder := delimiter_param <> ''
            AND v_start_relative <> ''
            AND right(v_start_relative, length(delimiter_param)) = delimiter_param;

        IF v_cursor_is_folder THEN
            v_next_seek := CASE
                WHEN right(v_start, length(delimiter_param)) = delimiter_param
                    THEN v_start
                ELSE v_start || delimiter_param
            END;
            IF v_is_asc THEN
                v_next_seek := left(v_next_seek, -1)
                    || chr(ascii(right(v_next_seek, 1)) + 1);
            END IF;
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- leaf object: when v_multi_row, stay on v_start with the
            -- caller-supplied tiebreak so a page boundary mid-key resumes
            -- that key's remaining rows instead of skipping them. Truncate
            -- to milliseconds like every other v_next_seek_at assignment -
            -- harmless today since object.ts's cursor always round-trips
            -- through JS Date first, but this shouldn't rely on that.
            IF v_multi_row THEN
                v_next_seek := v_start;
                v_next_seek_at := date_trunc('milliseconds', next_token_archived_at);
                v_next_seek_version := coalesce(next_token_version, '');
                v_next_seek_strict := coalesce(next_token, '') = '';
            ELSIF v_is_asc THEN
                v_next_seek := v_start;
                v_next_seek_strict := true;
            ELSE
                v_next_seek := v_start;
            END IF;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= max_keys;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;

        -- STEP 1: PEEK using STATIC SQL (plan cached, very fast)
        -- v_multi_row is branched here (rather than folded into the WHERE
        -- clause as a bound parameter) so each concrete query keeps an
        -- unconditional seek predicate - once PL/pgSQL switches to its
        -- cached generic plan (after 5 calls), a parameter-gated
        -- "(NOT v_multi_row AND name >= $x) OR (v_multi_row AND ...)"
        -- predicate stops the planner from using name as an index
        -- condition at all, degrading every subsequent peek to a full
        -- index scan filtered row-by-row instead of a bounded range scan.
        -- v_multi_row's seek predicate is a keyset tuple comparison
        -- ("name > x OR (name = x AND tiebreak)") - Postgres does not
        -- split this OR into indexable form even with fully literal
        -- values, so it falls back to a full scan filtered row-by-row.
        -- Splitting it into two independently-indexable branches (exact
        -- name match with the tiebreak filter, vs. strictly-past name)
        -- combined with UNION ALL lets each branch keep name as a real
        -- index condition; the outer ORDER BY/LIMIT picks whichever of
        -- the (at most 2) rows sorts first.
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING _bucket_id, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END,
                    1, v_next_seek_at, v_next_seek_version, v_next_seek_strict;
        ELSIF v_multi_row THEN
            IF v_is_asc THEN
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" < v_upper_bound
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek AND o.name COLLATE "C" < v_upper_bound
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" >= v_prefix
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek AND o.name COLLATE "C" >= v_prefix
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        ELSE
            -- Single-row mode is always noncurrent_versions='exclude'. Keep
            -- this predicate literal so generic plans use the current index.
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.name COLLATE "C" >= v_prefix
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(v_peek_name, v_prefix, delimiter_param);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Emit and skip to next folder (no heap access needed)
            name := v_common_prefix;
            id := NULL;
            updated_at := NULL;
            created_at := NULL;
            last_accessed_at := NULL;
            metadata := NULL;
            version := NULL;
            archived_at := NULL;
            is_delete_marker := NULL;
            is_versioned := NULL;
            RETURN NEXT;
            v_count := v_count + 1;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := left(v_common_prefix, -1)
                    || chr(ascii(right(v_common_prefix, 1)) + 1);
            ELSE
                v_next_seek := v_common_prefix;
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row THEN v_batch_query_strict ELSE v_batch_query END
                USING _bucket_id, v_next_seek,
                CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END, v_file_batch_size, v_next_seek_at, v_next_seek_version,
                v_next_seek_strict
            LOOP
                v_common_prefix := storage.get_common_prefix(v_current.name, v_prefix, delimiter_param);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN v_current.name
                        ELSE v_current.name || delimiter_param
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Emit file
                name := v_current.name;
                id := v_current.id;
                updated_at := v_current.updated_at;
                created_at := v_current.created_at;
                last_accessed_at := v_current.last_accessed_at;
                metadata := v_current.metadata;
                version := v_current.version;
                archived_at := v_current.archived_at;
                is_delete_marker := v_current.is_delete_marker;
                is_versioned := v_current.is_versioned;
                RETURN NEXT;
                v_count := v_count + 1;

                -- when v_multi_row, stay on this name and record its
                -- archived_at as the new tiebreak so remaining rows for the
                -- same key are picked up before moving to the next name
                IF v_multi_row THEN
                    v_next_seek := v_current.name;
                    v_next_seek_at := COALESCE(date_trunc('milliseconds', v_current.archived_at), 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                    v_next_seek_strict := false;
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor
                    -- would skip a real key like `name || '!'` (or any
                    -- character sorting below the delimiter), which sorts
                    -- between `name` and `name || delimiter`. Track the real
                    -- name and mark the next comparison strict instead.
                    v_next_seek := v_current.name;
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := v_current.name;
                END IF;

                EXIT WHEN v_count >= max_keys;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.list_objects_with_delimiter made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: protect_active_lifecycle_states(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_active_lifecycle_states() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM storage.bucket_lifecycle_states
        WHERE bucket_id = OLD.id
          AND NOT (
              continuation IS NULL
              OR (continuation @> '{"continuationVersion": 1}' AND continuation #> '{batch,inFlight}' IS NULL)
          )
    ) THEN
        RAISE EXCEPTION 'update or delete on table "buckets" violates foreign key constraint "bucket_lifecycle_states_bucket_id_fkey" on table "bucket_lifecycle_states"'
            USING ERRCODE = 'foreign_key_violation',
                  DETAIL = format('Key (id)=(%s) is still referenced from table "bucket_lifecycle_states".', OLD.id),
                  SCHEMA = 'storage',
                  TABLE = 'bucket_lifecycle_states',
                  CONSTRAINT = 'bucket_lifecycle_states_bucket_id_fkey';
    END IF;
    RETURN OLD;
END;
$$;


--
-- Name: protect_bucket_control_columns(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_bucket_control_columns() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  configuration_changed boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.lifecycle_configuration IS NOT NULL
       OR NEW.lifecycle_configuration_generation IS NOT NULL THEN
      IF NOT pg_has_role(current_user, TG_ARGV[0], 'MEMBER') THEN
        RAISE EXCEPTION 'only members of the configured storage service role may insert lifecycle policy state'
          USING ERRCODE = '42501',
                HINT = format(
                  'Insert with both lifecycle columns NULL and configure lifecycle through the Storage API afterward, or insert as a member of %I.',
                  TG_ARGV[0]
                );
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  configuration_changed =
    OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
    OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation;

  IF NOT configuration_changed THEN
    RETURN NEW;
  END IF;

  IF NEW.type IS DISTINCT FROM 'STANDARD' THEN
    RAISE EXCEPTION 'bucket versioning and lifecycle controls require a Standard bucket'
      USING ERRCODE = '0A000';
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     AND NEW.lifecycle_configuration_generation IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     OR NEW.lifecycle_configuration_generation IS NULL
     OR OLD.lifecycle_configuration IS NOT DISTINCT FROM NEW.lifecycle_configuration
     OR OLD.lifecycle_configuration_generation IS NOT DISTINCT FROM NEW.lifecycle_configuration_generation THEN
    RAISE EXCEPTION 'a changed lifecycle policy requires a new non-null generation'
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: protect_delete(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Check if storage.allow_delete_query is set to 'true'
    IF COALESCE(current_setting('storage.allow_delete_query', true), 'false') != 'true' THEN
        RAISE EXCEPTION 'Direct deletion from storage tables is not allowed. Use the Storage API instead.'
            USING HINT = 'This prevents accidental data loss from orphaned objects.',
                  ERRCODE = '42501';
    END IF;
    RETURN NULL;
END;
$$;


--
-- Name: reconcile_lifecycle_state(text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.reconcile_lifecycle_state(target_bucket_id text, policy_changed boolean) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
    bucket storage.buckets%ROWTYPE;
    active boolean;
    idle boolean;
    state_generation uuid;
BEGIN
    SELECT * INTO bucket FROM storage.buckets WHERE id = target_bucket_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT continuation IS NULL OR (
               continuation @> '{"continuationVersion": 1}'
               AND continuation #> '{batch,inFlight}' IS NULL
           ), generation
    INTO idle, state_generation
    FROM storage.bucket_lifecycle_states
    WHERE bucket_id = target_bucket_id
    FOR UPDATE;

    IF bucket.lifecycle_configuration IS NULL THEN
        DELETE FROM storage.bucket_lifecycle_states
        WHERE bucket_id = target_bucket_id
          AND idle IS TRUE;

        UPDATE storage.bucket_lifecycle_states
        SET next_run_at = clock_timestamp(), updated_at = clock_timestamp()
        WHERE bucket_id = target_bucket_id
          AND idle IS NOT TRUE;
        RETURN;
    END IF;

    active := bucket.versioning_status <> 'DISABLED'
        AND bucket.lifecycle_configuration @> '{"rules":[{"status":"Enabled"}]}'::jsonb;

    -- The state row records the generation it was reconciled with so callers need not detect
    -- policy changes. Rows without a recorded generation keep their work.
    policy_changed := policy_changed OR (
        state_generation IS NOT NULL AND state_generation <> bucket.lifecycle_configuration_generation
    );

    INSERT INTO storage.bucket_lifecycle_states AS state (bucket_id, generation, next_run_at)
    VALUES (bucket.id, bucket.lifecycle_configuration_generation, CASE WHEN active THEN clock_timestamp() END)
    ON CONFLICT (bucket_id) DO UPDATE
    SET next_run_at = CASE
            WHEN policy_changed THEN
                CASE WHEN active OR idle IS NOT TRUE THEN clock_timestamp() END
            ELSE EXCLUDED.next_run_at
        END,
        generation = EXCLUDED.generation,
        claim_id = CASE WHEN policy_changed AND idle IS TRUE
                        THEN NULL ELSE state.claim_id END,
        claim_until = CASE WHEN policy_changed AND idle IS TRUE
                           THEN NULL ELSE state.claim_until END,
        continuation = CASE WHEN policy_changed AND idle IS TRUE
                            THEN NULL ELSE state.continuation END,
        failure_count = CASE WHEN policy_changed AND idle IS TRUE
                             THEN 0 ELSE state.failure_count END,
        last_error = CASE WHEN policy_changed AND idle IS TRUE
                          THEN NULL ELSE state.last_error END,
        updated_at = clock_timestamp()
    WHERE policy_changed OR (state.next_run_at IS NULL AND EXCLUDED.next_run_at IS NOT NULL);
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;
    v_delimiter CONSTANT TEXT := '/';

    -- Configuration
    v_limit INT;
    v_prefix TEXT;
    v_prefix_lower TEXT;
    v_prefix_len INT;
    v_prefix_start INT;
    v_combined_levels INT;
    v_is_asc BOOLEAN;
    v_order_by TEXT;
    v_sort_order TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;
    v_multi_row BOOLEAN;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

    -- Seek state
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_count INT := 0;
    v_skipped INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;
    v_previous_skipped INT;
BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_limit := LEAST(coalesce(limits, 100), 1500);
    v_prefix := coalesce(prefix, '') || coalesce(search, '');
    v_prefix_lower := lower(v_prefix);
    v_prefix_len := length(coalesce(prefix, ''));
    v_prefix_start := coalesce(array_length(string_to_array(coalesce(prefix, ''), v_delimiter), 1), 1);
    v_combined_levels := coalesce(array_length(string_to_array(v_prefix, v_delimiter), 1), 1);
    v_is_asc := lower(coalesce(sortorder, 'asc')) = 'asc';
    v_file_batch_size := LEAST(GREATEST(v_limit * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Validate sort column
    CASE lower(coalesce(sortcolumn, 'name'))
        WHEN 'name' THEN v_order_by := 'name';
        WHEN 'updated_at' THEN v_order_by := 'updated_at';
        WHEN 'created_at' THEN v_order_by := 'created_at';
        WHEN 'last_accessed_at' THEN v_order_by := 'last_accessed_at';
        ELSE v_order_by := 'name';
    END CASE;

    v_sort_order := CASE WHEN v_is_asc THEN 'asc' ELSE 'desc' END;

    -- ========================================================================
    -- NON-NAME SORTING: Use path_tokens approach
    -- ========================================================================
    IF v_order_by != 'name' THEN
        RETURN QUERY EXECUTE format(
            $sql$
            WITH folders AS (
                SELECT array_to_string(path_tokens[$1:$2], '/') AS folder
                FROM storage.objects
                WHERE objects.name ILIKE $3 || '%%'
                  AND bucket_id = $4
                  AND array_length(objects.path_tokens, 1) <> $2
                  AND ($7 != 'exclude' OR objects.archived_at IS NULL)
                  AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
                  AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
                  AND ($8 != 'only' OR objects.is_delete_marker)
                GROUP BY folder
                ORDER BY folder %s
            )
            (SELECT folder AS "name",
                   NULL::uuid AS id,
                   NULL::timestamptz AS updated_at,
                   NULL::timestamptz AS created_at,
                   NULL::timestamptz AS last_accessed_at,
                   NULL::jsonb AS metadata,
                   NULL::text AS version,
                   NULL::timestamptz AS archived_at,
                   NULL::boolean AS is_delete_marker,
                   NULL::boolean AS is_versioned FROM folders)
            UNION ALL
            (SELECT array_to_string(path_tokens[$1:$2], '/') AS "name",
                   id, updated_at, created_at, last_accessed_at, metadata,
                   version, archived_at, is_delete_marker, is_versioned
             FROM storage.objects
             WHERE objects.name ILIKE $3 || '%%'
               AND bucket_id = $4
               AND array_length(objects.path_tokens, 1) = $2
               AND ($7 != 'exclude' OR objects.archived_at IS NULL)
               AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
               AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
               AND ($8 != 'only' OR objects.is_delete_marker)
             -- name, then version, as tiebreaks so two versions of the same
             -- key tying on the sort column still sort deterministically
             ORDER BY %I %s, name COLLATE "C" %s, COALESCE(version, '') %s)
            LIMIT $5 OFFSET $6
            $sql$, v_sort_order, v_order_by, v_sort_order, v_sort_order, v_sort_order
        ) USING v_prefix_start, v_combined_levels, v_prefix, bucketname, v_limit, offsets, noncurrent_versions, delete_markers;
        RETURN;
    END IF;

    -- ========================================================================
    -- NAME SORTING: Hybrid skip-scan with batch optimization
    -- ========================================================================

    -- Calculate upper bound for prefix filtering
    IF v_prefix_lower = '' THEN
        v_upper_bound := NULL;
    ELSIF right(v_prefix_lower, 1) = v_delimiter THEN
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(v_delimiter) + 1);
    ELSE
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(right(v_prefix_lower, 1)) + 1);
    END IF;

    -- Build a resume-safe batch query. The exact-name branch returns remaining
    -- versions after the current (archived_at, version) boundary; the strict
    -- name branch returns subsequent keys. UNION ALL keeps both predicates
    -- independently indexable.
    IF v_is_asc THEN
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2 AND lower(o.name) COLLATE "C" < $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    ELSE
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2 AND lower(o.name) COLLATE "C" >= $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    END IF;

    -- Keep the delete-marker predicate literal so the cached generic
    -- plan can use idx_objects_delete_markers during the main-loop peek.
    IF delete_markers = 'only' THEN
        IF v_multi_row THEN
            v_delete_marker_peek_query :=
                'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        ELSIF v_is_asc THEN
            -- Two separate literal query strings, not one gated by a bound
            -- boolean: folding "$n AND op1 OR NOT $n AND op2" into a single
            -- query defeats the generic plan's ability to push either
            -- comparison into the index. Branching in PL/pgSQL control flow
            -- instead keeps each query's index condition intact.
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" >= $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
            -- Strict variant: used once the single-row ASC batch advance
            -- (below) has left v_next_seek pointing at the last row already
            -- emitted, so a plain >= would re-match it forever.
            v_delete_marker_peek_query_strict :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" > $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
        ELSE
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" < $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" >= $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1';
        END IF;
    END IF;

    -- Initialize seek position
    IF v_is_asc THEN
        v_next_seek := v_prefix_lower;
    ELSE
        -- DESC performs one specialized initial seek so partial current-version
        -- and delete-marker indexes remain available.
        EXECUTE format(
            'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1',
            CASE WHEN v_upper_bound IS NOT NULL
                THEN ' AND lower(o.name) COLLATE "C" >= $2 AND lower(o.name) COLLATE "C" < $3'
                ELSE ''
            END,
            v_version_filter
        )
        INTO v_peek_name
        USING bucketname, v_prefix_lower, v_upper_bound;

        IF v_peek_name IS NOT NULL THEN
            v_next_seek := lower(v_peek_name) || v_delimiter;
        ELSE
            RETURN;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch and
    -- the delete-marker-only path
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= v_limit;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;
        v_previous_skipped := v_skipped;

        -- STEP 1: PEEK
        v_peek_name := NULL;
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END,
                    1, v_next_seek_at, v_next_seek_version;
        ELSIF v_multi_row AND v_next_seek_at IS NOT NULL THEN
            SELECT o.name INTO v_peek_name
            FROM storage.objects o
            WHERE o.bucket_id = bucketname
              AND lower(o.name) COLLATE "C" = v_next_seek
              AND (COALESCE(o.archived_at, 'infinity'::timestamptz) < v_next_seek_at
                   OR (COALESCE(o.archived_at, 'infinity'::timestamptz) = v_next_seek_at
                       AND COALESCE(o.version, '') > v_next_seek_version))
              AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
              AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
              AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
              AND (delete_markers != 'only' OR o.is_delete_marker)
            ORDER BY COALESCE(o.archived_at, 'infinity'::timestamptz) DESC,
                     COALESCE(o.version, '') ASC
            LIMIT 1;

            -- The current key is exhausted. Clear its version boundary and
            -- make the following ASC name peek strict. Appending '/' is not a
            -- valid lexical successor because keys ending in characters such
            -- as '!' sort between the exhausted name and name || '/'.
            IF v_peek_name IS NULL THEN
                IF v_is_asc THEN
                    v_next_seek_strict := true;
                END IF;
                v_next_seek_at := NULL;
                v_next_seek_version := '';
            END IF;
        END IF;

        -- Single-row mode is always noncurrent_versions='exclude'. Keep the
        -- current-row predicate literal so generic plans use the current index.
        IF delete_markers != 'only' AND v_peek_name IS NULL AND NOT v_multi_row THEN
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL AND v_is_asc THEN
            IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_next_seek_strict THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL THEN
            IF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- If the peek landed on a different key than we were tracking, any
        -- version boundary belongs to the OLD key and must not leak into the
        -- new one - e.g. the deleteMarkers='only' peek doesn't know or care
        -- whether it's continuing the same key or jumping to a new one, so
        -- it never clears these itself.
        IF lower(v_peek_name) IS DISTINCT FROM v_next_seek THEN
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        END IF;

        -- The peek is authoritative for the next key to process. This is
        -- especially important after exhausting a multi-version key: the
        -- version boundary has been cleared, so executing the batch against
        -- a stale v_next_seek would replay every version of that old key.
        v_next_seek := lower(v_peek_name);
        v_next_seek_strict := false;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(lower(v_peek_name), v_prefix_lower, v_delimiter);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Handle offset, emit if needed, skip to next folder
            IF v_skipped < offsets THEN
                v_skipped := v_skipped + 1;
            ELSE
                name := substring(rtrim(storage.get_common_prefix(v_peek_name, v_prefix, v_delimiter), v_delimiter) from v_prefix_len + 1);
                id := NULL;
                updated_at := NULL;
                created_at := NULL;
                last_accessed_at := NULL;
                metadata := NULL;
                version := NULL;
                archived_at := NULL;
                is_delete_marker := NULL;
                is_versioned := NULL;
                RETURN NEXT;
                v_count := v_count + 1;
            END IF;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := lower(left(v_common_prefix, -1)) || chr(ascii(v_delimiter) + 1);
            ELSE
                v_next_seek := lower(v_common_prefix);
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix_lower is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE v_batch_query
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END, v_file_batch_size,
                    v_next_seek_at, v_next_seek_version
            LOOP
                v_common_prefix := storage.get_common_prefix(lower(v_current.name), v_prefix_lower, v_delimiter);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too - it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN lower(v_current.name)
                        ELSE lower(v_current.name) || v_delimiter
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Handle offset skipping
                IF v_skipped < offsets THEN
                    v_skipped := v_skipped + 1;
                ELSE
                    -- Emit file
                    name := substring(v_current.name from v_prefix_len + 1);
                    id := v_current.id;
                    updated_at := v_current.updated_at;
                    created_at := v_current.created_at;
                    last_accessed_at := v_current.last_accessed_at;
                    metadata := v_current.metadata;
                    version := v_current.version;
                    archived_at := v_current.archived_at;
                    is_delete_marker := v_current.is_delete_marker;
                    is_versioned := v_current.is_versioned;
                    RETURN NEXT;
                    v_count := v_count + 1;
                END IF;

                -- Multi-row mode must remain on this key until all of its
                -- versions have crossed the internal batch boundary.
                IF v_multi_row THEN
                    v_next_seek := lower(v_current.name);
                    v_next_seek_at := COALESCE(v_current.archived_at, 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor would
                    -- skip a real key like `name || '!'` (or any character
                    -- sorting below the delimiter), which sorts between `name`
                    -- and `name || delimiter`. Track the real name and mark the
                    -- next comparison strict instead - same fix as the
                    -- exhausted-key case above.
                    v_next_seek := lower(v_current.name);
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := lower(v_current.name);
                END IF;

                EXIT WHEN v_count >= v_limit;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_skipped = v_previous_skipped
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.search made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: search_by_timestamp(text, text, integer, integer, text, text, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_by_timestamp(p_prefix text, p_bucket_id text, p_limit integer, p_level integer, p_start_after text, p_sort_order text, p_sort_column text, p_sort_column_after text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, p_start_after_version text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_cursor_op text;
    v_query text;
    v_prefix text;
    v_prefix_pattern text;
    v_sort_order text;
    v_sort_column text;
    v_version_tiebreak text;
BEGIN
    v_prefix := coalesce(p_prefix, '');
    -- Keep the raw prefix for common-prefix calculations and escape only LIKE metacharacters.
    v_prefix_pattern := replace(v_prefix, chr(92), chr(92) || chr(92));
    v_prefix_pattern := replace(v_prefix_pattern, '%', chr(92) || '%');
    v_prefix_pattern := replace(v_prefix_pattern, '_', chr(92) || '_');

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    -- $9 is only populated in multi-row mode; it's always '' otherwise, so
    -- only use each row's real version as a tiebreak in multi-row mode.
    v_version_tiebreak := CASE WHEN noncurrent_versions IN ('only', 'include') THEN 'COALESCE(version, '''')' ELSE '''''' END;

    -- Defense-in-depth: this function is independently reachable and must
    -- not trust p_sort_order/p_sort_column to already be validated by a
    -- caller. Normalize to the same strict allow-list storage.search_v2
    -- uses before interpolating anything into dynamic SQL below.
    v_sort_order := lower(coalesce(p_sort_order, 'asc'));
    IF v_sort_order NOT IN ('asc', 'desc') THEN
        v_sort_order := 'asc';
    END IF;

    v_sort_column := lower(coalesce(p_sort_column, 'updated_at'));
    IF v_sort_column NOT IN ('updated_at', 'created_at') THEN
        v_sort_column := 'updated_at';
    END IF;

    IF v_sort_order = 'asc' THEN
        v_cursor_op := '>';
    ELSE
        v_cursor_op := '<';
    END IF;

    v_query := format($sql$
        WITH raw_objects AS (
            SELECT
                o.name AS obj_name,
                o.id AS obj_id,
                o.updated_at AS obj_updated_at,
                o.created_at AS obj_created_at,
                o.last_accessed_at AS obj_last_accessed_at,
                o.metadata AS obj_metadata,
                o.version AS obj_version,
                o.archived_at AS obj_archived_at,
                o.is_delete_marker AS obj_is_delete_marker,
                o.is_versioned AS obj_is_versioned,
                storage.get_common_prefix(o.name, $1, '/') AS common_prefix
            FROM storage.objects o
            WHERE o.bucket_id = $2
              AND o.name COLLATE "C" LIKE $10 || '%%'
              AND ($7 != 'exclude' OR o.archived_at IS NULL)
              AND ($7 != 'only' OR o.archived_at IS NOT NULL)
              AND ($8 != 'exclude' OR NOT o.is_delete_marker)
              AND ($8 != 'only' OR o.is_delete_marker)
        ),
        -- Aggregate common prefixes (folders)
        -- Both created_at and updated_at use MIN(obj_created_at) to match the old prefixes table behavior
        aggregated_prefixes AS (
            SELECT
                common_prefix AS name,
                NULL::uuid AS id,
                MIN(obj_created_at) AS updated_at,
                MIN(obj_created_at) AS created_at,
                NULL::timestamptz AS last_accessed_at,
                NULL::jsonb AS metadata,
                NULL::text AS version,
                NULL::timestamptz AS archived_at,
                NULL::boolean AS is_delete_marker,
                NULL::boolean AS is_versioned,
                TRUE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NOT NULL
            GROUP BY common_prefix
        ),
        leaf_objects AS (
            SELECT
                obj_name AS name,
                obj_id AS id,
                obj_updated_at AS updated_at,
                obj_created_at AS created_at,
                obj_last_accessed_at AS last_accessed_at,
                obj_metadata AS metadata,
                obj_version AS version,
                obj_archived_at AS archived_at,
                obj_is_delete_marker AS is_delete_marker,
                obj_is_versioned AS is_versioned,
                FALSE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NULL
        ),
        combined AS (
            SELECT * FROM aggregated_prefixes
            UNION ALL
            SELECT * FROM leaf_objects
        ),
        filtered AS (
            SELECT *
            FROM combined
            WHERE (
                $5 = ''
                OR ROW(
                    COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz),
                    name COLLATE "C",
                    %s
                ) %s ROW(
                    -- truncated the same way as the stored value above
                    date_trunc('milliseconds', COALESCE(NULLIF($6, '')::timestamptz, 'epoch'::timestamptz)),
                    $5,
                    $9
                )
            )
        )
        SELECT
            split_part(name, '/', $3) AS key,
            name,
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata,
            version,
            archived_at,
            is_delete_marker,
            is_versioned
        FROM filtered
        ORDER BY
            COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz) %s,
            name COLLATE "C" %s,
            COALESCE(version, '') %s
        LIMIT $4
    $sql$,
        v_sort_column,
        v_version_tiebreak,
        v_cursor_op,
        v_sort_column,
        v_sort_order,
        v_sort_order,
        v_sort_order
    );

    -- version is the third tiebreak component for two versions of the same
    -- key tying on both timestamp and name (see filtered CTE / ORDER BY above)
    RETURN QUERY EXECUTE v_query
    USING v_prefix, p_bucket_id, p_level, p_limit, p_start_after, p_sort_column_after, noncurrent_versions, delete_markers, coalesce(p_start_after_version, ''), v_prefix_pattern;
END;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text, text, text, text, text, text, timestamp with time zone, text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, sort_column text DEFAULT 'name'::text, sort_column_after text DEFAULT ''::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, start_after_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, start_after_version text DEFAULT ''::text, start_after_is_continuation boolean DEFAULT false) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_sort_col text;
    v_sort_ord text;
    v_limit int;
BEGIN
    -- Cap limit to maximum of 1500 records
    v_limit := LEAST(coalesce(limits, 100), 1500);

    -- Validate and normalize sort_order
    v_sort_ord := lower(coalesce(sort_order, 'asc'));
    IF v_sort_ord NOT IN ('asc', 'desc') THEN
        v_sort_ord := 'asc';
    END IF;

    -- Validate and normalize sort_column
    v_sort_col := lower(coalesce(sort_column, 'name'));
    IF v_sort_col NOT IN ('name', 'updated_at', 'created_at') THEN
        v_sort_col := 'name';
    END IF;

    -- Route to appropriate implementation
    IF v_sort_col = 'name' THEN
        -- Use list_objects_with_delimiter for name sorting (most efficient: O(k * log n))
        RETURN QUERY
        SELECT
            split_part(l.name, '/', levels) AS key,
            l.name AS name,
            l.id,
            l.updated_at,
            l.created_at,
            l.last_accessed_at,
            l.metadata,
            l.version,
            l.archived_at,
            l.is_delete_marker,
            l.is_versioned
        FROM storage.list_objects_with_delimiter(
            bucket_name,
            coalesce(prefix, ''),
            '/',
            v_limit,
            CASE WHEN start_after_is_continuation THEN '' ELSE start_after END,
            CASE WHEN start_after_is_continuation THEN start_after ELSE '' END,
            v_sort_ord,
            noncurrent_versions,
            delete_markers,
            start_after_archived_at,
            start_after_version
        ) l;
    ELSE
        -- Use aggregation approach for timestamp sorting
        -- Not efficient for large datasets but supports correct pagination
        RETURN QUERY SELECT * FROM storage.search_by_timestamp(
            prefix, bucket_name, v_limit, levels, start_after,
            v_sort_ord, v_sort_col, sort_column_after,
            noncurrent_versions, delete_markers, start_after_version
        );
    END IF;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


--
-- Name: wake_lifecycle_state(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.wake_lifecycle_state() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.lifecycle_configuration IS NULL THEN
        RETURN NEW;
    END IF;

    PERFORM storage.reconcile_lifecycle_state(NEW.id, false);
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: custom_oauth_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.custom_oauth_providers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_type text NOT NULL,
    identifier text NOT NULL,
    name text NOT NULL,
    client_id text NOT NULL,
    client_secret text NOT NULL,
    acceptable_client_ids text[] DEFAULT '{}'::text[] NOT NULL,
    scopes text[] DEFAULT '{}'::text[] NOT NULL,
    pkce_enabled boolean DEFAULT true NOT NULL,
    attribute_mapping jsonb DEFAULT '{}'::jsonb NOT NULL,
    authorization_params jsonb DEFAULT '{}'::jsonb NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    email_optional boolean DEFAULT false NOT NULL,
    issuer text,
    discovery_url text,
    skip_nonce_check boolean DEFAULT false NOT NULL,
    cached_discovery jsonb,
    discovery_cached_at timestamp with time zone,
    authorization_url text,
    token_url text,
    userinfo_url text,
    jwks_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    custom_claims_allowlist text[] DEFAULT '{}'::text[] NOT NULL,
    client_auth_method text DEFAULT 'client_secret'::text NOT NULL,
    client_assertion_audience text,
    CONSTRAINT custom_oauth_providers_authorization_url_https CHECK (((authorization_url IS NULL) OR (authorization_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_authorization_url_length CHECK (((authorization_url IS NULL) OR (char_length(authorization_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_client_id_length CHECK (((char_length(client_id) >= 1) AND (char_length(client_id) <= 512))),
    CONSTRAINT custom_oauth_providers_discovery_url_length CHECK (((discovery_url IS NULL) OR (char_length(discovery_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_identifier_format CHECK ((identifier ~ '^[a-z0-9][a-z0-9:-]{0,48}[a-z0-9]$'::text)),
    CONSTRAINT custom_oauth_providers_issuer_length CHECK (((issuer IS NULL) OR ((char_length(issuer) >= 1) AND (char_length(issuer) <= 2048)))),
    CONSTRAINT custom_oauth_providers_jwks_uri_https CHECK (((jwks_uri IS NULL) OR (jwks_uri ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_jwks_uri_length CHECK (((jwks_uri IS NULL) OR (char_length(jwks_uri) <= 2048))),
    CONSTRAINT custom_oauth_providers_name_length CHECK (((char_length(name) >= 1) AND (char_length(name) <= 100))),
    CONSTRAINT custom_oauth_providers_oauth2_requires_endpoints CHECK (((provider_type <> 'oauth2'::text) OR ((authorization_url IS NOT NULL) AND (token_url IS NOT NULL) AND (userinfo_url IS NOT NULL)))),
    CONSTRAINT custom_oauth_providers_oidc_discovery_url_https CHECK (((provider_type <> 'oidc'::text) OR (discovery_url IS NULL) OR (discovery_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_issuer_https CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NULL) OR (issuer ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_requires_issuer CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NOT NULL))),
    CONSTRAINT custom_oauth_providers_provider_type_check CHECK ((provider_type = ANY (ARRAY['oauth2'::text, 'oidc'::text]))),
    CONSTRAINT custom_oauth_providers_token_url_https CHECK (((token_url IS NULL) OR (token_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_token_url_length CHECK (((token_url IS NULL) OR (char_length(token_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_userinfo_url_https CHECK (((userinfo_url IS NULL) OR (userinfo_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_userinfo_url_length CHECK (((userinfo_url IS NULL) OR (char_length(userinfo_url) <= 2048)))
);


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text,
    code_challenge_method auth.code_challenge_method,
    code_challenge text,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone,
    invite_token text,
    referrer text,
    oauth_client_state_id uuid,
    linking_target_id uuid,
    email_optional boolean DEFAULT false NOT NULL
);


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid,
    last_webauthn_challenge_data jsonb
);


--
-- Name: mfa_recovery_code_sets; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_code_sets (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    mfa_factor_id uuid NOT NULL,
    failed_verification_count integer DEFAULT 0 NOT NULL,
    verification_locked_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT mfa_recovery_code_sets_failed_verification_count_check CHECK ((failed_verification_count >= 0))
);


--
-- Name: mfa_recovery_codes; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_codes (
    id uuid NOT NULL,
    mfa_recovery_code_set_id uuid NOT NULL,
    code_hash text NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: oauth_authorizations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_authorizations (
    id uuid NOT NULL,
    authorization_id text NOT NULL,
    client_id uuid NOT NULL,
    user_id uuid,
    redirect_uri text NOT NULL,
    scope text NOT NULL,
    state text,
    resource text,
    code_challenge text,
    code_challenge_method auth.code_challenge_method,
    response_type auth.oauth_response_type DEFAULT 'code'::auth.oauth_response_type NOT NULL,
    status auth.oauth_authorization_status DEFAULT 'pending'::auth.oauth_authorization_status NOT NULL,
    authorization_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:03:00'::interval) NOT NULL,
    approved_at timestamp with time zone,
    nonce text,
    CONSTRAINT oauth_authorizations_authorization_code_length CHECK ((char_length(authorization_code) <= 255)),
    CONSTRAINT oauth_authorizations_code_challenge_length CHECK ((char_length(code_challenge) <= 128)),
    CONSTRAINT oauth_authorizations_expires_at_future CHECK ((expires_at > created_at)),
    CONSTRAINT oauth_authorizations_nonce_length CHECK ((char_length(nonce) <= 255)),
    CONSTRAINT oauth_authorizations_redirect_uri_length CHECK ((char_length(redirect_uri) <= 2048)),
    CONSTRAINT oauth_authorizations_resource_length CHECK ((char_length(resource) <= 2048)),
    CONSTRAINT oauth_authorizations_scope_length CHECK ((char_length(scope) <= 4096)),
    CONSTRAINT oauth_authorizations_state_length CHECK ((char_length(state) <= 4096))
);


--
-- Name: oauth_client_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_client_states (
    id uuid NOT NULL,
    provider_type text NOT NULL,
    code_verifier text,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: oauth_clients; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_clients (
    id uuid NOT NULL,
    client_secret_hash text,
    registration_type auth.oauth_registration_type NOT NULL,
    redirect_uris text NOT NULL,
    grant_types text NOT NULL,
    client_name text,
    client_uri text,
    logo_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    client_type auth.oauth_client_type DEFAULT 'confidential'::auth.oauth_client_type NOT NULL,
    token_endpoint_auth_method text NOT NULL,
    CONSTRAINT oauth_clients_client_name_length CHECK ((char_length(client_name) <= 1024)),
    CONSTRAINT oauth_clients_client_uri_length CHECK ((char_length(client_uri) <= 2048)),
    CONSTRAINT oauth_clients_logo_uri_length CHECK ((char_length(logo_uri) <= 2048)),
    CONSTRAINT oauth_clients_token_endpoint_auth_method_check CHECK ((token_endpoint_auth_method = ANY (ARRAY['client_secret_basic'::text, 'client_secret_post'::text, 'none'::text])))
);


--
-- Name: oauth_consents; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_id uuid NOT NULL,
    scopes text NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    CONSTRAINT oauth_consents_revoked_after_granted CHECK (((revoked_at IS NULL) OR (revoked_at >= granted_at))),
    CONSTRAINT oauth_consents_scopes_length CHECK ((char_length(scopes) <= 2048)),
    CONSTRAINT oauth_consents_scopes_not_empty CHECK ((char_length(TRIM(BOTH FROM scopes)) > 0))
);


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    link_token_hash text,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    dedicated_scope boolean,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: scim_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_tokens (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    token_hash text NOT NULL,
    prefix text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    revoked_at timestamp with time zone,
    last_used_at timestamp with time zone,
    CONSTRAINT scim_tokens_expires_at_future CHECK (((expires_at IS NULL) OR (expires_at > created_at))),
    CONSTRAINT scim_tokens_revoked_after_created CHECK (((revoked_at IS NULL) OR (revoked_at >= created_at))),
    CONSTRAINT scim_tokens_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: scim_users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_users (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    user_id uuid,
    resource jsonb NOT NULL,
    user_name text GENERATED ALWAYS AS (lower((resource ->> 'userName'::text))) STORED NOT NULL,
    external_id text GENERATED ALWAYS AS ((resource ->> 'externalId'::text)) STORED,
    active boolean GENERATED ALWAYS AS (COALESCE(((resource ->> 'active'::text))::boolean, true)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text,
    oauth_client_id uuid,
    refresh_token_hmac_key text,
    refresh_token_counter bigint,
    scopes text,
    CONSTRAINT sessions_scopes_length CHECK ((char_length(scopes) <= 4096))
);


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    disabled boolean,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: webauthn_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_challenges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    challenge_type text NOT NULL,
    session_data jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    CONSTRAINT webauthn_challenges_challenge_type_check CHECK ((challenge_type = ANY (ARRAY['signup'::text, 'registration'::text, 'authentication'::text])))
);


--
-- Name: webauthn_credentials; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_credentials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    credential_id bytea NOT NULL,
    public_key bytea NOT NULL,
    attestation_type text DEFAULT ''::text NOT NULL,
    aaguid uuid,
    sign_count bigint DEFAULT 0 NOT NULL,
    transports jsonb DEFAULT '[]'::jsonb NOT NULL,
    backup_eligible boolean DEFAULT false NOT NULL,
    backed_up boolean DEFAULT false NOT NULL,
    friendly_name text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    last_used_at timestamp with time zone
);


--
-- Name: Activity; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Activity" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text,
    "cropId" text,
    title text NOT NULL,
    "activityType" text NOT NULL,
    date timestamp(3) without time zone NOT NULL,
    status text DEFAULT 'PENDING'::text NOT NULL,
    cost double precision DEFAULT 0 NOT NULL,
    "machineryUsed" text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "materialCost" double precision DEFAULT 0,
    "stageNumber" integer,
    "wagePerDay" double precision DEFAULT 0,
    "workDays" double precision DEFAULT 0,
    "workerCount" integer DEFAULT 0
);


--
-- Name: Crop; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Crop" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text NOT NULL,
    "fieldSectionId" text,
    name text NOT NULL,
    variety text,
    season text NOT NULL,
    area double precision NOT NULL,
    "sowingDate" timestamp(3) without time zone NOT NULL,
    "expectedHarvestDate" timestamp(3) without time zone,
    "actualHarvestDate" timestamp(3) without time zone,
    status text DEFAULT 'GROWING'::text NOT NULL,
    "targetYield" double precision,
    "actualYield" double precision,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "actualFirstHarvest" timestamp(3) without time zone,
    "currentStageName" text DEFAULT 'Field Preparation'::text NOT NULL,
    "currentStageNumber" integer DEFAULT 1 NOT NULL,
    "estDaysToHarvest" integer DEFAULT 35,
    "expectedFirstHarvest" timestamp(3) without time zone,
    "ratePerKg" double precision DEFAULT 0 NOT NULL,
    "totalProductionKg" double precision DEFAULT 0 NOT NULL,
    "hamaliPackSize" double precision,
    "hamaliPackUnit" text,
    "hamaliRatePerPack" double precision
);


--
-- Name: CropFertilizerMix; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CropFertilizerMix" (
    id text NOT NULL,
    "cropId" text NOT NULL,
    name text NOT NULL,
    items text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: CropSale; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CropSale" (
    id text NOT NULL,
    "cropId" text,
    "buyerName" text NOT NULL,
    "buyerPhone" text,
    "mandiName" text,
    "saleDate" timestamp(3) without time zone NOT NULL,
    quantity double precision NOT NULL,
    "pricePerUnit" double precision NOT NULL,
    "totalAmount" double precision NOT NULL,
    deductions double precision DEFAULT 0 NOT NULL,
    "netAmount" double precision NOT NULL,
    "amountReceived" double precision DEFAULT 0 NOT NULL,
    "paymentStatus" text DEFAULT 'PAID'::text NOT NULL,
    "paymentMode" text DEFAULT 'BANK_TRANSFER'::text NOT NULL,
    "invoiceNumber" text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    commission double precision DEFAULT 0,
    "hamaliCost" double precision DEFAULT 0,
    "transportCost" double precision DEFAULT 0,
    unit text DEFAULT 'Kg'::text NOT NULL
);


--
-- Name: CropStage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."CropStage" (
    id text NOT NULL,
    "cropId" text NOT NULL,
    "stageNumber" integer NOT NULL,
    "stageKey" text NOT NULL,
    "stageName" text NOT NULL,
    "hindiName" text,
    status text DEFAULT 'PENDING'::text NOT NULL,
    "estDaysOffset" integer DEFAULT 0 NOT NULL,
    "expectedDate" timestamp(3) without time zone,
    "actualDate" timestamp(3) without time zone,
    "completedDate" timestamp(3) without time zone,
    "workerCount" integer DEFAULT 0,
    "workDays" double precision DEFAULT 0,
    "wagePerDay" double precision DEFAULT 0,
    "labourCost" double precision DEFAULT 0 NOT NULL,
    "materialItems" text,
    "materialCost" double precision DEFAULT 0 NOT NULL,
    "totalCost" double precision DEFAULT 0 NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: Expense; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Expense" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text,
    "cropId" text,
    category text NOT NULL,
    title text NOT NULL,
    amount double precision NOT NULL,
    date timestamp(3) without time zone NOT NULL,
    "paymentStatus" text DEFAULT 'PAID'::text NOT NULL,
    "paymentMode" text DEFAULT 'CASH'::text NOT NULL,
    "receiptNumber" text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "stageNumber" integer
);


--
-- Name: Farm; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Farm" (
    id text NOT NULL,
    name text NOT NULL,
    location text NOT NULL,
    "totalArea" double precision NOT NULL,
    "ownershipType" text DEFAULT 'OWNED'::text NOT NULL,
    "leaseCostPerYear" double precision DEFAULT 0,
    description text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: FarmReminder; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."FarmReminder" (
    id text NOT NULL,
    "farmId" text,
    "cropId" text,
    "stageNumber" integer,
    title text NOT NULL,
    category text NOT NULL,
    "dueDate" timestamp(3) without time zone NOT NULL,
    "isResolved" boolean DEFAULT false NOT NULL,
    priority text DEFAULT 'MEDIUM'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: FertilizerApplication; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."FertilizerApplication" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "cropId" text NOT NULL,
    "fieldId" text,
    "inventoryItemId" text NOT NULL,
    "applicationDate" timestamp(3) without time zone NOT NULL,
    quantity double precision NOT NULL,
    unit text NOT NULL,
    "unitPrice" double precision NOT NULL,
    "totalCost" double precision NOT NULL,
    method text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: FertilizerPurchase; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."FertilizerPurchase" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "inventoryItemId" text NOT NULL,
    "purchaseDate" timestamp(3) without time zone NOT NULL,
    quantity double precision NOT NULL,
    unit text NOT NULL,
    "ratePerUnit" double precision NOT NULL,
    "totalCost" double precision NOT NULL,
    supplier text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Field; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Field" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    name text NOT NULL,
    area double precision NOT NULL,
    location text,
    "soilType" text NOT NULL,
    "irrigationSource" text NOT NULL,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: FieldSection; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."FieldSection" (
    id text NOT NULL,
    "fieldId" text NOT NULL,
    name text NOT NULL,
    area double precision NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


--
-- Name: HarvestLog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."HarvestLog" (
    id text NOT NULL,
    "cropId" text NOT NULL,
    "fieldId" text NOT NULL,
    "harvestDate" timestamp(3) without time zone NOT NULL,
    quantity double precision NOT NULL,
    unit text DEFAULT 'Kg'::text NOT NULL,
    "storageLocation" text,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "cratesCount" integer DEFAULT 0,
    grade text DEFAULT 'Grade A'::text,
    "labourCount" integer DEFAULT 0
);


--
-- Name: InventoryItem; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."InventoryItem" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    name text NOT NULL,
    category text NOT NULL,
    quantity double precision NOT NULL,
    unit text NOT NULL,
    "minStockAlert" double precision DEFAULT 5 NOT NULL,
    "unitPrice" double precision DEFAULT 0 NOT NULL,
    notes text,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: IrrigationLog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."IrrigationLog" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text NOT NULL,
    date timestamp(3) without time zone NOT NULL,
    source text NOT NULL,
    "durationHours" double precision NOT NULL,
    "electricityUnits" double precision DEFAULT 0,
    "fuelLitres" double precision DEFAULT 0,
    cost double precision DEFAULT 0 NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: LabourLog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."LabourLog" (
    id text NOT NULL,
    "labourerId" text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text,
    "cropId" text,
    "activityId" text,
    date timestamp(3) without time zone NOT NULL,
    "hoursWorked" double precision DEFAULT 8 NOT NULL,
    "dailyWage" double precision NOT NULL,
    "totalEarned" double precision NOT NULL,
    "amountPaid" double precision DEFAULT 0 NOT NULL,
    "paymentStatus" text DEFAULT 'PENDING'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "attendanceStatus" text DEFAULT 'PRESENT'::text NOT NULL
);


--
-- Name: LabourPayment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."LabourPayment" (
    id text NOT NULL,
    "labourerId" text NOT NULL,
    date timestamp(3) without time zone NOT NULL,
    amount double precision NOT NULL,
    "paymentMode" text DEFAULT 'CASH'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: Labourer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Labourer" (
    id text NOT NULL,
    name text NOT NULL,
    phone text,
    "workerType" text DEFAULT 'DAILY_WAGE'::text NOT NULL,
    "dailyWage" double precision DEFAULT 400 NOT NULL,
    "emergencyContact" text,
    status text DEFAULT 'ACTIVE'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "monthlySalary" double precision DEFAULT 0
);


--
-- Name: Machinery; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Machinery" (
    id text NOT NULL,
    "farmId" text NOT NULL,
    name text NOT NULL,
    model text,
    ownership text DEFAULT 'OWNED'::text NOT NULL,
    "fuelType" text DEFAULT 'DIESEL'::text NOT NULL,
    "hourlyRentalRate" double precision DEFAULT 0,
    status text DEFAULT 'AVAILABLE'::text NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: MachineryLog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."MachineryLog" (
    id text NOT NULL,
    "machineryId" text NOT NULL,
    "farmId" text NOT NULL,
    "fieldId" text,
    date timestamp(3) without time zone NOT NULL,
    "hoursUsed" double precision NOT NULL,
    "fuelLitres" double precision DEFAULT 0 NOT NULL,
    "fuelCost" double precision DEFAULT 0 NOT NULL,
    "maintenanceCost" double precision DEFAULT 0 NOT NULL,
    "rentalCost" double precision DEFAULT 0 NOT NULL,
    notes text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ProductionBatch; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProductionBatch" (
    id text NOT NULL,
    "cropId" text NOT NULL,
    "entryDate" timestamp(3) without time zone NOT NULL,
    "transportCost" double precision DEFAULT 0 NOT NULL,
    "hamaliCost" double precision DEFAULT 0 NOT NULL,
    "commissionCost" double precision DEFAULT 0 NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ProductionEntry; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."ProductionEntry" (
    id text NOT NULL,
    "cropId" text NOT NULL,
    "entryDate" timestamp(3) without time zone NOT NULL,
    "productionKg" double precision NOT NULL,
    "ratePerKg" double precision NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "commissionCost" double precision DEFAULT 0 NOT NULL,
    "hamaliCost" double precision DEFAULT 0 NOT NULL,
    "transportCost" double precision DEFAULT 0 NOT NULL,
    "batchId" text
);


--
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    inserted_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    binary_payload bytea,
    skip_broadcast boolean DEFAULT false NOT NULL,
    expires_at timestamp without time zone
)
PARTITION BY RANGE (inserted_at);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone DEFAULT now()
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    action_filter text DEFAULT '*'::text,
    selected_columns text[],
    CONSTRAINT subscription_action_filter_check CHECK ((action_filter = ANY (ARRAY['*'::text, 'INSERT'::text, 'UPDATE'::text, 'DELETE'::text])))
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bucket_lifecycle_states; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.bucket_lifecycle_states (
    bucket_id text NOT NULL,
    generation uuid,
    next_run_at timestamp with time zone,
    claim_id uuid,
    claim_until timestamp with time zone,
    continuation jsonb,
    last_started_at timestamp with time zone,
    last_completed_at timestamp with time zone,
    last_success_at timestamp with time zone,
    last_result jsonb,
    failure_count integer DEFAULT 0 NOT NULL,
    last_error jsonb,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bucket_lifecycle_continuation_object_check CHECK (((continuation IS NULL) OR (jsonb_typeof(continuation) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_failure_count_check CHECK ((failure_count >= 0)),
    CONSTRAINT bucket_lifecycle_last_result_object_check CHECK (((last_result IS NULL) OR (jsonb_typeof(last_result) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_recovery_due_check CHECK (((next_run_at IS NOT NULL) OR (NOT jsonb_path_exists(COALESCE(continuation, '{}'::jsonb), '$."batch"."inFlight"'::jsonpath))))
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text,
    type storage.buckettype DEFAULT 'STANDARD'::storage.buckettype NOT NULL,
    versioning_status text DEFAULT 'DISABLED'::text NOT NULL,
    lifecycle_configuration jsonb,
    lifecycle_configuration_generation uuid,
    CONSTRAINT buckets_lifecycle_configuration_pair_check CHECK (((lifecycle_configuration IS NULL) = (lifecycle_configuration_generation IS NULL))),
    CONSTRAINT buckets_lifecycle_configuration_shape_check CHECK (((lifecycle_configuration IS NULL) OR ((jsonb_typeof(lifecycle_configuration) = 'object'::text) AND (lifecycle_configuration ? 'rules'::text) AND
CASE
    WHEN (jsonb_typeof((lifecycle_configuration -> 'rules'::text)) = 'array'::text) THEN ((jsonb_array_length((lifecycle_configuration -> 'rules'::text)) >= 1) AND (jsonb_array_length((lifecycle_configuration -> 'rules'::text)) <= 1000))
    ELSE false
END))),
    CONSTRAINT buckets_lifecycle_configuration_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR ((lifecycle_configuration IS NULL) AND (lifecycle_configuration_generation IS NULL)))),
    CONSTRAINT buckets_versioning_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR (versioning_status = 'DISABLED'::text))),
    CONSTRAINT buckets_versioning_status_check CHECK ((versioning_status = ANY (ARRAY['DISABLED'::text, 'ENABLED'::text, 'SUSPENDED'::text])))
);


--
-- Name: buckets_analytics; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_analytics (
    name text NOT NULL,
    type storage.buckettype DEFAULT 'ANALYTICS'::storage.buckettype NOT NULL,
    format text DEFAULT 'ICEBERG'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: buckets_vectors; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_vectors (
    id text NOT NULL,
    type storage.buckettype DEFAULT 'VECTOR'::storage.buckettype NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: lifecycle_abandoned_artifacts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.lifecycle_abandoned_artifacts (
    bucket_id text NOT NULL,
    key text NOT NULL,
    name text NOT NULL,
    version text,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    archived_at timestamp with time zone,
    is_delete_marker boolean DEFAULT false NOT NULL,
    is_versioned boolean DEFAULT false NOT NULL
);


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb,
    metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: vector_indexes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.vector_indexes (
    id text DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    bucket_id text NOT NULL,
    data_type text NOT NULL,
    dimension integer NOT NULL,
    distance_metric text NOT NULL,
    metadata_configuration jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


--
-- Data for Name: audit_log_entries; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.audit_log_entries (instance_id, id, payload, created_at, ip_address) FROM stdin;
\.


--
-- Data for Name: custom_oauth_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.custom_oauth_providers (id, provider_type, identifier, name, client_id, client_secret, acceptable_client_ids, scopes, pkce_enabled, attribute_mapping, authorization_params, enabled, email_optional, issuer, discovery_url, skip_nonce_check, cached_discovery, discovery_cached_at, authorization_url, token_url, userinfo_url, jwks_uri, created_at, updated_at, custom_claims_allowlist, client_auth_method, client_assertion_audience) FROM stdin;
\.


--
-- Data for Name: flow_state; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.flow_state (id, user_id, auth_code, code_challenge_method, code_challenge, provider_type, provider_access_token, provider_refresh_token, created_at, updated_at, authentication_method, auth_code_issued_at, invite_token, referrer, oauth_client_state_id, linking_target_id, email_optional) FROM stdin;
\.


--
-- Data for Name: identities; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.identities (provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at, id) FROM stdin;
\.


--
-- Data for Name: instances; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.instances (id, uuid, raw_base_config, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_amr_claims; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_amr_claims (session_id, created_at, updated_at, authentication_method, id) FROM stdin;
\.


--
-- Data for Name: mfa_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_challenges (id, factor_id, created_at, verified_at, ip_address, otp_code, web_authn_session_data) FROM stdin;
\.


--
-- Data for Name: mfa_factors; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_factors (id, user_id, friendly_name, factor_type, status, created_at, updated_at, secret, phone, last_challenged_at, web_authn_credential, web_authn_aaguid, last_webauthn_challenge_data) FROM stdin;
\.


--
-- Data for Name: mfa_recovery_code_sets; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_recovery_code_sets (id, user_id, mfa_factor_id, failed_verification_count, verification_locked_until, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: mfa_recovery_codes; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.mfa_recovery_codes (id, mfa_recovery_code_set_id, code_hash, consumed_at, created_at) FROM stdin;
\.


--
-- Data for Name: oauth_authorizations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_authorizations (id, authorization_id, client_id, user_id, redirect_uri, scope, state, resource, code_challenge, code_challenge_method, response_type, status, authorization_code, created_at, expires_at, approved_at, nonce) FROM stdin;
\.


--
-- Data for Name: oauth_client_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_client_states (id, provider_type, code_verifier, created_at) FROM stdin;
\.


--
-- Data for Name: oauth_clients; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_clients (id, client_secret_hash, registration_type, redirect_uris, grant_types, client_name, client_uri, logo_uri, created_at, updated_at, deleted_at, client_type, token_endpoint_auth_method) FROM stdin;
\.


--
-- Data for Name: oauth_consents; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.oauth_consents (id, user_id, client_id, scopes, granted_at, revoked_at) FROM stdin;
\.


--
-- Data for Name: one_time_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.one_time_tokens (id, user_id, token_type, token_hash, relates_to, created_at, updated_at, expires_at, link_token_hash) FROM stdin;
\.


--
-- Data for Name: refresh_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.refresh_tokens (instance_id, id, token, user_id, revoked, created_at, updated_at, parent, session_id) FROM stdin;
\.


--
-- Data for Name: saml_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_providers (id, sso_provider_id, entity_id, metadata_xml, metadata_url, attribute_mapping, created_at, updated_at, name_id_format, dedicated_scope) FROM stdin;
\.


--
-- Data for Name: saml_relay_states; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.saml_relay_states (id, sso_provider_id, request_id, for_email, redirect_to, created_at, updated_at, flow_state_id) FROM stdin;
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.schema_migrations (version) FROM stdin;
20171026211738
20171026211808
20171026211834
20180103212743
20180108183307
20180119214651
20180125194653
00
20210710035447
20210722035447
20210730183235
20210909172000
20210927181326
20211122151130
20211124214934
20211202183645
20220114185221
20220114185340
20220224000811
20220323170000
20220429102000
20220531120530
20220614074223
20220811173540
20221003041349
20221003041400
20221011041400
20221020193600
20221021073300
20221021082433
20221027105023
20221114143122
20221114143410
20221125140132
20221208132122
20221215195500
20221215195800
20221215195900
20230116124310
20230116124412
20230131181311
20230322519590
20230402418590
20230411005111
20230508135423
20230523124323
20230818113222
20230914180801
20231027141322
20231114161723
20231117164230
20240115144230
20240214120130
20240306115329
20240314092811
20240427152123
20240612123726
20240729123726
20240802193726
20240806073726
20241009103726
20250717082212
20250731150234
20250804100000
20250901200500
20250903112500
20250904133000
20250925093508
20251007112900
20251104100000
20251111201300
20251201000000
20260115000000
20260121000000
20260219120000
20260302000000
20260625000000
20260821000000
20260821010000
20260824000000
20260824000001
20260831180000
20260911120000
20261030120000
20261116120000
\.


--
-- Data for Name: scim_tokens; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.scim_tokens (id, sso_provider_id, token_hash, prefix, created_at, expires_at, revoked_at, last_used_at) FROM stdin;
\.


--
-- Data for Name: scim_users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.scim_users (id, sso_provider_id, user_id, resource, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: sessions; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sessions (id, user_id, created_at, updated_at, factor_id, aal, not_after, refreshed_at, user_agent, ip, tag, oauth_client_id, refresh_token_hmac_key, refresh_token_counter, scopes) FROM stdin;
\.


--
-- Data for Name: sso_domains; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_domains (id, sso_provider_id, domain, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: sso_providers; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.sso_providers (id, resource_id, created_at, updated_at, disabled) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at, invited_at, confirmation_token, confirmation_sent_at, recovery_token, recovery_sent_at, email_change_token_new, email_change, email_change_sent_at, last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin, created_at, updated_at, phone, phone_confirmed_at, phone_change, phone_change_token, phone_change_sent_at, email_change_token_current, email_change_confirm_status, banned_until, reauthentication_token, reauthentication_sent_at, is_sso_user, deleted_at, is_anonymous) FROM stdin;
\.


--
-- Data for Name: webauthn_challenges; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.webauthn_challenges (id, user_id, challenge_type, session_data, created_at, expires_at) FROM stdin;
\.


--
-- Data for Name: webauthn_credentials; Type: TABLE DATA; Schema: auth; Owner: -
--

COPY auth.webauthn_credentials (id, user_id, credential_id, public_key, attestation_type, aaguid, sign_count, transports, backup_eligible, backed_up, friendly_name, created_at, updated_at, last_used_at) FROM stdin;
\.


--
-- Data for Name: Activity; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Activity" (id, "farmId", "fieldId", "cropId", title, "activityType", date, status, cost, "machineryUsed", notes, "createdAt", "updatedAt", "materialCost", "stageNumber", "wagePerDay", "workDays", "workerCount") FROM stdin;
66c6e6e5-d2c6-4417-8ef2-ba5c9c8410c5	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	acitamaprid	PESTICIDE	2026-11-16 00:00:00	COMPLETED	0	\N		2026-11-23 20:38:30.072	2026-11-23 20:38:30.072	0	\N	0	0	0
\.


--
-- Data for Name: Crop; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Crop" (id, "farmId", "fieldId", "fieldSectionId", name, variety, season, area, "sowingDate", "expectedHarvestDate", "actualHarvestDate", status, "targetYield", "actualYield", notes, "createdAt", "updatedAt", "actualFirstHarvest", "currentStageName", "currentStageNumber", "estDaysToHarvest", "expectedFirstHarvest", "ratePerKg", "totalProductionKg", "hamaliPackSize", "hamaliPackUnit", "hamaliRatePerPack") FROM stdin;
17c4812f-e589-4c72-8bbb-7d98dfc32736	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	\N	tomato		ZAID	3	2026-11-29 00:00:00	2027-01-03 00:00:00	\N	GROWING	20000	\N		2026-11-28 20:30:45.952	2026-11-28 20:30:45.952	\N	Planting / Sowing	6	35	2027-01-03 00:00:00	0	0	\N	\N	\N
34aa9d13-dbd6-406b-a74f-d8e8be543a7f	352e766e-dc87-4617-ada3-3f8b0b02e40e	02bcabc3-02a4-4600-9254-07d8ca0d4baa	\N	Cucumber		ZAID	1	2026-10-13 00:00:00	2026-11-17 00:00:00	\N	GROWING	20000	\N		2026-11-28 20:30:17.276	2026-11-28 20:43:56.962	\N	Planting / Sowing	6	35	2026-11-17 00:00:00	0	0	\N	\N	\N
2664a83e-0316-4fa8-82c7-5dcba3c56687	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	\N	chilli		ZAID	2	2026-08-27 00:00:00	2026-10-01 00:00:00	\N	GROWING	100000	\N		2026-11-23 21:08:17.307	2026-11-26 20:50:12.672	\N	Planting / Sowing	6	35	2026-10-01 00:00:00	0	0	\N	\N	\N
9d05f141-ae40-4b8d-b285-a2c379e531ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	\N	Cucumber	\N	ZAID	1	2026-10-03 00:00:00	2026-11-07 00:00:00	\N	GROWING	20000	\N	Mulched raised beds with inline drip, fertigation plan	2026-11-23 19:42:35.262	2026-11-27 19:18:32.931	\N	Planting / Sowing	6	35	2026-11-07 00:00:00	20	20	\N	\N	\N
\.


--
-- Data for Name: CropFertilizerMix; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."CropFertilizerMix" (id, "cropId", name, items, "createdAt", "updatedAt") FROM stdin;
765968ca-cc9f-4d64-ac23-db6fc815d27b	9d05f141-ae40-4b8d-b285-a2c379e531ad	after 1st harvesting	[{"inventoryItemId":"a978158e-e9db-4166-9ef3-f79f43a2aeda","quantity":1,"unit":"kg"},{"inventoryItemId":"9eee5b98-848a-4978-8659-a6004351cc3c","quantity":780,"unit":"g"},{"inventoryItemId":"9c70a0f0-eed2-42b9-bda2-3475da729d14","quantity":3700,"unit":"g"},{"inventoryItemId":"5950f9f3-0426-499f-ad33-186c003f7a73","quantity":1,"unit":"kg"},{"inventoryItemId":"87c1f89c-9837-4438-9e49-287c79d3c492","quantity":50,"unit":"g"},{"inventoryItemId":"91f0518b-a896-4124-9c64-cf53a277dc2e","quantity":30,"unit":"g"},{"inventoryItemId":"d4976a27-1b08-41c7-8fb8-3e59a08d8f7f","quantity":2,"unit":"kg"},{"inventoryItemId":"705cd2a6-df56-4830-9404-b57cc7cf14e4","quantity":3,"unit":"kg"},{"inventoryItemId":"9e7fe893-c863-4944-b028-7591cc511bd3","quantity":1.5,"unit":"kg"}]	2026-11-23 23:15:35.833	2026-11-27 17:59:43.672
52ac09ef-b69a-452e-8a90-8d7b035c1138	2664a83e-0316-4fa8-82c7-5dcba3c56687	basel dose	[{"inventoryItemId":"693041d1-6ae3-4243-bc44-634d864d631f","quantity":25,"unit":"kg"},{"inventoryItemId":"42088fbf-353a-4c96-b36d-309a28f14b4c","quantity":25,"unit":"kg"},{"inventoryItemId":"c8566346-6afb-4e29-9592-276d2a7ae1d6","quantity":30,"unit":"kg"},{"inventoryItemId":"b364a11e-2bd3-4acb-b328-9dbf3d82b770","quantity":2,"unit":"kg"}]	2026-11-26 21:06:54.047	2026-11-27 18:41:57.355
e1416d84-396e-4caf-bba3-511b3ebbcdd8	9d05f141-ae40-4b8d-b285-a2c379e531ad	kheera	[{"inventoryItemId":"222d28fc-664b-411b-9fe1-348ff5eda5f2","quantity":2.5,"unit":"kg"},{"inventoryItemId":"9eee5b98-848a-4978-8659-a6004351cc3c","quantity":3.35,"unit":"kg"},{"inventoryItemId":"a978158e-e9db-4166-9ef3-f79f43a2aeda","quantity":950,"unit":"g"},{"inventoryItemId":"705cd2a6-df56-4830-9404-b57cc7cf14e4","quantity":500,"unit":"g"},{"inventoryItemId":"87c1f89c-9837-4438-9e49-287c79d3c492","quantity":60,"unit":"g"}]	2026-11-27 19:07:23.57	2026-11-27 19:07:23.57
\.


--
-- Data for Name: CropSale; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."CropSale" (id, "cropId", "buyerName", "buyerPhone", "mandiName", "saleDate", quantity, "pricePerUnit", "totalAmount", deductions, "netAmount", "amountReceived", "paymentStatus", "paymentMode", "invoiceNumber", notes, "createdAt", commission, "hamaliCost", "transportCost", unit) FROM stdin;
3fce9056-68f4-4016-810e-6349526d08c5	\N	Aggarwal Vegetable Commission Agent	\N	Subzi Mandi	2026-11-23 19:30:37.47	850	26	22100	2476	19624	15000	PARTIAL	BANK_TRANSFER	MND-KHEERA-4784	Grade A Kheera dispatched in 34 crates	2026-11-23 19:30:44.785	1326	350	800	Kg
7f772cad-b23f-4548-9e70-ef38a0030678	\N	Ramesh Aadhatia		Local Subzi Mandi	2026-11-23 00:00:00	200	22	4400	782	3618	3618	PAID	BANK_TRANSFER	MND-2026-3914		2026-11-23 19:40:09.127	352	30	400	Kg
\.


--
-- Data for Name: CropStage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."CropStage" (id, "cropId", "stageNumber", "stageKey", "stageName", "hindiName", status, "estDaysOffset", "expectedDate", "actualDate", "completedDate", "workerCount", "workDays", "wagePerDay", "labourCost", "materialItems", "materialCost", "totalCost", notes, "createdAt", "updatedAt") FROM stdin;
78b2e0ef-b7ff-4133-891f-605a6914a692	9d05f141-ae40-4b8d-b285-a2c379e531ad	2	BED_PREP	Bed Preparation	बेड निर्माण	COMPLETED	-6	2026-09-27 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:35.831	2026-11-26 20:12:37.848
f7384bf0-7509-47c8-891f-cae65e64cde5	9d05f141-ae40-4b8d-b285-a2c379e531ad	1	FIELD_PREP	Field Preparation	जुताई व कल्टीवेशन	COMPLETED	-10	2026-09-23 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:35.548	2026-11-26 20:12:37.562
d617c25b-9683-466d-a2be-cd08758f7c5b	9d05f141-ae40-4b8d-b285-a2c379e531ad	3	BASAL_DOSE	Basal Dose Application	बेसल डोज़ (आधार खाद)	COMPLETED	-4	2026-09-29 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:35.975	2026-11-26 20:12:37.994
859ff3c7-577e-4fd2-aad3-1f76d5129c77	9d05f141-ae40-4b8d-b285-a2c379e531ad	4	DRIP_SETUP	Drip Line Setup	ड्रिप लाइन बिछाना व टेस्टिंग	COMPLETED	-3	2026-09-30 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.119	2026-11-26 20:12:38.138
083381f5-eba9-4347-a3a7-6d7247ed9d9a	9d05f141-ae40-4b8d-b285-a2c379e531ad	5	MULCHING	Mulching Film & Punching	मल्चिंग पेपर व होल पंचिंग	COMPLETED	-1	2026-10-02 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.263	2026-11-26 20:12:38.284
e64dcdf1-229b-40aa-8765-97636abe46de	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	1	FIELD_PREP	Field Preparation	जुताई व कल्टीवेशन	COMPLETED	-10	2026-10-03 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:17.557	2026-11-28 20:43:55.556
aade6e5a-6ed1-4728-a410-ad687722a4b5	2664a83e-0316-4fa8-82c7-5dcba3c56687	2	BED_PREP	Bed Preparation	बेड निर्माण	COMPLETED	-6	2026-08-21 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:17.87	2026-11-26 20:50:11.503
e0e79ed1-a318-4aab-8c87-3ccecde4abc1	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	2	BED_PREP	Bed Preparation	बेड निर्माण	COMPLETED	-6	2026-10-07 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:17.831	2026-11-28 20:43:55.712
fc358930-7196-484a-8d73-f2698539d982	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	3	BASAL_DOSE	Basal Dose Application	बेसल डोज़ (आधार खाद)	COMPLETED	-4	2026-10-09 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:17.971	2026-11-28 20:43:55.869
84456966-db28-488c-abff-352d6d8cf2f4	2664a83e-0316-4fa8-82c7-5dcba3c56687	4	DRIP_SETUP	Drip Line Setup	ड्रिप लाइन बिछाना व टेस्टिंग	COMPLETED	-3	2026-08-24 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.152	2026-11-26 20:50:11.795
cc1b3d2e-ccee-4120-b07d-8dda4d8ef267	9d05f141-ae40-4b8d-b285-a2c379e531ad	6	PLANTING	Planting / Sowing	रोपाई / बुवाई (Transplanting/Sowing)	IN_PROGRESS	0	2026-10-03 00:00:00	2026-10-03 00:00:00	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.408	2026-11-26 20:12:38.432
ec47fe6b-b409-4dd4-8667-95cc53ded8a8	9d05f141-ae40-4b8d-b285-a2c379e531ad	9	MANDI_SALE	Mandi Sale & Recovery	मंडी बिक्री व पेमेंट वसूली	PENDING	36	2026-11-08 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.834	2026-11-26 20:12:39.005
ce18b966-b4c9-48a0-98bd-2ae74fb6a286	9d05f141-ae40-4b8d-b285-a2c379e531ad	7	CROP_CARE	Crop Care & Fertigation	फसल सुरक्षा, फर्टिगेशन व स्प्रे	PENDING	7	2026-10-10 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.551	2026-11-26 20:12:38.719
93cecafb-b873-4ff3-ad5b-865df9138282	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	4	DRIP_SETUP	Drip Line Setup	ड्रिप लाइन बिछाना व टेस्टिंग	COMPLETED	-3	2026-10-10 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.111	2026-11-28 20:43:56.025
43e87e69-c2f5-41aa-88f1-b555cd824b06	9d05f141-ae40-4b8d-b285-a2c379e531ad	8	HARVESTING	Harvesting & Picking	तुड़ाई व पिकिंग (Daily/Weekly)	PENDING	35	2026-11-07 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 19:42:36.692	2026-11-26 20:12:38.864
a5156137-c9f7-4f8c-99fe-e5760516412d	2664a83e-0316-4fa8-82c7-5dcba3c56687	5	MULCHING	Mulching Film & Punching	मल्चिंग पेपर व होल पंचिंग	COMPLETED	-1	2026-08-26 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.296	2026-11-26 20:50:11.942
e77d28f5-b462-4d7e-b9de-9540079f7735	2664a83e-0316-4fa8-82c7-5dcba3c56687	6	PLANTING	Planting / Sowing	रोपाई / बुवाई (Transplanting/Sowing)	IN_PROGRESS	0	2026-08-27 00:00:00	2026-08-27 00:00:00	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.438	2026-11-26 20:50:12.088
480ce35a-83e9-4e6e-8803-e55d68fa3f5e	2664a83e-0316-4fa8-82c7-5dcba3c56687	7	CROP_CARE	Crop Care & Fertigation	फसल सुरक्षा, फर्टिगेशन व स्प्रे	PENDING	7	2026-09-03 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.582	2026-11-26 20:50:12.231
ac8b08f5-d715-4810-8851-a49c5696d883	2664a83e-0316-4fa8-82c7-5dcba3c56687	8	HARVESTING	Harvesting & Picking	तुड़ाई व पिकिंग (Daily/Weekly)	PENDING	35	2026-10-01 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.724	2026-11-26 20:50:12.378
115e2cb1-06b0-4f2d-8818-ce703de5e83f	2664a83e-0316-4fa8-82c7-5dcba3c56687	9	MANDI_SALE	Mandi Sale & Recovery	मंडी बिक्री व पेमेंट वसूली	PENDING	36	2026-10-02 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.868	2026-11-26 20:50:12.527
fca10283-390a-49da-ad5b-b2bed404b118	2664a83e-0316-4fa8-82c7-5dcba3c56687	1	FIELD_PREP	Field Preparation	जुताई व कल्टीवेशन	COMPLETED	-10	2026-08-17 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:17.588	2026-11-26 20:50:11.36
072db1d0-4ffb-42de-820d-902e0d0629fc	2664a83e-0316-4fa8-82c7-5dcba3c56687	3	BASAL_DOSE	Basal Dose Application	बेसल डोज़ (आधार खाद)	COMPLETED	-4	2026-08-23 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-23 21:08:18.01	2026-11-26 20:50:11.646
a050a4ba-ed1f-4dad-aae7-2f21f9890aa0	17c4812f-e589-4c72-8bbb-7d98dfc32736	1	FIELD_PREP	Field Preparation	जुताई व कल्टीवेशन	COMPLETED	-10	2026-11-19 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.095	2026-11-28 20:30:46.095
42a11cf0-b2cc-4aea-9f15-5237ac588363	17c4812f-e589-4c72-8bbb-7d98dfc32736	2	BED_PREP	Bed Preparation	बेड निर्माण	COMPLETED	-6	2026-11-23 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.233	2026-11-28 20:30:46.233
173002a3-677c-42e0-b1ce-1140183f1f28	17c4812f-e589-4c72-8bbb-7d98dfc32736	3	BASAL_DOSE	Basal Dose Application	बेसल डोज़ (आधार खाद)	COMPLETED	-4	2026-11-25 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.375	2026-11-28 20:30:46.375
0d0d0ed4-e7f1-47b5-8236-78d4f5094325	17c4812f-e589-4c72-8bbb-7d98dfc32736	4	DRIP_SETUP	Drip Line Setup	ड्रिप लाइन बिछाना व टेस्टिंग	COMPLETED	-3	2026-11-26 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.513	2026-11-28 20:30:46.513
b9d9edb6-79ec-44aa-9bdb-ec6c3ff67e8f	17c4812f-e589-4c72-8bbb-7d98dfc32736	5	MULCHING	Mulching Film & Punching	मल्चिंग पेपर व होल पंचिंग	COMPLETED	-1	2026-11-28 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.651	2026-11-28 20:30:46.651
27f92298-83be-4364-a20e-f9861a9b6093	17c4812f-e589-4c72-8bbb-7d98dfc32736	6	PLANTING	Planting / Sowing	रोपाई / बुवाई (Transplanting/Sowing)	IN_PROGRESS	0	2026-11-29 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.787	2026-11-28 20:30:46.787
99c5eee6-1962-47df-a940-f927d7bfc448	17c4812f-e589-4c72-8bbb-7d98dfc32736	7	CROP_CARE	Crop Care & Fertigation	फसल सुरक्षा, फर्टिगेशन व स्प्रे	PENDING	7	2026-12-06 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:46.927	2026-11-28 20:30:46.927
46b04f73-4546-459b-910c-2e55e50ae221	17c4812f-e589-4c72-8bbb-7d98dfc32736	8	HARVESTING	Harvesting & Picking	तुड़ाई व पिकिंग (Daily/Weekly)	PENDING	35	2027-01-03 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:47.066	2026-11-28 20:30:47.066
ad7392cb-e0ea-4148-8df8-80aab739d3cd	17c4812f-e589-4c72-8bbb-7d98dfc32736	9	MANDI_SALE	Mandi Sale & Recovery	मंडी बिक्री व पेमेंट वसूली	PENDING	36	2027-01-04 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:47.204	2026-11-28 20:30:47.204
4931fde9-80de-4058-9bd9-326d8ac36b9b	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	7	CROP_CARE	Crop Care & Fertigation	फसल सुरक्षा, फर्टिगेशन व स्प्रे	PENDING	7	2026-10-20 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.533	2026-11-28 20:43:56.492
fdd61dad-7b33-45ad-b033-a30a5a84f502	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	8	HARVESTING	Harvesting & Picking	तुड़ाई व पिकिंग (Daily/Weekly)	PENDING	35	2026-11-17 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.671	2026-11-28 20:43:56.648
f070e73a-8ed4-4f7e-94c1-f5a5240f3a17	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	9	MANDI_SALE	Mandi Sale & Recovery	मंडी बिक्री व पेमेंट वसूली	PENDING	36	2026-11-18 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.811	2026-11-28 20:43:56.806
89f9c526-75b5-4740-989b-43e4f12702fb	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	5	MULCHING	Mulching Film & Punching	मल्चिंग पेपर व होल पंचिंग	COMPLETED	-1	2026-10-12 00:00:00	\N	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.254	2026-11-28 20:43:56.18
739983b2-7c76-4a07-b2a9-8e6c17a36c2f	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	6	PLANTING	Planting / Sowing	रोपाई / बुवाई (Transplanting/Sowing)	IN_PROGRESS	0	2026-10-13 00:00:00	2026-10-13 00:00:00	\N	0	0	0	0	\N	0	0	\N	2026-11-28 20:30:18.396	2026-11-28 20:43:56.336
\.


--
-- Data for Name: Expense; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Expense" (id, "farmId", "fieldId", "cropId", category, title, amount, date, "paymentStatus", "paymentMode", "receiptNumber", notes, "createdAt", "stageNumber") FROM stdin;
f804436b-2fe3-413c-9d8a-8fbf14c04c15	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:25:19.436	\N
c290fb7a-fe23-49f5-8ad7-c9aaa74bf18a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:25:32.416	\N
f0701742-5a85-4296-9680-a1e76a555375	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-10 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:25:44.166	\N
af77ccf1-d717-451e-9b5f-def61f20bd37	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:26:18.684	\N
433c35a1-307e-4101-83e3-690e67ef3ba9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:26:31.264	\N
e0ab7a21-2153-492f-8607-7a21b36cd375	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:26:42.294	\N
a127101a-0902-4076-b459-f2e3f209ef6f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:26:57.483	\N
eedc4fdf-90be-43ff-bbaa-8299a44fe87d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	133.3333333333333	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:27:08.735	\N
461f88b9-82d1-4513-b205-ed188bd4c972	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:27:54.911	\N
64f0c975-ceb6-47aa-b440-953c740673cf	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:28:08.781	\N
e2f7c05e-60db-46b3-b2a7-38e13a9f091b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:28:21.071	\N
a74524f4-a108-49f1-8a00-9296411d71c9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	133.3333333333333	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:28:30.65	\N
589e3538-5851-49f5-981b-95c13ff35dc5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:28:44.512	\N
c1a52179-c185-4141-9d4e-e65f763150bd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-23 22:33:55.312	\N
56ab8042-aeb4-4a3b-acd6-2ec39a697a95	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:22.332	\N
512d6963-9028-476d-b27c-76d83eb7aa2b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:22.916	\N
9c9edbdb-2180-47a7-969e-ea5791e50bf3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-23 22:33:55.606	\N
bbede2a4-31f6-48bf-b5e8-1736c92aae23	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-23 22:47:57.889	\N
ad347880-ca8b-4b51-a82f-461d1c861015	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-23 22:47:57.311	\N
8137a12a-bdf1-4f80-9fdb-4bd16b5716a0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:23.357	\N
9118014a-e473-4ad0-951a-e850ea600281	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-23 22:33:54.865	\N
c4377c66-f3ca-4360-81d4-26fa2542ce2e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-23 22:33:56.192	\N
053cee1d-294b-4e55-a327-f2b362e45d23	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-23 22:33:55.904	\N
e0c5a113-a901-466b-8aca-04bf697135df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-23 22:47:57.601	\N
e0c96a31-763a-4d93-8546-45ee97b902a4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-23 22:48:44.001	\N
993dc2e6-e651-43c2-a325-2c7c9e2c6ec0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-23 22:48:44.577	\N
f8abb04b-0ba0-48ba-9836-1c47441a0168	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-23 22:48:44.289	\N
b417faa9-3e96-43ce-85c9-4b2d4eebf9da	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-23 22:47:56.877	\N
4e676c29-7c2e-44d5-b142-f62550d5ad23	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-23 22:47:58.178	\N
ed3ad598-c52a-496c-9cdb-78a578d0bee2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:23.794	\N
841595b7-70e4-4c71-b969-a5c8a027e02d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:24.229	\N
07907a3f-4a7f-4f87-b7c1-cd9226ba77c3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:25.372	\N
2b66bc2e-c94f-410c-9636-4d9d5b317c44	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:25.809	\N
6661cb1d-660c-4ed3-95fc-81ce5d64d199	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-09 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:26.25	\N
9212b645-bab9-4d68-be26-f7db4ada9e1c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-10 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:26.69	\N
0384c023-8c54-46b9-98cf-f6e6560711ce	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:27.407	\N
4d790396-6c68-47a8-8524-2d4d34498296	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:27.839	\N
f6658c31-865c-49de-a29b-b34217b67db8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:28.285	\N
3b594b45-adbe-4263-982f-37ca9c597e9f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:28.718	\N
37a4353f-3f43-4e32-840a-4d79a1610db9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:29.152	\N
b83d2aea-9ae0-4eb6-bed6-262af7f97e51	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:29.592	\N
89190521-cf45-4a3f-9d9a-74f1d2254daf	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:31.354	\N
1be6d585-e67c-4e53-9279-9bb45c084b54	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:55:32.521	\N
a50f1696-084a-4b83-872e-f1864a0b613e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:32.958	\N
07da95d3-82e1-4f15-a1dd-67a0dc5577c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:53:25.783	\N
57cb3bb6-dd58-45b4-a30f-e926adc7041a	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (खीरा) (after 1st harvesting)	35.88	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g	2026-11-24 16:53:27.097	\N
479a9682-a0a1-4601-be1e-707e5367ad61	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (खीरा) (after 1st harvesting)	273.8	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g	2026-11-24 16:53:28.26	\N
ffbf25b1-28d3-4078-bda1-861038c9bf76	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:53:29.438	\N
c87ae7d6-8d7b-4dab-ac7f-e1d10f57405e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (खीरा) (after 1st harvesting)	40	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g	2026-11-24 16:53:30.622	\N
755e9ddc-b0a2-4ccc-9b28-e79baee420c2	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (खीरा) (after 1st harvesting)	12	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g	2026-11-24 16:53:31.784	\N
23630908-1a8c-47cb-a7d7-4f9e923e896f	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (खीरा) (after 1st harvesting)	396	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg	2026-11-24 16:53:32.957	\N
7bb08a21-93af-4610-af0e-6e0d620263d1	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (खीरा) (after 1st harvesting)	114	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg	2026-11-24 16:53:34.129	\N
ca96061c-0f3e-41b7-9701-81353b19bff7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:33.394	\N
a8dd4259-e01f-4183-9921-963e463609b7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:33.829	\N
744439f7-3cc4-42b0-8cc7-3ebbf5c07de2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:36.321	\N
d8a33fc1-548e-4ad1-8f3d-4d32bd7e7b6f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:36.767	\N
edcb44c2-f570-4b6d-a88d-e9f116b82cf1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:37.207	\N
ef7e7060-8a5e-41af-91cf-5d56d35c3f62	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (खीरा) (after 1st harvesting)	36	2026-11-20 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg	2026-11-24 16:53:35.304	\N
2c424d9e-1649-4ecf-8c21-0aca267cdbf8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:53:47.561	\N
afc1df75-1cf4-4955-a028-eaec722319c8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (खीरा) (after 1st harvesting)	35.88	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g	2026-11-24 16:53:48.923	\N
c8969cb4-1b70-4ad2-9606-b7d60e89e308	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (खीरा) (after 1st harvesting)	273.8	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g	2026-11-24 16:53:50.134	\N
5be09ba4-e0d3-4d94-982f-c6aca4e93943	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:53:51.35	\N
24909a4a-7648-45f4-82b5-2fd3df8c3054	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (खीरा) (after 1st harvesting)	40	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g	2026-11-24 16:53:52.561	\N
1bc46196-ed87-4d5c-a3bf-02a914413344	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (खीरा) (after 1st harvesting)	12	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g	2026-11-24 16:53:53.775	\N
898ed927-11c9-416a-8ce5-cd13815f061e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (खीरा) (after 1st harvesting)	396	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg	2026-11-24 16:53:54.992	\N
82d37041-04ef-479b-9f65-d9bab11f1284	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (खीरा) (after 1st harvesting)	114	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg	2026-11-24 16:53:56.199	\N
3e80bd61-4ad0-4b87-930d-b1cba1fa7e5e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (खीरा) (after 1st harvesting)	36	2026-11-21 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg	2026-11-24 16:53:57.417	\N
b45a150c-2599-4f19-9ca4-726d61d1d5c8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:54:47.294	\N
93715f62-90b3-48cd-ad55-a6b357b7ec49	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (खीरा) (after 1st harvesting)	35.88	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g	2026-11-24 16:54:48.587	\N
1c60783a-ab94-475b-96f5-2e4e27f3a3e8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (खीरा) (after 1st harvesting)	273.8	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g	2026-11-24 16:54:49.751	\N
186f8446-37a9-4a1e-9043-9a467c3eab9d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-24 16:54:50.909	\N
660bbb27-ca6c-4588-a941-75728a0d0ea6	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (खीरा) (after 1st harvesting)	40	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g	2026-11-24 16:54:52.06	\N
6cf8b48c-eaaa-45ff-9341-eae8ada1c038	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (खीरा) (after 1st harvesting)	12	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g	2026-11-24 16:54:53.218	\N
651460c3-06bf-4694-8a17-e5183bab4029	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (खीरा) (after 1st harvesting)	396	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg	2026-11-24 16:54:54.37	\N
a13ffc6e-ff6b-4b19-97b1-b15d6bc070cf	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (खीरा) (after 1st harvesting)	114	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg	2026-11-24 16:54:55.523	\N
d7df0c82-5f3a-4793-928e-c24fab1d51a0	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (खीरा) (after 1st harvesting)	36	2026-11-19 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg	2026-11-24 16:54:56.682	\N
5d3a25b7-791f-4a9f-9a4e-25954136b129	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:23:00.925	\N
dc54da5e-995f-46d9-aa42-4b4a4464076a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:38.824	\N
4424cf03-1f18-445f-bdea-1c80f2e4ecdd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:23:02.197	\N
7d80a165-2d5e-44a6-b372-5ec85c4dc156	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:23:01.629	\N
f6307667-96c8-49a4-a622-48b64529b2a6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-24 19:23:01.912	\N
cf90146d-e336-4dbe-8871-2116460bc16c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 19:23:02.479	\N
b7a09b97-30df-4ebf-96dc-3e5b05384166	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:23:02.764	\N
462ac073-2cd6-4499-8c8e-7f82a92917b5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:23:03.048	\N
a4db581a-dac2-4bbc-be4f-2f97270d4c15	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:28:54.539	\N
491c27af-ed6d-47a1-84ed-f63a6cd43507	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:39.958	\N
5bc45bd0-252b-4097-adfe-2d335696f58e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:40.397	\N
22d7d462-858b-4203-949a-6196fac1ee68	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:40.837	\N
f769d5ed-1aab-40d9-a0d0-17eaaa0e6d02	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-24 19:55:41.275	\N
701b817d-4677-4ebe-bd5a-87c2ad793d99	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:42.153	\N
b26b8d01-3eb5-40c1-9e95-da6c095b292c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:42.592	\N
53d93101-afde-439d-9fc1-609d162fb550	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:43.032	\N
a6339347-9c71-4974-9534-029373ea82b6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:43.476	\N
4851bdcc-70ea-4440-89d8-d36b4559d225	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:44.254	\N
82bee422-a04f-41ff-9a5a-f9c1aacf1997	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:44.689	\N
190332ad-565f-4417-bed7-5bd5bfa04ddb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:45.131	\N
23b351b2-c00d-4096-86ec-065f49dc2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-09 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:45.57	\N
da9f1a9c-d6d5-4210-bb6c-7dc2d6810fd7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-10 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:46.007	\N
82d6a2dc-81e4-4765-9d95-dc2765a5b367	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:46.741	\N
1522930f-6386-4fcb-b1d4-bd439d6c3f04	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:47.178	\N
af6856e1-a8c7-42cc-9c2f-d0c13e9621cb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:47.618	\N
d6d872d1-3a1b-4276-84c6-0a0f9e7deab6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:48.485	\N
4a8e0413-ce57-4c38-af1e-897520f1a2f0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:49.266	\N
60528658-15d3-428d-bb6b-36b677b952d4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:23:01.346	\N
b57df747-4599-43bf-ad43-bdda3a514d7d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:23:03.331	\N
85b70b6c-f92d-4ceb-a09e-a2028726e71e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:24:03.855	\N
82a7fcd5-b91a-404e-8183-7b2be00f3246	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:24:17.946	\N
0743921e-5422-4f21-9603-01a795e431fe	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:24:30.253	\N
dc214b24-7d49-4a44-9f22-6010540b634a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:24:48.075	\N
42349d84-b2e6-4cbc-bba5-87901bba2879	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:24:59.33	\N
2582b3ca-df87-4be3-8204-70be2c38922c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-24 19:25:08.345	\N
17179821-bc4f-4ce9-b465-8b450da09514	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:49.709	\N
93bac9b3-5f72-4b10-8a51-ee6e0011ba7f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:50.146	\N
46077323-2e02-46df-8120-1daf893fce05	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:50.591	\N
e3dd60cf-2a1d-46b5-a535-6265cf24d44d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:51.032	\N
f50ed3cc-c470-494b-a038-2c8bc63d912c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:51.476	\N
96d26a68-ab1e-4bf8-bcc1-15baf2621453	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-24 19:55:51.916	\N
fc843fd8-3900-4aee-855f-1c421518e187	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:52.796	\N
021c01ef-e0f2-45c3-bc69-ce8d6ce62ec0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:53.239	\N
5e6add8f-5826-42ea-b290-56d551ec27ec	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:53.682	\N
5b9d7769-8592-4da3-b8b0-b2e4b9805088	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:54.121	\N
5c8c5af8-d72b-4846-ac99-daddcf087454	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:54.91	\N
f1dc4d31-ebda-4643-a804-1e361661156e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:55.353	\N
3bf27b62-8f2b-4484-b935-de81d189f729	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	166.6666666666667	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:55.789	\N
bccd3858-0271-4e86-8478-63f98e12bb86	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-11 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:57.251	\N
b7137081-da08-492f-91ff-edf598b76df2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:57.978	\N
88f26df4-9557-4f0f-aa7b-bc496325dddb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:58.421	\N
2777ba07-2936-478a-aa0f-1e52a2aa1200	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:58.864	\N
8b78b28a-7f77-4070-a968-9a5b547c47c2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:59.303	\N
624d2bc7-58a9-4cea-b1a5-6eed3a623047	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:55:59.744	\N
85e59639-3c58-4db6-9c09-dec0fdadd06d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:00.175	\N
734f191c-9a0c-41d5-9396-f0401cea0ace	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:00.62	\N
37d7bd2e-ad89-4467-af72-ffd39711b90a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:01.404	\N
398d15a3-1592-48a5-9846-9a18081fadf6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:01.847	\N
2866084e-55a4-499c-8faa-0c989f9aa609	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:02.286	\N
b07d6371-2104-4c3b-81d3-615d8029bc88	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:02.727	\N
b135fc2e-bfc2-4ad9-a619-7ff36c5730bc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-24 19:56:03.609	\N
45750ae2-441f-4d5b-beec-82b79e1335aa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:05.659	\N
a155cee5-f414-40f7-aad4-a69988f5cf92	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:06.096	\N
b54bf88b-e874-414a-92fe-a9afeeb2d614	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:06.539	\N
0757c80c-3c36-45a0-84f4-64d7f7f22546	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:11.653	\N
b1fd4214-2962-47fb-978d-8ceb3b7287fa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:13.524	\N
fa597c2d-8cdd-4a1d-8cb4-e37f034c7d9a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:13.969	\N
7331f1c7-6882-4596-acdc-30b51a4411a8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:14.419	\N
558e2012-5145-4ac2-9fb8-0cbab02335ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:14.857	\N
d5e8cf74-fe52-4f4d-b679-19c1541825df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:15.291	\N
d0483e62-efd5-4d70-8677-ece600286610	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:16.309	\N
90587f69-3931-46cc-bd85-91860f33ae66	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:16.748	\N
a17d7374-43b2-47b1-8507-d2b21f4710e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-24 19:56:17.631	\N
783de354-7d2b-45ea-8a14-87a92679669e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:18.068	\N
551b9a51-2ab9-4eca-a93d-c384c68658b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:18.512	\N
0fa93f7b-c3c1-4830-bc5b-27e5561c069e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-03 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:18.949	\N
1242ee18-94db-4f30-98b9-4478bf695424	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:19.388	\N
846bceba-6315-43be-9783-1688d526d4fa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:20.118	\N
c4baf4fc-5ebe-47c7-9d53-c048a99b828e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:20.561	\N
73f5cca2-4e5c-4cf3-8597-58b86bae1b9d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:20.998	\N
71ee7b2f-815c-4f00-b21d-76daf81a599b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:21.44	\N
ed9deb6b-a35d-46bd-8838-9f748333e7c2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:22.477	\N
7a25bdf3-c3ec-4002-9796-5e06b59585fa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:22.914	\N
dd6155b1-5703-4d67-adda-f3cdbae4ecf5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:23.356	\N
08c50f96-6fcb-4032-af84-2e22dd665d22	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:23.799	\N
7a32d5cc-7db9-42e3-8d53-be906e97e5a4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:24.235	\N
c995ef93-a11b-4428-9f8b-c837196f7d9a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:24.673	\N
ec17ca32-3408-4e77-ba07-db7e2264346f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:25.113	\N
0c648da9-4442-471b-a3de-434c5fe03d86	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:25.555	\N
07d00a29-6739-47d6-95ba-7b84477c9a8b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:25.995	\N
59dd10d9-0afc-4061-8d72-9d6fedc0952c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:26.784	\N
31a0f8c8-5b0b-4abf-87ce-e8fc1da1d2ac	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:27.57	\N
2adfb741-baf7-44c7-83f2-7842e80d7a1c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-24 19:56:28.441	\N
b3399e6c-cac6-48ef-b430-45b069653db7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-01 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:29.565	\N
f30e7a6e-eaa2-4380-9d67-38b0d935ab4c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:31.617	\N
5453c33b-7f0c-453c-a923-5dd374a8e3fd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-11-07 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:32.05	\N
45ebc107-b45c-4fd3-967d-c363bf07d284	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:33.066	\N
960b4d75-90fa-4d49-9ba4-febe8cf2e9c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:33.507	\N
411774bc-5d19-4eac-a46d-28695d358dff	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:33.951	\N
fe4d16c3-dadc-44bf-b03c-af44409b0ddc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-24 19:56:35.131	\N
d41d81e5-1b43-4341-b480-3566c8725c88	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:35.572	\N
cc1972d7-337c-4860-81f8-e220a08263e7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:36.348	\N
96c60a92-d87c-4c6a-9d4f-917a56e14cfd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:36.79	\N
5b29a5ca-5dbd-4a85-a1f1-cfd8813a6da7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:37.236	\N
0378f1e6-0d51-4351-a817-58b41412b8a1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:37.675	\N
3083fbb7-aada-430b-aabe-a5837cdb1670	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:38.119	\N
ad33deea-c87e-4691-9121-291149e8ab60	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:38.853	\N
4be30bef-ceaf-401b-947d-e664d3baa3be	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:39.294	\N
5cb147e5-d80f-409c-91ad-b9718a9f72a1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:39.732	\N
af272c3d-13fb-46d3-94e9-8b29ad2bd1b0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-24 19:56:40.614	\N
9f4c9b36-6597-4476-9468-ea28a3739628	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:41.053	\N
61d8a77e-994c-4d7e-bfa4-b6b946a0b57d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:41.493	\N
43198bb7-d5c8-44d4-a14f-510b3263a0da	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:41.936	\N
0ebfe3e0-4ce4-46dd-911d-becd33184ceb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:42.375	\N
a9ea031f-6da5-4236-b814-0b3d17f88015	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:42.816	\N
a4976e96-63e3-4b17-900f-495654a7a725	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:43.259	\N
359e16d3-6795-4b1a-a433-5f5b87dc706b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:43.699	\N
238bad6e-40d1-4886-b830-4d5a1b16adb4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (HALF DAY)	200	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-24 19:56:44.137	\N
c76db32e-54d6-4d36-8709-363bf5da68c0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:47.067	\N
e2bacb7b-0f95-4008-ade8-d38c270bfeec	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:47.51	\N
35ec7e57-2b94-4581-884d-1fe8c07f61a3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:47.955	\N
4b0e824c-80cc-435e-9c43-35a406ba2945	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:48.393	\N
bb49e448-7702-4c4f-bdf3-362a4b6aeb7f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:48.83	\N
3f6d44b2-96b6-4247-9fbd-aaf55bc4528c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:49.269	\N
cf14c0a1-07bd-4614-9773-bd2e75162b79	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:49.706	\N
8e3b1c4e-4392-45d0-96a2-46797f4c48de	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:50.15	\N
e37ac195-1a23-4fe5-9bc4-ae891ce642a7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-24 19:56:51.023	\N
1ba4728d-ebda-436c-8412-1cce9e07b3dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rachna (PRESENT)	400	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d75c462-111f-4339-b349-5770636ed76f	2026-11-24 19:56:51.471	\N
acfc406f-68a9-45e9-a75e-c6867b0bffd1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rachna (PRESENT)	400	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d75c462-111f-4339-b349-5770636ed76f	2026-11-24 19:56:51.91	\N
0acff685-2069-4035-a590-7b364ea3a96c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rachna (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d75c462-111f-4339-b349-5770636ed76f	2026-11-24 19:56:52.354	\N
df9bb0d9-9a57-426d-af7b-6f6e355c706f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-04 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:52.797	\N
a05c062f-721d-4d8d-9897-1aa972aaa0ea	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-05 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:53.235	\N
bff98418-71e2-4eb6-aac5-a0bf2b5849f9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-06 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:53.675	\N
073a90bf-196b-4994-bab6-49c2fecbef63	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:54.118	\N
bcc93dab-037d-455b-a4a7-b0240fb75e2d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:54.559	\N
722ed06e-4b78-4f51-a9b2-9c4b23fc202e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-24 19:56:54.997	\N
e6b37efa-3dfb-42c8-a779-bf2ae9bb7978	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:56:57.844	\N
08f86fc7-0b7c-448a-9184-8ca570daddee	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:56:58.628	\N
3a0d6ff0-d28e-4572-94e1-2479265af9fd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:56:59.067	\N
4e3f4c86-2772-4496-a979-250c57e038b4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:56:59.517	\N
702bc32e-fa3e-47ba-ae18-31c5e4364dc7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:56:59.954	\N
24db2ca4-50b0-4bef-bddf-04d6d1e7cf56	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:00.389	\N
26d06a0c-ca0b-47d1-8eca-77d609a6ec80	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:00.836	\N
1e514ce0-5adf-4d5b-a823-317d8a4ad17e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:01.276	\N
9f8e19b3-8fc5-41cd-9a18-30ada23324ee	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:01.718	\N
2874391d-cc31-4052-bf7f-459fe01ac548	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:02.165	\N
4aeae9ff-1cf9-459f-b56e-ca9d0e8b276d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-24 19:57:03.047	\N
2d72c3f0-f24e-4c9a-83e0-223a51b343ea	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:57:03.484	\N
1859da0a-3973-4341-b2b8-0bfa84378fd5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:57:03.928	\N
e291ba37-97bd-4e32-9f63-7786207370af	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:57:04.365	\N
a5d8cc00-be56-4913-b3c8-8c32cdefb746	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:57:05.244	\N
4e24501d-039a-4ce8-916e-ea5893d55814	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-24 19:57:06.132	\N
42509d3e-b24a-4190-91b1-e8b0eebfc2fb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (HALF DAY)	200	2026-11-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:46.684	\N
7740e4e9-d0e7-4b60-9d07-a9b8da0ab30e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:47.26	\N
957fb4e9-fa36-42c9-94ae-4f0679e70e64	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:47.685	\N
97169db4-044f-4075-92bf-b7ac1cb1d51d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:48.113	\N
c6a59ea3-2169-4567-97e5-e772bf5eec76	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:48.539	\N
888687b2-cfea-4c95-ad9f-b7e60ab0fe61	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-24 20:00:49.68	\N
f733572d-1bf1-49fe-8638-f6b4c446a5d3	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	SEEDS	VNR Sana	5000	2026-10-03 00:00:00	PAID	CASH	\N		2026-11-25 19:54:08.647	\N
7bdda381-682c-4ce3-801c-5da21b2da3ca	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	SEEDS	VNR 446	3100	2026-08-26 00:00:00	PAID	CASH	\N		2026-11-25 20:07:11.299	\N
59e60785-af2c-4ade-af2d-e212e61a2a3b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-27 18:17:28.666	\N
768ab51d-5547-43a4-9c23-a1be68d503be	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (खीरा) (after 1st harvesting)	35.88	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g	2026-11-27 18:17:29.916	\N
ee4a15ca-77bf-4bd7-8199-e419de835a9f	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (खीरा) (after 1st harvesting)	269.0442159383034	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g	2026-11-27 18:17:31.035	\N
557b0df7-114a-46c8-9ce5-c858700b8a20	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (खीरा) (after 1st harvesting)	198	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg	2026-11-27 18:17:32.162	\N
78670579-e445-46d8-b34b-40a9d63b2667	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (खीरा) (after 1st harvesting)	40	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g	2026-11-27 18:17:33.28	\N
10cfc7ec-87a7-4da9-b3d9-e9db0c51dec7	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (खीरा) (after 1st harvesting)	12	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g	2026-11-27 18:17:34.386	\N
c63c20bc-4c9c-4fa8-81fe-cc664e75da54	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	12.11.18 applied to chilli (basel sose)	5500	2026-11-26 18:30:00	PAID	CASH	\N	Fertilizer combination: basel sose; 50 kg	2026-11-26 21:08:25.229	\N
c82fd372-f4ac-4afb-9887-6e532d40e059	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	polysulphate applied to chilli (basel sose)	2000	2026-11-26 18:30:00	PAID	CASH	\N	Fertilizer combination: basel sose; 50 kg	2026-11-26 21:08:26.466	\N
9ebe13f7-9b8d-45c7-bf7c-410a36760a81	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	DAP applied to chilli (basel sose)	1650	2026-11-26 18:30:00	PAID	CASH	\N	Fertilizer combination: basel sose; 60 kg	2026-11-26 21:08:27.576	\N
acd62f85-12ba-43a5-bfbd-b9d4982516ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	HUMIC applied to chilli (basel sose)	1200	2026-11-26 18:30:00	PAID	CASH	\N	Fertilizer combination: basel sose; 4 kg	2026-11-26 21:08:28.682	\N
92faab63-9a71-4060-a751-62a0bc88226c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	OTHER	Mulching	112000	2026-03-12 00:00:00	PAID	CASH	\N		2026-11-27 20:17:47.714	\N
6c77e36c-7201-4dd9-825e-f765a6ed1c63	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 18:12:07.527	\N
8c02a91a-6920-47f2-ae82-4c0e19a2d60f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 18:12:07.818	\N
b43681ff-b24c-42c7-8f71-d67150630d5b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 18:12:08.106	\N
446b7de0-bb57-4772-8338-1fb0db37149a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 18:12:08.397	\N
dc699470-8f46-423c-bb8c-61d022089876	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 18:12:08.686	\N
c14df55e-900e-4714-88bb-9d6875930b4c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 18:12:08.971	\N
a7387ade-8a80-4ba9-a818-31c2d47be7dc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 18:12:09.257	\N
263f502c-f026-492e-bcb1-4b4c3aa033ee	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-28 18:12:09.547	\N
1c325255-f8bd-48aa-8a77-1e74fbb14f94	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	SEEDS	SAAHO	27000	2026-08-26 00:00:00	PAID	CASH	\N		2026-11-25 20:08:20.833	\N
9a690d87-2d01-41f9-88df-43ba36eb86d1	352e766e-dc87-4617-ada3-3f8b0b02e40e	02bcabc3-02a4-4600-9254-07d8ca0d4baa	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	SEEDS	VNR Sana	5000	2026-10-13 00:00:00	PAID	CASH	\N		2026-11-25 19:55:46.71	\N
915250c1-a7ae-4f9d-8f9e-318b1c08978d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (खीरा) (after 1st harvesting)	396	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg	2026-11-27 18:17:35.501	\N
bb1abb93-94d7-4932-98ea-79359ca4747d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (खीरा) (after 1st harvesting)	103.0243902439024	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg	2026-11-27 18:17:36.63	\N
bf64c82d-a794-4d08-a15a-79e07198b5cc	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (खीरा) (after 1st harvesting)	36	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg	2026-11-27 18:17:37.754	\N
02250a7d-0ae5-470d-9443-835135c412be	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	Urea applied to chilli (tomato chilli)	14.27555555555555	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1168 g per acre × 2 acres = 2336 g	2026-11-27 18:32:21.392	\N
b946dd6d-e76f-4b8b-84b1-4ef6dd846a5e	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	safed potash applied to chilli (tomato chilli)	176.64	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1920 g per acre × 2 acres = 3840 g	2026-11-27 18:32:22.981	\N
aa18b2fc-0d1c-4426-91f3-0d58fd3448a9	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	12.61.00 applied to chilli (tomato chilli)	249.48	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 630 g per acre × 2 acres = 1260 g	2026-11-27 18:32:24.105	\N
f3cf8df6-d539-4849-ac0c-7a94a4ed82ca	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	CN applied to chilli (tomato chilli)	174.5151670951157	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:32:25.231	\N
15b8f650-0a7a-4eb6-8b9d-f8051603ed34	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	boron applied to chilli (tomato chilli)	16	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 20 g per acre × 2 acres = 40 g	2026-11-27 18:32:26.364	\N
45ceac67-591d-47b1-8d87-b0d88d8f854f	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	summit applied to chilli (tomato chilli)	80	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 50 g per acre × 2 acres = 100 g	2026-11-27 18:32:27.488	\N
6fa6905a-c0ca-4e12-b0f0-bd360cbf3949	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	MGso4 applied to chilli (tomato chilli)	82.41951219512195	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:32:28.946	\N
207a14f8-ff1a-4edb-9a79-e6490c552a48	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 18:08:48.384	\N
da6ab25f-7cbe-44de-a9e5-d2603a36da8c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 18:08:48.67	\N
43358a28-8d34-4da0-a14e-338d215be4a1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 18:08:48.953	\N
da271642-78e9-4cd7-9ea4-5c39bc5d4049	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-28 18:08:49.236	\N
202a2614-0575-4ab1-b105-bfef2a44149a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 18:08:49.521	\N
5fc9dad3-228c-462b-bb12-e82b04c4a21e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: roshni (PRESENT)	400	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker f07a33be-4a12-4811-ae83-2ec2a8ec2a30	2026-11-28 18:08:49.808	\N
40f5c1f1-94d0-452a-a268-0393e8f00f08	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 18:08:50.1	\N
6500947b-1e5b-405e-a58f-dece9b9dc53e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 18:08:50.388	\N
8d6c4100-a526-4d67-83e7-f3389f6aecda	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-28 18:12:06.603	\N
ba86dac1-e81b-448c-8c0f-fc2c4a57abac	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	Urea applied to chilli (tomato chilli)	14.27555555555555	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1168 g per acre × 2 acres = 2336 g	2026-11-27 18:46:12.708	\N
5eab5d41-0b5a-443c-bba7-0350a2b6fc71	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	safed potash applied to chilli (tomato chilli)	176.64	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1920 g per acre × 2 acres = 3840 g	2026-11-27 18:46:13.987	\N
f3769701-4591-4864-b168-b8ce07697a17	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	12.61.00 applied to chilli (tomato chilli)	249.48	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 630 g per acre × 2 acres = 1260 g	2026-11-27 18:46:15.465	\N
22cfb27c-5cdc-4a28-84ba-e7555b6dc379	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	CN applied to chilli (tomato chilli)	174.5151670951157	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:46:16.6	\N
519f0ebd-5828-48ec-ac4f-b87c2ac92b24	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	boron applied to chilli (tomato chilli)	16	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 20 g per acre × 2 acres = 40 g	2026-11-27 18:46:17.724	\N
469ce732-1094-401e-b45d-2eccbe28ad0a	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	summit applied to chilli (tomato chilli)	80	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 50 g per acre × 2 acres = 100 g	2026-11-27 18:46:18.857	\N
71e928a2-b99d-4fe8-a693-233a51047d87	352e766e-dc87-4617-ada3-3f8b0b02e40e	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	2664a83e-0316-4fa8-82c7-5dcba3c56687	FERTILIZERS	MGso4 applied to chilli (tomato chilli)	82.41951219512195	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:46:19.98	\N
5c41aa13-5d9e-448e-b2ae-07d4b03e53b8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-10-25 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:49:28.552	\N
58dbfd90-31bb-419b-a802-d2ba8e3dfcec	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-10-25 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:49:29.824	\N
cf9f9ffd-9388-4ea9-9f0a-16b913c65904	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-10-25 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:49:30.946	\N
ffa633f5-bddb-42db-9dd3-93b094f565b6	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-10-25 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:49:32.069	\N
1fbd27c1-c016-4768-81b3-53bf0e49da8b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-10-25 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:49:33.195	\N
f1ffb04a-02bb-4f41-99c9-fbcebdbfe7ce	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-10-26 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:53:17.542	\N
7ff290fa-6350-4c33-913c-aa7219118945	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-10-26 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:53:18.819	\N
f98ab1fa-25d7-4c5b-981e-c363fbc759b2	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-10-26 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:53:19.962	\N
ded60109-729a-48f8-9df6-9b060cfa83f4	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-10-26 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:53:21.095	\N
2c496305-9a0e-4021-9a0e-b4efce9ed88f	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-10-26 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:53:22.233	\N
3d9c5179-a7d0-42f0-af2c-c2dc02145097	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-10-27 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:53:42.719	\N
a471ac6e-eea1-4ae4-88a5-f5425920f1ec	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-10-27 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:53:44.001	\N
0e380b48-0f95-45af-a2ef-a7a447869adf	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-10-27 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:53:45.129	\N
6f2531dc-338e-41eb-8148-cc2252a02570	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-10-27 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:53:46.256	\N
ce83cab0-f9e2-40cc-962d-4a17b6748bfb	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-10-27 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:53:47.381	\N
9682bd66-ccf4-499e-9891-b863861928e8	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-10-28 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:54:20.489	\N
8aef5fca-d4ca-4110-a831-965e4bc58faf	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-10-28 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:54:24.584	\N
d844f317-9525-468a-8efa-ade3c4049360	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-10-28 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:54:25.723	\N
0bb0f04a-f0de-4bf2-a4fc-56ce2ef01127	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-10-28 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:54:27.205	\N
012bedfa-6e7d-4247-a1b6-04e681e3fdf1	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-10-28 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:54:28.334	\N
764ee336-2d6c-42fd-82d5-581cc0cd26e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-10-30 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:55:02.036	\N
ce88230b-8c7b-4ac0-b90e-60b64df61433	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-10-30 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:55:03.339	\N
dbc3bbb2-b8cd-42ce-83cb-1e4ae4ad414d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-10-30 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:55:04.501	\N
8985cb34-bb81-4f38-b701-a3b7c26db284	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-10-30 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:55:05.663	\N
d07a627b-b97d-4a71-b858-12cbf436dcea	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-10-30 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:55:06.823	\N
d21095b1-0de9-48f2-96c3-eb7ceed86726	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-11-05 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:55:27.446	\N
7c8eadb4-8a90-40f0-9a33-347306f22cb2	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-11-05 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:55:28.688	\N
5eb1dd27-524a-4e5c-b593-77e9c9ef8f82	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-11-05 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:55:29.803	\N
e98cd564-1b77-4f98-a1e5-5a56c2e5cf3a	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-11-05 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:55:30.908	\N
a108f7f5-3696-450d-a4e4-c52dd2c6d74d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-11-05 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:55:32.027	\N
25c79068-51b5-4d15-be5f-25ebc0deb412	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-11-07 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:55:52.709	\N
3641d0f6-067c-48a8-8c48-4034a65ad799	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 18:12:07.235	\N
c29ca457-4b76-4751-a17e-5ab09964f5a1	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-11-07 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:55:53.983	\N
77edca72-0f4c-4693-9592-70de01d05d80	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-11-07 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:55:55.119	\N
ef070b10-6acd-4949-ab8c-d2969a0620e1	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-11-07 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:55:56.254	\N
7f3dde51-ee2c-48ca-8995-287cb5633e92	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-11-07 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:55:57.388	\N
4087ff56-49e8-49fe-beff-6debc03d492a	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (after 1st harvesting)	198	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:59:30.044	\N
c1ab5358-982d-4a20-bac0-e089a6fdab2b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (after 1st harvesting)	35.88	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g per acre × 1 acres = 780 g	2026-11-27 19:59:31.188	\N
7306456c-49da-441c-b24a-faf8dfc8027d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (after 1st harvesting)	269.0442159383034	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g per acre × 1 acres = 3700 g	2026-11-27 19:59:32.33	\N
ff7a7569-aaf6-44ee-bfe4-067283124505	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (after 1st harvesting)	198	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:59:33.471	\N
0a9f4c56-065c-4f24-9130-e953b2e32a00	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (after 1st harvesting)	40	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g per acre × 1 acres = 50 g	2026-11-27 19:59:34.612	\N
0242e08c-2b10-4818-849a-8b48f3e8c470	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (after 1st harvesting)	12	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g per acre × 1 acres = 30 g	2026-11-27 19:59:35.746	\N
f8405638-4cc1-40fa-b424-99d0a652701e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (after 1st harvesting)	396	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg per acre × 1 acres = 2 kg	2026-11-27 19:59:36.881	\N
13a506f4-4b1f-4070-a949-3ed1f733372b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (after 1st harvesting)	103.0243902439024	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg per acre × 1 acres = 3 kg	2026-11-27 19:59:38.019	\N
68bc1e5c-e3ee-4e2a-a8c0-d4b83ecfca80	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (after 1st harvesting)	36	2026-11-25 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg per acre × 1 acres = 1.5 kg	2026-11-27 19:59:39.156	\N
86446c99-6252-4083-aec1-932e30496425	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	Urea applied to Cucumber (kheera)	15.27777777777778	2026-11-06 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 2.5 kg per acre × 1 acres = 2.5 kg	2026-11-27 19:56:20.397	\N
2c41d15c-454c-41ec-b511-732ac355eeab	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (kheera)	154.1	2026-11-06 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 3.35 kg per acre × 1 acres = 3.35 kg	2026-11-27 19:56:21.862	\N
73221943-0c85-41de-9ed5-fe59ad5b3c4b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (kheera)	188.1	2026-11-06 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 950 g per acre × 1 acres = 950 g	2026-11-27 19:56:22.993	\N
e870f41c-fa1c-4eb0-bfb7-e4c397c56143	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (kheera)	17.17073170731707	2026-11-06 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 500 g per acre × 1 acres = 500 g	2026-11-27 19:56:24.124	\N
518c5e49-ca6a-4bf4-aaf9-8e8050ce122d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (kheera)	48	2026-11-06 00:00:00	PAID	CASH	\N	Fertilizer combination: kheera; 60 g per acre × 1 acres = 60 g	2026-11-27 19:56:25.252	\N
13667bd4-8913-423b-9eb3-7a0e65ea7cad	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (after 1st harvesting)	198	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:57:50.995	\N
3c798645-e659-4c94-b566-ecfbab4a9611	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (after 1st harvesting)	35.88	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g per acre × 1 acres = 780 g	2026-11-27 19:57:52.232	\N
1d43ef5c-2ffd-4461-ad97-31bfd8dbbb7b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (after 1st harvesting)	269.0442159383034	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g per acre × 1 acres = 3700 g	2026-11-27 19:57:53.331	\N
f84b5201-8402-4c1e-8f4a-9389f2e9d3b3	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (after 1st harvesting)	198	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:57:54.423	\N
6d28485d-6e3b-45a2-9a5d-5b73c2951bab	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (after 1st harvesting)	40	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g per acre × 1 acres = 50 g	2026-11-27 19:57:55.519	\N
1c71849b-d460-4ac2-a705-1af11b2b162b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (after 1st harvesting)	12	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g per acre × 1 acres = 30 g	2026-11-27 19:57:56.617	\N
36333e01-0a0e-41e3-b9b7-3cfc58926606	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (after 1st harvesting)	396	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg per acre × 1 acres = 2 kg	2026-11-27 19:57:58.055	\N
09013b96-53cf-47db-9d02-8223b765e512	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (after 1st harvesting)	103.0243902439024	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg per acre × 1 acres = 3 kg	2026-11-27 19:57:59.153	\N
c4fc92df-c69e-4f2f-9a99-fc14648cfac7	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (after 1st harvesting)	36	2026-11-22 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg per acre × 1 acres = 1.5 kg	2026-11-27 19:58:00.252	\N
9caf5762-2a42-4641-9b9b-a4f1475b30cc	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (after 1st harvesting)	198	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:58:14.077	\N
559fa466-f0a8-4663-a173-55127775764e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (after 1st harvesting)	35.88	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g per acre × 1 acres = 780 g	2026-11-27 19:58:15.196	\N
fec6e36d-d89c-486e-9230-dc05ba164ae0	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (after 1st harvesting)	269.0442159383034	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g per acre × 1 acres = 3700 g	2026-11-27 19:58:16.317	\N
11ad761e-628e-4fdc-9866-c48e48448bad	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (after 1st harvesting)	198	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:58:17.427	\N
a7953ed7-1f0d-46c4-93ec-5c1867071acc	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (after 1st harvesting)	40	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g per acre × 1 acres = 50 g	2026-11-27 19:58:18.538	\N
45447110-91fa-4aac-a2be-be0de8637639	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (after 1st harvesting)	12	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g per acre × 1 acres = 30 g	2026-11-27 19:58:19.658	\N
14d943be-5026-44cf-b5a2-cfd8c19a275b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (after 1st harvesting)	396	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg per acre × 1 acres = 2 kg	2026-11-27 19:58:20.778	\N
833efbf7-c18f-4c26-9239-cf0224be1285	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (after 1st harvesting)	103.0243902439024	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg per acre × 1 acres = 3 kg	2026-11-27 19:58:21.897	\N
446ac987-330f-4cc6-8660-3bbc9aceb16d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (after 1st harvesting)	36	2026-11-23 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg per acre × 1 acres = 1.5 kg	2026-11-27 19:58:23.019	\N
ce2aa2d4-50c2-400e-b538-fbc7ae14d6dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (after 1st harvesting)	198	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:59:07.003	\N
17d5a988-1563-4cb8-bfbc-3c6aede5f703	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (after 1st harvesting)	35.88	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g per acre × 1 acres = 780 g	2026-11-27 19:59:08.177	\N
cb9c608e-d4fb-4a51-b527-eb1fec811079	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (after 1st harvesting)	269.0442159383034	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g per acre × 1 acres = 3700 g	2026-11-27 19:59:09.352	\N
ab711514-1a21-4d5b-92f3-de91cce9a43e	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (after 1st harvesting)	198	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 19:59:10.525	\N
c5fb029b-86ef-4cbf-92b6-828c6199b592	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (after 1st harvesting)	40	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g per acre × 1 acres = 50 g	2026-11-27 19:59:11.701	\N
2df6cdbf-e85c-42ec-b4a6-506bfc03c29f	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (after 1st harvesting)	12	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g per acre × 1 acres = 30 g	2026-11-27 19:59:12.867	\N
eac3de08-01b3-4731-9b69-0d9c1da92a01	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (after 1st harvesting)	396	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg per acre × 1 acres = 2 kg	2026-11-27 19:59:14.036	\N
d3bb3787-8490-488b-acb4-ac26624c0f8a	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (after 1st harvesting)	103.0243902439024	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg per acre × 1 acres = 3 kg	2026-11-27 19:59:15.209	\N
b5b88459-d8fb-496f-a524-2b71d30da89b	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (after 1st harvesting)	36	2026-11-24 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg per acre × 1 acres = 1.5 kg	2026-11-27 19:59:16.382	\N
7cc60107-7743-44e8-b6b2-c0f088039286	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	12.61.00 applied to Cucumber (after 1st harvesting)	198	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 20:00:03.227	\N
26ec3cf7-79dd-4321-a823-8bb40c8b1928	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	safed potash applied to Cucumber (after 1st harvesting)	35.88	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 780 g per acre × 1 acres = 780 g	2026-11-27 20:00:04.511	\N
caa8825d-2e11-46ef-93a9-ee831164f543	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	CN applied to Cucumber (after 1st harvesting)	269.0442159383034	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3700 g per acre × 1 acres = 3700 g	2026-11-27 20:00:09.862	\N
253dd726-8641-4209-a265-3cfc76982225	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	13.00.45 applied to Cucumber (after 1st harvesting)	198	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1 kg per acre × 1 acres = 1 kg	2026-11-27 20:00:11.001	\N
65bc9735-f9d0-4882-afb7-2348bafde6ca	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	summit applied to Cucumber (after 1st harvesting)	40	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 50 g per acre × 1 acres = 50 g	2026-11-27 20:00:12.147	\N
e9936d60-0e19-44b3-ae04-4bd395627d5d	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	boron applied to Cucumber (after 1st harvesting)	12	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 30 g per acre × 1 acres = 30 g	2026-11-27 20:00:13.292	\N
8a7cda77-4d11-4a47-b870-4f507ef0fe29	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	00.00.50 applied to Cucumber (after 1st harvesting)	396	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 2 kg per acre × 1 acres = 2 kg	2026-11-27 20:00:14.436	\N
8a72ea4b-aca9-4f3a-8f1c-8a7e6f1ba82a	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	MGso4 applied to Cucumber (after 1st harvesting)	103.0243902439024	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 3 kg per acre × 1 acres = 3 kg	2026-11-27 20:00:15.572	\N
0397e300-a8b3-4046-901d-d265d225db11	352e766e-dc87-4617-ada3-3f8b0b02e40e	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9d05f141-ae40-4b8d-b285-a2c379e531ad	FERTILIZERS	amonium sulphate applied to Cucumber (after 1st harvesting)	36	2026-11-26 00:00:00	PAID	CASH	\N	Fertilizer combination: after 1st harvesting; 1.5 kg per acre × 1 acres = 1.5 kg	2026-11-27 20:00:16.713	\N
7605cfb4-eb9b-49d1-b16f-2f75e1765f95	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 18:06:21.422	\N
664e7131-485d-4443-ae12-a925878ace27	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-28 18:06:21.863	\N
6bc2bc74-c46d-4e21-bed3-3343e47a1686	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 18:06:22.153	\N
7d2306a4-23ae-4782-859d-0feefb5e9fea	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-25 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 18:06:22.447	\N
d0ce358e-db27-4635-b563-3ece120b7118	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 18:08:47.029	\N
afd1042d-85ad-4ef0-b875-a6c72a752d26	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 18:08:47.314	\N
a83f7131-ef9d-49a7-89cb-de6737ce7c5f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-11-26 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 18:08:47.737	\N
7531583d-3f91-4d6b-906b-e2613da5e54c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 18:12:09.836	\N
6ebaef9a-7deb-4ed1-8384-e930434bce99	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-27 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 18:12:10.124	\N
e9c6867b-e604-45fa-9eca-7d05b1f13b16	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: Betli (PRESENT)	400	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker ac0b0334-d935-481d-a549-707fc4e88e42	2026-11-28 18:14:10.862	\N
ba40c02a-d9db-40cf-9d97-a6247c7162d2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 18:14:11.923	\N
23439f8f-60eb-43e9-b8ea-fe3bb0865898	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 18:14:12.206	\N
3f7d1da2-3b97-427e-a77c-3e6f702e6fc5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 18:14:12.49	\N
37fc0b9d-dbac-46e1-b785-7ef63fc1fb3f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 18:14:12.775	\N
a9f19340-57e9-42da-a69e-faaa4582477d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: maya (PRESENT)	400	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 72b295db-efbd-431a-92c2-563bf30037df	2026-11-28 18:14:13.058	\N
74b9376e-08e4-4188-afbb-c6b767fbf221	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rachna (PRESENT)	400	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d75c462-111f-4339-b349-5770636ed76f	2026-11-28 18:14:13.346	\N
1b15283d-59d0-48c8-931b-90bf8fe793fe	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 18:14:13.632	\N
80974aa8-4d0b-4421-a5e4-cbd0f1d1ad06	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 18:14:13.919	\N
e95bb5a7-1225-4572-974f-089ef9468e7f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-11-28 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 18:14:14.206	\N
bcc408c1-f8ac-42e9-91e8-a595b3b6fe53	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
7904ddae-3fd0-41df-bef2-3a4dff59a202	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
87f9df44-4970-43f1-ae7a-7a4fecceec0b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
3fa16474-3590-4b63-9c90-f3c1387d3b22	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
d7d9aa2e-cfd6-4798-af21-af2cc19ade81	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
9af2c1c2-15ea-465d-b71a-e6eceb7d9c81	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
ba8f874a-dc9a-4f77-b670-b4beb69b77b3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
bc90968e-63dd-43e2-aaa2-aeec0b5a464b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
5457b523-e48d-49da-be0b-2043c2ebee5a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
01ba00ea-855a-41ce-949d-4ccddb051715	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
35d0b63f-4c4d-4775-94c4-50ba3387e6d5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
c9284da9-728b-4d57-a62e-a39c47feea60	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
2abc1b4b-d6e0-4fe6-8c01-b06d164a985f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	129.0322580645161	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
5f6f7e70-835b-4e48-bbbd-e95b154d9612	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
6d043e36-3a6a-4a07-8f63-44a2ad6c6785	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
12fc7166-399e-4219-8183-86c3abe438cb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
1ead5737-943d-42ee-93b0-c8f3bfb05da0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	129.0322580645161	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
ee1d5eab-5fe3-48b1-86f7-2c9b63551d0c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
9db2cf81-512f-4c5c-8701-55ef409b7546	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
65690c91-cd1d-4410-83fc-5fba5a330f54	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
0f6d6b78-77ce-475b-94a1-5712cc61cf9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
dd3756e9-4413-4a9e-806a-ce41d389e167	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
10591e82-d78f-4070-b985-7b671414ccd0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
6368781a-88eb-46a3-8ebd-ec2a187adedb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
7082b0ac-c2eb-4291-a47f-db9559d1b6d9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
b50e0cc3-c556-416a-8fe9-862bb9ec7205	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
dfd7cfed-a02c-422a-8b8b-464b6695533a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
57e1c6fe-7a5f-4606-a888-c7ad0fe50bf9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	258.0645161290323	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:01:07.428	\N
2ec3925a-309b-401b-ae6d-e13bbdbea322	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
5a25e608-8e15-426b-8fca-9925edab7ee5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
53929ca9-e467-440b-8ae9-92fb97e49504	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
cafcc4b6-dea2-4fd1-a5ba-0ac6a61eacea	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
b9b53f06-4b85-4b72-beae-cf8953d29135	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
0be0e035-cf81-427a-a20f-674b44a2e3ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
ccd7104c-4620-4f2b-a9c7-c76bca6cc60d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
d8c78031-c585-4508-9737-33c548f7f946	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
46252916-60d3-4cb4-ac71-eb02956bbec7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
562bc573-d0e4-45fa-80c0-fa0017abe5c4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
ddd84791-ee3a-4494-a841-250797b36917	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
2824127f-417b-4bdd-aa23-7efa7e6b5b42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
46e51f02-53ef-4695-9422-ce76f784b92b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
2e781e14-96a5-45d8-abea-b474bd70aeab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
988c222a-1a56-4b15-a572-b17c94a33d13	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
039ae840-c25c-43cf-a2fd-57cf69cfdcbf	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
df35806a-3890-47f0-a7b6-c5dfeb152fbc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
aab9bd0e-80e4-43c9-9eb3-91bc65cd00db	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
720ccb8e-ef7e-4c8f-9a12-46de964cea00	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (HALF DAY)	129.0322580645161	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
3003d930-6fcd-44b9-840b-2832d1a4d15f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
972a7d65-dd19-4606-b5f6-e5ebc22ba8bb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
1a1cae31-69d9-4440-b3b6-2404fe2d5c63	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
332deea4-ab0a-48f4-9d08-f870b5f87f87	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
12a626a4-7457-4f5a-8ce7-0643069b20f5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
b95281c2-c914-47c9-9e44-7180bec253d3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
d9151666-3eed-4ea4-80f1-015433b1d488	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
4138e3dd-8ba5-4aa7-943e-186ad250413c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
21a4c689-7664-4013-910a-b9ae66405e3c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
e1c8c69c-9211-4931-91f3-fafdb571626b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
98958157-8c9c-4ffc-94c9-197d65795c12	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	258.0645161290323	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:01:07.428	\N
62155c07-9b72-424c-8b7d-933e613563f2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
a1e51d4a-8a8d-4946-91fd-d68724893eb5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
59b2fdcb-a49a-4fe1-acae-719d32c16f0a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
b08dbb47-7206-45a8-b36b-92c579f092b5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
b7defaa8-22a1-45a3-8fba-5879a666c8ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
34015895-7eb1-4bd9-b488-661bf6dc9b81	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
62350b67-419b-42ff-8d61-37aa2c9e80ec	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
114df336-8cf2-4169-a81c-8b9ef131cf73	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
475b5262-4dfa-4de6-a59d-fb8e5b9be753	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
ee3ef2b8-51de-4720-a61a-baa112881c17	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
5cd41399-1e51-490b-b152-ebe27e272c47	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
6e58bbab-c8dc-4b88-8ec9-8e26debc2fa2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
bbbac284-9651-4b1e-ac81-fecbabd7aeda	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (HALF DAY)	129.0322580645161	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
a993d38c-9ed0-4d02-a3a5-4d0058bf4236	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
641021b9-0a36-488c-b364-fb8b9f4e7f6f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
1e584808-0d8d-4730-bb3b-ccd2eafd33c4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
008110cb-89f5-498e-aff2-33d07a750e09	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
b7c9c914-f7e2-4f0f-b093-251da0405854	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
b4998855-04fa-41ca-ac7b-e23d7d1af771	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (HALF DAY)	129.0322580645161	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
82c3d979-3e59-430e-b749-30efb2ce9467	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
ac6f8b3f-292c-4f60-bbee-bed54135ba4c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
c4503c72-d210-4d92-b821-3ac5f5a09e41	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
b0f817cd-e58e-4d12-bf53-9d713aadde1d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	258.0645161290323	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
4e0cb870-53ed-40e0-ae2b-516ce503b6ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (HALF DAY)	129.0322580645161	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:01:07.428	\N
5406469a-bdb1-4eec-a300-8dc324c3e3cd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
daeb2ea8-6d62-4d6e-a4e5-7824bfcf5516	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
34d0ae80-b404-46a2-a574-b429f7410754	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
d3141506-5b4e-4f1b-b38b-b2114f8f186a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
f49fedb1-241c-4653-a534-dc259e30afde	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
83025a03-4a09-4614-aef1-8c205e7a0e6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
ad01b35d-ec0d-4160-b2be-011de1e668d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
f7e1eb31-1098-4895-8c90-75fff9c1ac52	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
68ba02f3-f468-49d5-9bcb-b8a4bba9db3b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
7c0aa232-6a47-4927-bc1a-233f2cdf6888	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
dcff87f8-66a3-49e7-bf6f-dd8966257133	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
7792b0a1-4216-416f-9b11-bf6458cd51e8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
a7033783-ccf8-4fba-a53d-8e71f8e0e7c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
8ab0ac73-4acf-42bc-bdac-5f6a92e88ed1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
f466c3f2-3e70-4c9a-947d-beec099e94f0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
da7f1388-6023-426e-b6bc-b172fd47f447	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
01d4cdba-e815-4bdf-bd02-0d0e221fbbdc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
98b407a1-bfb4-4239-bc5b-374b574509c9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (HALF DAY)	129.0322580645161	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
2701ba69-9143-46d8-9367-ba86562da8c8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
3732447c-6f9a-4a3b-a3d4-c0b963673a74	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
c89893fd-f8eb-4a24-9377-0e91ec45290a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
680c5d22-7f3b-44d9-ad10-7797a726da6f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
49f75e47-7262-4148-8666-d7631f24b6ce	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
56bd2ab7-4254-42f6-867d-afddc21c3e73	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
9d752952-10ea-443a-b3c5-dfb5c48b3c56	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
642d83f1-8496-489a-9e8a-019fba12abf0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
291f8f5f-717c-4262-acfb-90e5710a583d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	258.0645161290323	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:01:07.428	\N
3186dcc0-81de-4376-a392-264f488a0745	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
eedd4d21-d6c3-43ae-b055-0a87df587d61	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
2c708c22-cae4-42ff-a57e-b896e23e1054	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
2557d264-c1f4-4eb9-b285-c5ae6637c891	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
8c3c420a-364c-4d3f-bc5c-9e1116089851	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
65e89ab3-7440-42f8-80c5-01b1be340122	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
89766578-68e3-4208-85fe-9b5edf82d405	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
7dc93bc0-8b58-4efd-8e66-8f5ff6c0bb11	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
80692575-573b-467f-978f-09b6766f6c1f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
bfedc557-de43-448b-8488-cd3f1c8bbab2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
271b8fcc-b5ec-4056-8a4e-d46f625b0d74	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	161.2903225806452	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
44cc1036-8f9f-41d7-a94d-b6d882344ad0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	161.2903225806452	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
fd6d9045-5ee2-4aec-9c1b-f2265c2b5730	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
75f5dfce-915d-4530-9f08-d5dd5eb466a7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
4de9b995-5b13-44e4-8d79-02e7e68dd253	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
e70f8952-9c88-4453-a3b7-8b5a6744dd71	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
b3859498-34fa-463c-abfa-f1d22c2c4ea4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	161.2903225806452	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
aac7a16d-0ded-4521-91ee-01d80845430c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-20 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
d65fb0c2-ab8e-44dc-a1e5-1dd2b4c3ff00	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
775845d1-6c08-4822-9d4e-37b60966780a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
d66781cf-d8c6-4341-bcd2-8a27a0ead089	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
2fb85832-09ac-4a25-9c2d-fc9dd744a81c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
a047dbf4-4e64-423b-a296-5d63b8beb99b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
4a0b0f56-83f6-4a43-bbad-80a231baa0b2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
73ed826b-96e9-4e71-b402-e092147a80b4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
ce17b77c-6a2f-4938-bc0e-3f7a26f46b22	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
11f1aa35-ef92-49be-85b4-289af40f8487	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
9ae9e1ab-bf33-4f8e-b54d-5215926858bb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
fa87934d-2745-4aa3-90ab-2d09b0bf5f69	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	322.5806451612903	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:01:07.428	\N
83aaa0aa-0996-4837-8f1b-1b35e8ece3a1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
b467d319-728c-4e6c-8820-350b3ce2412a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
1ea0a57b-1703-4eb7-a052-ccd150a3bd87	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
43539985-0161-4bee-94fd-abd206555083	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
476d4b83-5a41-434f-af36-34f9f8c3e7b8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
12a030cf-30f1-4561-ba7b-9cd9739a5f6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
48987018-5567-4e63-9b79-b1510c890769	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
692d2b38-10c5-4045-9806-1701a6f724c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
43bad305-469b-4261-9ef1-f90401ebec5f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (HALF DAY)	145.1612903225806	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
da7e9614-bca1-4f69-a285-af6323a6a841	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
83050312-b153-46b4-ab3c-5c9081369f47	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
153e8c72-a1f2-483a-b07a-ed45ff626b8e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
562cce16-116c-4cca-9c95-9669d2a2a9b7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	290.3225806451613	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
37014254-ede7-4b7d-b180-03da9705069e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (HALF DAY)	145.1612903225806	2026-10-30 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:01:07.428	\N
3f2ec924-d0f4-49cf-8ddf-315f33c2ebc4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
9af4bc61-9d36-4b98-9dfa-82e42dc9a60f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
d282a88a-9887-49d2-93d0-46bdec1bba9d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
914dca53-d127-4783-bbe5-4f875779e2e7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
9a513d00-81b9-4751-8591-3402d77a0f5d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
ef3a08a2-11b7-4a68-afd4-33325fee4ada	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
7a2153e0-75b6-4dd0-aafa-02253e04859e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
a251e942-32e6-49b0-8619-eee2b3c7064b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
31c8c1ca-4ad5-40e7-9446-85a0142ab536	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
b6729fe8-dbde-4b76-af40-6fcb94262e27	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
ca45d759-bc0d-4ad8-9c44-412b3f6140e3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
f0114986-61e9-49f3-8c89-8f83dbca5e74	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
e1035b2f-7c27-4ffc-9adc-ac3b09b64a52	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
c7249ddd-5bf7-47f3-b0bf-e12e2120c0e6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
2dac4540-a669-465b-95fa-22635aa68b9f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
c1bb0adc-8be0-4ea2-b20f-b7e20c9de0dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
269759ca-4799-4758-a2b4-d22c6160e3ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
9e1cbed2-b0f1-44e2-a234-1794ca54a2bd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (HALF DAY)	145.1612903225806	2026-10-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
3d2cb690-511c-4925-9123-988b6dacdb60	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
34587749-d43d-4e8e-a205-c084f0146642	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
7458ad32-cbc9-4809-9c96-fd977ff900b5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
01003723-886a-44c1-978a-ed8d0c247fee	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
42f9825f-fa05-4e9a-9302-726275b9ac32	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	290.3225806451613	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:01:07.428	\N
5b90b54a-6f09-4512-81fb-3cde077b3209	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
2ad31f2b-0084-430d-9ab5-bd9fb6e685e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-02 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
000cd1bb-a66a-472b-a5f6-d2123ccef654	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-10-03 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
18aceb5a-0c0e-4c9e-b22c-0335939f28be	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
41aa7bfa-1adb-4cb1-b8ff-ff6444629d83	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
602b7dc1-b316-451a-8547-f77df8728beb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
55716eb2-88b6-4c59-b9e6-1a1cf94fc3c3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
f2216119-b1a0-402b-8662-590076d53e48	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
59204956-7a27-4547-968a-9f8593c2d049	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
7ad4c22a-4c6e-48fb-9747-8d8c6a662e12	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-10 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
83d5d238-6cf2-42ae-92be-b03ce9456bea	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
7557bcf7-8cd6-4849-a614-76e817dd730e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-10-12 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
5aef89d6-0412-40af-ac8c-ff1f96749a12	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
9e6e047a-eeba-496b-8d8b-3e335405e801	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-22 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
3dfb9cdc-8c5f-40c3-b44c-134624aef4f6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-23 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
df03814d-ab73-443d-b0b7-0ab5faba2883	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-24 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
f7ec0d98-7cd4-4ea2-9429-7a6cf4b6e59c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-25 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
af612adb-ea43-4123-906f-7558befd8b5b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-26 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
66cdcc91-90d9-4e2d-9105-5d0b3e5263ac	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-27 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
bd989288-4444-4797-8362-2fb5e3de4525	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-28 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
93a37586-9232-41d2-9c09-7b366d6d8e6e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-10-29 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
ca4e0075-97f0-465c-85bf-c3dcf0cab07c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-10-31 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:01:07.428	\N
cda5fe6b-c35e-415b-bc4d-5b6e9b548461	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:14:11.091	\N
f065f602-3c8f-4cea-86e9-07e826df6464	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-04 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:14:23.224	\N
8e75d8ab-4d53-4a66-9e39-4481ed81761a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:14:32.345	\N
2bd8e8a7-a9c7-4291-878b-3c968d6c1ec2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:14:42.226	\N
de74cc71-7f2f-4a57-95ae-ee15052810a8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (HALF DAY)	200	2026-10-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:14:52.758	\N
97fdb4cd-e42f-4b11-bcdf-5d254109d25c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:15:01.892	\N
9aa0dc67-54ad-4102-969a-74544c07b55e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:15:14.077	\N
d19e476c-32dc-43b1-811c-5dfdd71afee8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (PRESENT)	400	2026-10-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:15:31.039	\N
d18be5a8-91ab-4182-96ba-92f0623d4ef1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kaku (HALF DAY)	200	2026-10-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 868da8e2-a0bb-4252-aeb5-38488f7c958c	2026-11-28 19:15:41.059	\N
56d61be4-91f9-4307-905e-afbecd979b25	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
8edfc9ea-5875-47fd-896c-204b0ec966e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
3bc2530b-1599-4788-9c80-b5329d5bca6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-03 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
302ba8d3-5186-4429-9b15-b704c3e4cdcc	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-05 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
aa531b65-3a5d-4d0f-a873-75eb96b52b49	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-06 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
5ab2ae67-2077-4403-a94d-a049d93aac22	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
4adf753b-e32b-43b1-979c-f4c57e5df4d2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
26b2d2df-288d-4704-9c61-4c9ab2847772	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
28f128dc-4ae5-4e18-b055-368e06a06315	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	133.3333333333333	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
a5c30f8a-539f-4489-a374-d39bddead712	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
36abe6d7-c0f7-4f7d-acae-574e8d523cc2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
adfe34d5-9a13-4e5a-87c2-62ecf99057f4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-14 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
d5259ffd-f7de-4618-85bc-fbbeb0e25b1a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-15 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
d9f3e4ed-ab99-438d-8a19-390a2bfb8ee9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
dc00fd22-1ca9-412f-9377-6aac7d5d31a2	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
0182c97c-ab12-4ab9-8e32-8c55f65fe537	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
87fe8fe7-c2d7-4775-8840-f5e72818d12b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
80f95230-ed0b-4404-bb6e-af6ac8344624	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
0085f0f0-c58c-4ef8-8f1a-9a9c4f1c5746	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
cbe47552-b28e-4b4b-b149-1b3ea70e8f73	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
b7292204-4cad-48c9-b713-1fb0b02cb3a5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
034b4219-7409-4195-af48-663ce909fd2b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
4b42106a-fa91-4f59-8a82-7306ea6c6f35	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (HALF DAY)	133.3333333333333	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
bd3a4356-75ee-44a7-9acd-8fcdc299e26d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
301b78c1-4ea0-425d-9cb5-2485d7652f54	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
498493a1-f163-454a-9978-86daa4a0e346	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
34536815-9b20-4869-b4fc-c51cb17edcaf	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-29 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
3ac1632e-0da5-4331-b89f-0c2e6b8c1be9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kusum bai (PRESENT)	266.6666666666667	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker 2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	2026-11-28 19:21:34.635	\N
5469320f-15d6-4722-bb73-4ac9cf918833	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
e67706af-e787-45d6-b5e1-515b65ccb829	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-02 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
1b4dcaa0-07e6-4064-81e2-fd4186fff2e7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-05 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
c1dfeb98-8f43-4954-b343-7fee80b8b128	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-06 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
3aa49f97-fcdf-4411-bb68-f1243d74a9b6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
e1003404-de00-4f63-b27c-b23b573e0e10	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
22cdc49c-f367-4781-9ff6-8d97859ccef7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
a51a1c8d-fdaf-43f5-9e57-7840d898ef50	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (HALF DAY)	133.3333333333333	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
9fefbb6b-8a38-4958-b8d7-676f651ec38c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
7b443532-8f8d-4db8-aead-d0210d532a63	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
319f5455-0bed-4210-a448-a43b206e615f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-14 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
9ad5a716-64f9-417c-852f-38959af97eb5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-15 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
bb916b1e-302e-43ca-a9d1-1ad4189bcdaa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
2a77fe46-a8fc-4088-a0ff-fed6e71c38e0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
9ee614b2-c2cf-424a-a5de-c3037468e69a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
b6e47baf-9bfb-45bd-b636-64aabebb2b15	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
afab61d6-18b3-4fc7-afb2-0cf200301e74	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
891f7607-d955-40a2-8535-afe1dd798f19	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
54f612fe-4589-4b94-985f-ad3fdd35f7ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
45b5d875-726c-44aa-8b10-c24c7cdef212	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
0f26e884-197e-4d4d-9ff0-4f1216050ba0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
eccfd9fc-c044-439e-89af-ed5576b94df0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (HALF DAY)	133.3333333333333	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
ae48a58e-9465-4633-b035-c920236672dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
3fd295f3-4373-4ca2-8708-47a2048c6573	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
49ca06df-fd4a-477a-9852-5d557ac4df04	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
6cc14a1e-2b16-4656-8881-102d85601553	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-29 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
c2c54ee7-8581-42f7-a4de-f44bc90c0344	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: gayatri bai (PRESENT)	266.6666666666667	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker cc219252-78ef-4efe-ae13-be1d7fd70a9e	2026-11-28 19:21:34.635	\N
f0bbd8c0-ec54-47e4-b438-7dfdec28d4ff	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
ffc8fa79-8301-44f9-a442-3f1a6afd6e4a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-02 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
0bd1c264-5614-4f11-a5b2-a053db91cc2c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-03 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
7e55f6d8-4b8f-4532-b0e3-8fbfd2e595e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-05 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
0805dc91-a328-44b2-bc90-99674ee61144	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-06 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
27475733-f5c3-484b-b831-d026576bd1c9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
e90485d3-6ea4-476f-b6b2-78dc4127d14d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
2392619c-bc72-443a-8238-efd9a30360c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
2e3efbaf-6143-4d93-b63b-82f86e9b1f0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
aa1be860-18aa-4e91-9550-15bdbbd6c719	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
d2800539-21bd-47f8-bb8d-220a4e397c73	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
5aee8f20-2cc8-4ed2-be10-6b02157af45d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
a3d02f42-5416-49f5-a00d-e0bbd920b2f7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
5ae990a9-7861-4cd8-8934-e30bd84cdf93	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
b5eac66a-fb21-4ad2-88fa-c2e7568d9a94	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
08acd12c-f241-4d97-910b-1eefaf5963db	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (HALF DAY)	133.3333333333333	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
65e5d4c8-fae4-43df-9bf2-1b167f2ad3a3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
8f8a41a1-73e5-4217-bf55-7b1b9a9143ad	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
7afb14ad-451f-4fef-9936-9eedfa787522	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
c569d4d2-40dc-4c25-999b-18c799c5d1b8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-29 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
5ca56087-00f7-49c8-94c4-27c97ae8fbaa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: soram bai (PRESENT)	266.6666666666667	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker ef6fc266-1cf2-4715-836c-8866c40982e5	2026-11-28 19:21:34.635	\N
d4efd0b5-8b1c-42c0-9a70-041db90ed116	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
06f1691a-5ac3-4479-9a66-ac6c7ea590c9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
37095bb5-b7e5-42e6-a1c5-37bef72645fe	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
51216f9e-11c0-427b-b988-e0fda14c3af6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
5d633d7e-3ae1-48c2-a071-2d285ba29950	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (HALF DAY)	133.3333333333333	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
dc46dfad-55af-4aa9-926a-39f268214a62	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
1eca6c93-72a0-4bfd-826b-296c58a07364	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-14 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
d7faea7c-bf91-480f-91b0-7de8c488ec80	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
084443f4-3b6d-4bf1-b9e5-952a3f34af0a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
76afa713-8ec5-4280-93e6-7958897867dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
52fdf4dd-660d-44e2-9df5-146273ca8f92	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
e3963659-64fa-494a-a02b-75923f2178b5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
9ff457f1-dd6b-42a6-93e5-c9d1b7e4d0e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
fc443e87-cc26-4db1-94b3-4d6c746a1448	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
5c5d6a2c-7a3a-4c1b-97a0-4a25d10ba102	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
28b50f08-dd31-458e-aa9b-3de8c9b7f091	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
d5dde7a6-6de0-4a73-8e5a-62298231497a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (HALF DAY)	133.3333333333333	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
d648acf2-3081-49a5-bffc-1fead4503b80	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
0cd5e77b-2ce4-440b-9ee6-7694a43ca041	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (PRESENT)	266.6666666666667	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
dad38742-aa58-4d7d-ac95-99ef9db25f52	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: rajmani bai (HALF DAY)	133.3333333333333	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker beb4da3b-66cb-4b11-b195-61a07fc1472c	2026-11-28 19:21:34.635	\N
56265fad-ba14-420d-aa5e-20040fa2e8b9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	166.6666666666667	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
2a7493c1-d4cb-496c-841a-7406bea8ebd8	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-05 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
b6b32d77-2732-47c3-a7a4-bea9bac4f281	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-06 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
9a4274fe-d1aa-4c36-8975-fc4b1f64cd05	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
92890f1e-7b85-4efd-857e-223a80e7a85e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
ce382246-034b-491b-a31d-d9cf13e99a17	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
610d96db-c8ac-4638-9891-3adcdd4252fe	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (HALF DAY)	166.6666666666667	2026-09-10 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
8ad2bdc1-4c9a-4698-9eb4-1ed1a0f5941a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
450aa403-7002-41e3-af66-dd93875b7514	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
5c753a10-92c8-4ca4-b1fe-2256a12fff15	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
6d0b8757-fc78-459a-9fb1-a2b13ae51c4f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-14 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
7cddf7f3-c205-4d31-87e1-b8d486aba9c5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-15 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
2693084a-e368-45cd-a0cf-223290f2bf20	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
caff07d1-453a-4408-81b0-507ae7f5ce7c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
bac50513-c7c3-412d-934f-355796b9cc2a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
4d5cf7d3-290e-4593-972f-1c25a0c4ebff	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
f96b23d2-afb6-49aa-8867-c8095948d48b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
dc39cc62-573f-4f20-8a50-ccf86a646b7d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
f962b160-7014-4ee7-879b-6f5565f47ab5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
7e4dedf7-b624-4231-843d-8c8bdb6607b9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
30ca49ca-52dd-49b0-8a45-cdc9d0a75e17	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
fa290d4a-ccd7-455d-9ac0-5149d3cea675	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
f818ea5c-aa4c-4f9e-b18f-6a04e0e54181	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
25ff813c-bd03-49f1-aed1-52e163798ce5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
17ed68a7-2167-4e56-9b11-64c804affec4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-29 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
539aa3d4-e0f4-4650-84ce-0a9ba6946dba	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: sonu (PRESENT)	333.3333333333333	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker c91d7267-4611-4606-8318-e05f203567d7	2026-11-28 19:21:34.635	\N
3d4c5456-3136-47d9-ba96-74cc62bc09b3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
769423be-96c6-4026-995d-6a5bcac9b2b6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
b3720f98-d076-4674-927b-5a6e7841d07b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
f6768d3f-28dd-4785-a1cb-de66813023fa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
51cd8557-36e3-453d-a684-7f30411b5276	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
becfc446-47ca-4bad-9cdd-33450f7c271e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
a192fb47-a3f7-4275-ae35-571a3d59182b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
7569b64c-f145-44a8-903d-4ea739502f09	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
94fd1e14-3ae4-4d86-bfa6-c6f281121dee	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
3bcb6279-2823-4422-8612-5759260c61b0	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
eef53d27-9582-4a7a-86d6-795eaba5cdfa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (HALF DAY)	150	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
01ea2a32-1d14-48f7-bf7c-9168159f7197	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
3dd5ee4f-28e4-4a21-b562-3bfd0a1f6794	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (HALF DAY)	150	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
96068e39-bfcd-4ad8-853f-81ff5b61d590	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
876c255d-f270-4a6a-ae64-9647f0e34252	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
5ff91532-eae4-4cb1-8902-2495081c74eb	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
6dc74771-eb5f-4e77-b13f-d3ed5ec2103e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi S (PRESENT)	300	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker 6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	2026-11-28 19:21:34.635	\N
9bedb14c-2c5e-40ca-b9fb-9201d197dfb4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-01 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
e30b10f6-4fd9-4bb1-b56d-51cc45678dec	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-02 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
3fc9ae4d-286e-4f05-bd06-399553a87df7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-03 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
8cfc0189-cc31-4e3b-bb47-99c605d75c1a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
990855a1-213e-4f5d-97d5-4ff5715687b3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
459add70-1b00-4d65-9f68-fd1f4553cf5b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
0f16f1f3-1efa-4321-ba22-42f3a3444b18	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
baef5a55-449f-42c6-a1d7-284b2a04cca3	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
5de6ff1a-1453-4f4f-92c5-5fe665ba0b82	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
30587789-1cdb-40aa-b000-599a6883019e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-16 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
3c28d86c-84f8-4d85-a4cf-45246fe8cf7c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-17 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
d59b88f7-453b-4f18-99bd-e263c44f840e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-18 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
bf4b8d8d-6e67-4959-bd9d-765a21911621	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-19 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
f835dd61-a76f-42f0-9615-baf7c81a9918	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
2b566e0e-b9a7-4c83-869c-c7f180e0f320	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
194a3c18-8943-4d3c-99ac-b783b7c2bf89	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
9035d2ec-a95e-454e-a96e-cb521d9fb8c7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
564a4486-e7f5-4085-be4b-fb18a97ee055	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
dc2e3be4-46d8-4cbb-b0af-7dcd84082a7e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (HALF DAY)	150	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
90546270-7e19-4223-96a0-c11d7145f425	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: bhabi R (PRESENT)	300	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker 1d210165-7e88-4add-9401-d6c9c77fb3c1	2026-11-28 19:21:34.635	\N
b2d71a19-4240-4fc5-8d67-800eea81f86c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-03 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
eb14593b-a620-47db-a626-202bcc99e451	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
0e970bcb-7fd6-4910-8502-3fa4cc7c6cf7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
70a30bff-baf9-45c7-a9f1-b7b2364bf9c6	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
f32986a7-9649-484d-9ad4-4f81d5d5d5e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-11 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
ac7f3cc4-e194-47a0-b126-8485d9c733e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-12 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
3a32a048-910e-4dd0-868e-cb9eb032b4fa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-13 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
1b69fcbd-0291-41a7-8c64-4d5d4d464402	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: pappi (PRESENT)	400	2026-09-14 00:00:00	PENDING	CASH	\N	Attendance log for worker ce65aa99-5824-4047-a9ff-1fb1dd36ee65	2026-11-28 19:21:34.635	\N
8b3b4263-6046-4121-8d38-aabe9dad43af	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-28 19:21:34.635	\N
eb56f5bf-4409-476e-93c7-b3d2cbf985a9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: madhu (PRESENT)	400	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker fce9e264-242d-4d6d-86da-4e8a2fb241ed	2026-11-28 19:21:34.635	\N
d027ac8a-b802-4663-8c18-cd1c3dd00c5a	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-20 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
a7d1bff3-4b12-43dd-9efd-638d6120bea9	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-21 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
6676e019-e315-4acd-86a8-e34e348f0acf	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-22 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
b2955f6d-b6f4-446e-878d-99a8ada6121b	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-23 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
79d9f2a0-2d99-4dd8-98ea-e7723bdd9246	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-24 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
24f5f113-fd51-4002-8a8a-957bf09e46aa	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (HALF DAY)	200	2026-09-25 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
3e1ba148-0627-4c19-97c9-5488708cbd91	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-26 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
678c06a0-4368-4d8f-8a9c-dd9c80f0e173	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-27 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
6ebbed78-7170-43fc-bc6a-2b1c369bd946	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-28 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
ecb8436b-815d-4caf-a9a6-ec1ce58783ce	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: golu (PRESENT)	400	2026-09-30 00:00:00	PENDING	CASH	\N	Attendance log for worker f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	2026-11-28 19:21:34.635	\N
a016392a-b9c0-4bdf-921c-6556c3e2b804	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-09-07 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 19:30:08.571	\N
2056419e-5857-49e6-a897-3748f5f138ae	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-09-08 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 19:30:22.755	\N
98f1a867-faac-4213-9503-7128c150c932	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	LABOUR	Labour attendance: kamni (PRESENT)	400	2026-09-09 00:00:00	PENDING	CASH	\N	Attendance log for worker daca4ddd-871e-4279-9628-4068a996dd6c	2026-11-28 19:30:31.82	\N
6daf0e77-821e-448f-a4c8-2911940f0fdb	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	Urea applied to tomato (tomato chilli)	14.27555555555555	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1168 g per acre × 2 acres = 2336 g	2026-11-27 18:32:30.068	\N
541f820a-cea4-42da-9b66-999c128e01d0	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	safed potash applied to tomato (tomato chilli)	176.64	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1920 g per acre × 2 acres = 3840 g	2026-11-27 18:32:31.186	\N
0df31626-f95b-4f4e-a451-9e29ca105263	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	12.61.00 applied to tomato (tomato chilli)	249.48	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 630 g per acre × 2 acres = 1260 g	2026-11-27 18:32:32.296	\N
8eb3aa17-f33f-4abc-8c0a-692ea3506085	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	CN applied to tomato (tomato chilli)	174.5151670951157	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:32:33.416	\N
4e5d598e-e621-4416-a3c3-b9422f43f8fd	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	boron applied to tomato (tomato chilli)	16	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 20 g per acre × 2 acres = 40 g	2026-11-27 18:32:34.525	\N
4cdd15f9-7446-4387-bb5a-9320f12be299	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	summit applied to tomato (tomato chilli)	80	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 50 g per acre × 2 acres = 100 g	2026-11-27 18:32:35.634	\N
733185a7-51fc-4687-ad74-d9d524615e3e	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	MGso4 applied to tomato (tomato chilli)	82.41951219512195	2026-11-28 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:32:36.75	\N
2606f6f4-c322-42c8-a32a-5a9bf094bf39	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	Urea applied to tomato (tomato chilli)	14.27555555555555	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1168 g per acre × 2 acres = 2336 g	2026-11-27 18:46:21.106	\N
0cf0a2b1-8897-4f5e-8b40-6e71c9921996	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	safed potash applied to tomato (tomato chilli)	176.64	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1920 g per acre × 2 acres = 3840 g	2026-11-27 18:46:22.236	\N
f963ba31-29b8-4c8f-830e-741f07b4180f	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	12.61.00 applied to tomato (tomato chilli)	249.48	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 630 g per acre × 2 acres = 1260 g	2026-11-27 18:46:23.356	\N
e0cd6e99-187c-4852-8c1e-3169c9b30d29	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	CN applied to tomato (tomato chilli)	174.5151670951157	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:46:24.485	\N
bb3937d9-5de6-4274-be40-fd28e666b29a	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	boron applied to tomato (tomato chilli)	16	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 20 g per acre × 2 acres = 40 g	2026-11-27 18:46:25.953	\N
3d7400d2-fadc-43dd-b216-8ba5ab16b23a	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	summit applied to tomato (tomato chilli)	80	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 50 g per acre × 2 acres = 100 g	2026-11-27 18:46:27.429	\N
84d64506-f3c9-43f9-bece-205a97e0dbc6	352e766e-dc87-4617-ada3-3f8b0b02e40e	2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	17c4812f-e589-4c72-8bbb-7d98dfc32736	FERTILIZERS	MGso4 applied to tomato (tomato chilli)	82.41951219512195	2026-11-27 00:00:00	PAID	CASH	\N	Fertilizer combination: tomato chilli; 1200 g per acre × 2 acres = 2400 g	2026-11-27 18:46:28.552	\N
\.


--
-- Data for Name: Farm; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Farm" (id, name, location, "totalArea", "ownershipType", "leaseCostPerYear", description, "createdAt", "updatedAt") FROM stdin;
352e766e-dc87-4617-ada3-3f8b0b02e40e	Mayur Farm	Tajpura	12	OWNED	0		2026-11-23 18:53:08.534	2026-11-23 18:53:08.534
\.


--
-- Data for Name: FarmReminder; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."FarmReminder" (id, "farmId", "cropId", "stageNumber", title, category, "dueDate", "isResolved", priority, notes, "createdAt", "updatedAt") FROM stdin;
30cd0f69-75f4-4514-a0c8-eab175f9debb	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	4	Cucumber (खीरा): Drip line pressure & emitter flushing check	DRIP_CHECK	2026-10-01 00:00:00	f	HIGH	Verify discharge rate (LPH), fix any end-cap leaks before laying mulch.	2026-11-23 19:42:36.981	2026-11-23 19:42:36.981
c1baa731-b22a-4069-8ca1-66983ee0c52f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	7	Cucumber (खीरा): Early vegetative fertigation (19:19:19 + Humic)	FERTIGATION	2026-10-10 00:00:00	f	MEDIUM	Apply root booster drenching or drip fertigation for fast establishment.	2026-11-23 19:42:37.262	2026-11-23 19:42:37.262
f10e1b66-2de8-4a1c-910f-6d5198d62bf6	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	7	Cucumber (खीरा): Flowering booster spray (0:52:34 + Micronutrients)	SPRAY	2026-10-20 00:00:00	f	HIGH	Prevent flower drop and enhance fruit set.	2026-11-23 19:42:37.405	2026-11-23 19:42:37.405
b71559e8-f79f-4f16-a2e1-e17520aeb534	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	8	Cucumber (खीरा): Advance labour booking for 1st Harvest / Picking	LABOUR_BOOKING	2026-11-04 00:00:00	f	URGENT	1st harvest starts around 07 Nov 2026. Arrange crates and harvesting workers in advance.	2026-11-23 19:42:37.548	2026-11-23 19:42:37.548
e9c49f3e-73ee-4284-bff1-1ef9225e2d0c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	8	Cucumber (खीरा): 1st Commercial Picking Window Opens (35 Days)	HARVEST_WINDOW	2026-11-07 00:00:00	f	HIGH	Harvest tender, uniform size fruits early morning to get best Mandi price.	2026-11-23 19:42:37.691	2026-11-23 19:42:37.691
7efa52f9-cd0f-459c-ac24-5f00377bc247	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	4	chilli: Drip line pressure & emitter flushing check	DRIP_CHECK	2026-08-25 00:00:00	f	HIGH	Verify discharge rate (LPH), fix any end-cap leaks before laying mulch.	2026-11-23 21:08:19.014	2026-11-23 21:08:19.014
7aa7f3f8-3194-4720-8ca5-c3edb909a780	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	7	chilli: Early vegetative fertigation (19:19:19 + Humic)	FERTIGATION	2026-09-03 00:00:00	f	MEDIUM	Apply root booster drenching or drip fertigation for fast establishment.	2026-11-23 21:08:19.291	2026-11-23 21:08:19.291
4ff211da-e5c9-42ae-971d-7d52e320254b	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	7	chilli: Flowering booster spray (0:52:34 + Micronutrients)	SPRAY	2026-09-13 00:00:00	f	HIGH	Prevent flower drop and enhance fruit set.	2026-11-23 21:08:19.432	2026-11-23 21:08:19.432
c3ed57b9-3d9f-4422-81d9-476bdaa383d2	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	8	chilli: Advance labour booking for 1st Harvest / Picking	LABOUR_BOOKING	2026-09-28 00:00:00	f	URGENT	1st harvest starts around 01 Oct 2026. Arrange crates and harvesting workers in advance.	2026-11-23 21:08:19.572	2026-11-23 21:08:19.572
17d2d9d6-d21b-4e4f-aef9-8c483667e25a	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	8	chilli: 1st Commercial Picking Window Opens (35 Days)	HARVEST_WINDOW	2026-10-01 00:00:00	f	HIGH	Harvest tender, uniform size fruits early morning to get best Mandi price.	2026-11-23 21:08:19.712	2026-11-23 21:08:19.712
88968126-3610-442a-9533-bc7f9666ddee	352e766e-dc87-4617-ada3-3f8b0b02e40e	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	4	Cumcber: Drip line pressure & emitter flushing check	DRIP_CHECK	2026-10-11 00:00:00	f	HIGH	Verify discharge rate (LPH), fix any end-cap leaks before laying mulch.	2026-11-28 20:30:18.955	2026-11-28 20:30:18.955
5fd79ca7-af59-4ce1-94dc-d99c3e71925a	352e766e-dc87-4617-ada3-3f8b0b02e40e	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	7	Cumcber: Early vegetative fertigation (19:19:19 + Humic)	FERTIGATION	2026-10-20 00:00:00	f	MEDIUM	Apply root booster drenching or drip fertigation for fast establishment.	2026-11-28 20:30:19.234	2026-11-28 20:30:19.234
7fcda93a-7e1d-4498-8df4-85964c9a5777	352e766e-dc87-4617-ada3-3f8b0b02e40e	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	7	Cumcber: Flowering booster spray (0:52:34 + Micronutrients)	SPRAY	2026-10-30 00:00:00	f	HIGH	Prevent flower drop and enhance fruit set.	2026-11-28 20:30:19.371	2026-11-28 20:30:19.371
aecb63ed-908f-43ea-b42b-668625ff74ea	352e766e-dc87-4617-ada3-3f8b0b02e40e	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	8	Cumcber: Advance labour booking for 1st Harvest / Picking	LABOUR_BOOKING	2026-11-14 00:00:00	f	URGENT	1st harvest starts around 17 Nov 2026. Arrange crates and harvesting workers in advance.	2026-11-28 20:30:19.505	2026-11-28 20:30:19.505
28786854-f7d6-4c5a-98de-2c4bb14b1139	352e766e-dc87-4617-ada3-3f8b0b02e40e	34aa9d13-dbd6-406b-a74f-d8e8be543a7f	8	Cumcber: 1st Commercial Picking Window Opens (35 Days)	HARVEST_WINDOW	2026-11-17 00:00:00	f	HIGH	Harvest tender, uniform size fruits early morning to get best Mandi price.	2026-11-28 20:30:19.64	2026-11-28 20:30:19.64
b46def40-a8d1-4809-a1dc-5874f695d816	352e766e-dc87-4617-ada3-3f8b0b02e40e	17c4812f-e589-4c72-8bbb-7d98dfc32736	4	tomato: Drip line pressure & emitter flushing check	DRIP_CHECK	2026-11-27 00:00:00	f	HIGH	Verify discharge rate (LPH), fix any end-cap leaks before laying mulch.	2026-11-28 20:30:47.344	2026-11-28 20:30:47.344
60210cf4-d00e-4fd7-82b5-7899766e740a	352e766e-dc87-4617-ada3-3f8b0b02e40e	17c4812f-e589-4c72-8bbb-7d98dfc32736	7	tomato: Early vegetative fertigation (19:19:19 + Humic)	FERTIGATION	2026-12-06 00:00:00	f	MEDIUM	Apply root booster drenching or drip fertigation for fast establishment.	2026-11-28 20:30:47.481	2026-11-28 20:30:47.481
40b8bf9d-b2ff-48c7-b859-7f8f87974364	352e766e-dc87-4617-ada3-3f8b0b02e40e	17c4812f-e589-4c72-8bbb-7d98dfc32736	7	tomato: Flowering booster spray (0:52:34 + Micronutrients)	SPRAY	2026-12-16 00:00:00	f	HIGH	Prevent flower drop and enhance fruit set.	2026-11-28 20:30:47.621	2026-11-28 20:30:47.621
db8c394d-81d3-46cc-a7ba-59473998f8a2	352e766e-dc87-4617-ada3-3f8b0b02e40e	17c4812f-e589-4c72-8bbb-7d98dfc32736	8	tomato: Advance labour booking for 1st Harvest / Picking	LABOUR_BOOKING	2026-12-31 00:00:00	f	URGENT	1st harvest starts around 03 Jan 2027. Arrange crates and harvesting workers in advance.	2026-11-28 20:30:47.761	2026-11-28 20:30:47.761
562cb333-c128-422d-ba2b-901e582474fe	352e766e-dc87-4617-ada3-3f8b0b02e40e	17c4812f-e589-4c72-8bbb-7d98dfc32736	8	tomato: 1st Commercial Picking Window Opens (35 Days)	HARVEST_WINDOW	2027-01-03 00:00:00	f	HIGH	Harvest tender, uniform size fruits early morning to get best Mandi price.	2026-11-28 20:30:47.898	2026-11-28 20:30:47.898
\.


--
-- Data for Name: FertilizerApplication; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."FertilizerApplication" (id, "farmId", "cropId", "fieldId", "inventoryItemId", "applicationDate", quantity, unit, "unitPrice", "totalCost", method, notes, "createdAt") FROM stdin;
493202dc-1b01-4289-a5fa-ae4f53680c27	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-20 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:53:24.301
2a6d13bf-5b09-4862-b1e2-cd7c12b8c24d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-20 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	\N	2026-11-24 16:53:26.221
308dce16-e695-4194-87b1-1631b9d97834	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-20 00:00:00	3700	g	74	273.8	Combination: after 1st harvesting	\N	2026-11-24 16:53:27.394
b2cbdf17-4508-4efa-bdf7-46831877972e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-20 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:53:28.55
9d7fe183-cbfb-42f9-985e-4ec98795e796	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-20 00:00:00	50	g	800	40	Combination: after 1st harvesting	\N	2026-11-24 16:53:29.739
fe9133b3-c198-4394-be11-babc6a63ef54	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-20 00:00:00	30	g	400	12	Combination: after 1st harvesting	\N	2026-11-24 16:53:30.915
d678f568-dc49-468b-83f8-62be44bcfbe2	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-20 00:00:00	2	kg	198	396	Combination: after 1st harvesting	\N	2026-11-24 16:53:32.08
66f8d489-1c43-443f-a6e0-fa83acdcad1d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-20 00:00:00	3	kg	38	114	Combination: after 1st harvesting	\N	2026-11-24 16:53:33.256
127c0271-6074-4046-900c-9423bd62ffd9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-20 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	\N	2026-11-24 16:53:34.426
05ecf402-a93d-45c9-89e0-d4ee53f9b9f9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-21 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:53:46.038
ddf49d29-cd23-4d77-adee-44a26704af0c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-21 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	\N	2026-11-24 16:53:48.015
55563c0f-588b-41df-9377-6b5503fbf733	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-21 00:00:00	3700	g	74	273.8	Combination: after 1st harvesting	\N	2026-11-24 16:53:49.231
3c7f7f11-3532-41e5-b8bb-f5d1f44c7508	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-21 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:53:50.443
7dacf775-0a8c-4b01-b58c-199daa8dcc45	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-21 00:00:00	50	g	800	40	Combination: after 1st harvesting	\N	2026-11-24 16:53:51.656
a1356e5a-53ce-4482-aec9-2fd3eafac8af	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-21 00:00:00	30	g	400	12	Combination: after 1st harvesting	\N	2026-11-24 16:53:52.867
8c31beb3-3e31-43f2-8ba4-0aa67bf01523	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-21 00:00:00	2	kg	198	396	Combination: after 1st harvesting	\N	2026-11-24 16:53:54.083
c4881f9b-70a5-4fcb-97b5-5c11ef56b018	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-21 00:00:00	3	kg	38	114	Combination: after 1st harvesting	\N	2026-11-24 16:53:55.299
8d74c822-121e-4a99-a7d2-819a96dc113f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-21 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	\N	2026-11-24 16:53:56.508
21a820f7-5060-45e0-8361-a791133056c0	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-19 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:54:44.798
2010f152-898b-4c21-92cf-2970c8ed1920	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-19 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	\N	2026-11-24 16:54:47.732
6d56c6db-8e10-4dc8-8b95-9745e03621c9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-19 00:00:00	3700	g	74	273.8	Combination: after 1st harvesting	\N	2026-11-24 16:54:48.879
03df3c90-f238-42d8-bd66-bd6d4ab33011	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-19 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-24 16:54:50.046
1c8e9636-2edc-4332-959d-e9ec3aafaf74	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-19 00:00:00	50	g	800	40	Combination: after 1st harvesting	\N	2026-11-24 16:54:51.199
220fe784-c00b-452f-98e8-d9c656e10dd0	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-19 00:00:00	30	g	400	12	Combination: after 1st harvesting	\N	2026-11-24 16:54:52.355
d84d82e3-324e-431c-a22e-f6fedb12f6d8	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-19 00:00:00	2	kg	198	396	Combination: after 1st harvesting	\N	2026-11-24 16:54:53.513
822ee857-2fa2-4f84-b879-7220e4902a3b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-19 00:00:00	3	kg	38	114	Combination: after 1st harvesting	\N	2026-11-24 16:54:54.66
ce8693c0-40d6-44b7-821c-7ba808664978	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-19 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	\N	2026-11-24 16:54:55.816
54344e17-b41d-4389-98b2-b4253c7e2947	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-11-27 00:00:00	2336	g	6.111111111111111	14.27555555555555	Combination: tomato chilli	1168 g per acre × 2 acres	2026-11-27 18:46:11.297
29d37bf2-e915-44d1-9d7b-5ffa4a549b15	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-27 00:00:00	3840	g	46	176.64	Combination: tomato chilli	1920 g per acre × 2 acres	2026-11-27 18:46:13.14
1706a23c-f678-4dce-ac61-f154fb0e4c94	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-27 00:00:00	1260	g	198	249.48	Combination: tomato chilli	630 g per acre × 2 acres	2026-11-27 18:46:14.277
fa718afa-9b59-4192-8dc6-aac4c6ad3d1a	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-27 00:00:00	2400	g	72.71465295629821	174.5151670951157	Combination: tomato chilli	1200 g per acre × 2 acres	2026-11-27 18:46:15.753
014b7f98-b42c-4ea6-8f1a-5b150d1e57dd	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-27 00:00:00	40	g	400	16	Combination: tomato chilli	20 g per acre × 2 acres	2026-11-27 18:46:16.884
dc3269bd-4568-4cf7-b13d-6fa34a20877b	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-27 00:00:00	100	g	800	80	Combination: tomato chilli	50 g per acre × 2 acres	2026-11-27 18:46:18.01
6f3e0548-c81a-49dd-823e-61252ae6c1d4	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-27 00:00:00	2400	g	34.34146341463415	82.41951219512195	Combination: tomato chilli	1200 g per acre × 2 acres	2026-11-27 18:46:19.137
3ee8785e-af7b-4f5c-8405-2a20c0de9036	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-27 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-27 18:17:27.262
2cc8661d-b148-4517-99c6-a22abbc52572	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-27 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	\N	2026-11-27 18:17:29.078
fd74ccae-72e4-4e19-91eb-8ff2a5ce10a2	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-27 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	\N	2026-11-27 18:17:30.196
2983f3ad-6a4e-457d-9986-f0b700420f44	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-27 00:00:00	1	kg	198	198	Combination: after 1st harvesting	\N	2026-11-27 18:17:31.316
d16cc7dd-3c5c-4401-9889-adba170d178f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-27 00:00:00	50	g	800	40	Combination: after 1st harvesting	\N	2026-11-27 18:17:32.446
ff287205-2788-4cd1-bc5f-c232238cd6a6	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-27 00:00:00	30	g	400	12	Combination: after 1st harvesting	\N	2026-11-27 18:17:33.556
23b3491a-9f5c-413f-b7cb-03a50096f126	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-27 00:00:00	2	kg	198	396	Combination: after 1st harvesting	\N	2026-11-27 18:17:34.666
604e8ec6-48ae-4893-8ac5-55675815926e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-27 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	\N	2026-11-27 18:17:35.789
e38148c3-6054-4848-a897-e4e8ba26f5c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-27 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	\N	2026-11-27 18:17:36.916
716f4ed7-15d1-4ab6-a23d-72f303a298f8	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	693041d1-6ae3-4243-bc44-634d864d631f	2026-11-26 18:30:00	50	kg	110	5500	Combination: basel sose	\N	2026-11-26 21:08:23.844
a80237a8-99c2-471a-a03f-913446c70c4c	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	42088fbf-353a-4c96-b36d-309a28f14b4c	2026-11-26 18:30:00	50	kg	40	2000	Combination: basel sose	\N	2026-11-26 21:08:25.649
1082c463-de7d-47de-aa11-0e6dddf76523	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	c8566346-6afb-4e29-9592-276d2a7ae1d6	2026-11-26 18:30:00	60	kg	27.5	1650	Combination: basel sose	\N	2026-11-26 21:08:26.749
85f64a1d-e304-4fd4-8fb5-3d148b78e0b0	352e766e-dc87-4617-ada3-3f8b0b02e40e	2664a83e-0316-4fa8-82c7-5dcba3c56687	60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	b364a11e-2bd3-4acb-b328-9dbf3d82b770	2026-11-26 18:30:00	4	kg	300	1200	Combination: basel sose	\N	2026-11-26 21:08:27.856
32215716-5484-4f99-9f48-9ab89cc80fee	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-10-25 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:49:27.101
c9e51695-acfa-46ee-9a87-75928de1e21f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-10-25 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:49:28.983
94519b6a-c788-4353-97f1-0845dab4f813	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-10-25 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:49:30.107
e0ee6d36-c2a6-4213-aa68-77fed2608a5a	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-10-25 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:49:31.227
2e4dd558-00f6-4cb6-9912-78ff42bc1ef6	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-10-25 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:49:32.351
4494de62-610f-4b55-a85b-6fd8cf960115	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-10-26 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:53:16.118
18678dcc-1356-4753-a18a-88042e9a9910	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-10-26 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:53:17.972
0c70f102-4cfb-4028-b0b1-2656ace121b4	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-10-26 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:53:19.104
d5b6219f-c4e7-4c2f-8afd-97ac89553ce5	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-10-26 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:53:20.246
0dbbaba4-4941-4958-9b68-3ec0d454c444	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-10-26 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:53:21.385
e47555f7-70c0-43eb-8d39-be9770d1d78b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-10-27 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:53:41.258
825cc61f-dca7-4e6e-b020-00afb92f8601	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-10-27 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:53:43.156
38dbf9e1-8ac7-403f-9440-2ebcb2e0775b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-10-27 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:53:44.285
78649f2c-42f4-4903-ba9c-df4b20923fba	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-10-27 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:53:45.409
47b5d557-382f-4fbe-b294-4c37f0682e2e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-10-27 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:53:46.548
235743f5-45c5-45ad-9d15-7c7b4ae31b14	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-10-28 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:54:12.121
07fe3f4b-c2ac-4f3d-a252-6b4e1fab8ed7	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-10-28 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:54:23.73
1c8549b5-92a0-4b66-b74c-e2eddfc20f3c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-10-28 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:54:24.871
f59055fa-33c2-41ff-a486-cba44c150ade	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-10-28 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:54:26.014
a7aebdde-a928-49f6-86a9-d9276add864d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-10-28 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:54:27.488
dd0f3f95-0e50-4455-87cf-f7c8a98d2236	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-10-30 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:55:00.587
5c699802-10e2-4f06-bda7-6da9d581f544	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-10-30 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:55:02.472
9a8f8a64-b944-4597-97d5-8f8a92c51636	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-10-30 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:55:03.63
cb69f10f-01d6-4027-a229-fd4af6f5298a	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-10-30 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:55:04.794
320c4172-2e32-47ef-a5d3-4ff8d7163b2e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-10-30 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:55:05.954
54db1e09-8e0f-409a-a35b-71e642dcabb9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-11-05 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:55:26.025
c268ec0a-ee69-4dc5-8971-d0abd15ebec5	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-05 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:55:27.861
03bfd1c8-8c4f-4b1b-9931-c2449830278c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-05 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:55:28.969
434229da-68e3-4561-b923-e5eaa793cf22	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-05 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:55:30.082
6d04720a-d611-439f-90be-dd3a12e00b66	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-05 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:55:31.19
fe624d99-2b7d-4669-be4e-f92482830bf8	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-11-07 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:55:51.279
fe5e18e3-97fc-4c05-8478-84eef3ebb233	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-07 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:55:53.136
0b11d2d6-2dd0-403e-898f-73e48180feea	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-07 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:55:54.267
c1708c44-e1a1-48de-8f35-100c432a19e8	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-07 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:55:55.406
44e24a80-d3e5-411e-95df-a4b37f033ac9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-07 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:55:56.541
39a16bcb-9440-4b44-baca-bb049cade16a	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-11-06 00:00:00	2.5	kg	6.111111111111111	15.27777777777778	Combination: kheera	2.5 kg per acre × 1 acres	2026-11-27 19:56:19.551
d0fd9151-e63d-40bd-9748-95e78e6a971c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-06 00:00:00	3.35	kg	46	154.1	Combination: kheera	3.35 kg per acre × 1 acres	2026-11-27 19:56:21.021
9739f51c-e49f-4002-80b4-c1a4fcaa2346	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-06 00:00:00	950	g	198	188.1	Combination: kheera	950 g per acre × 1 acres	2026-11-27 19:56:22.147
62369748-05d6-4a58-b4e3-f7ea554daf3c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-06 00:00:00	500	g	34.34146341463415	17.17073170731707	Combination: kheera	500 g per acre × 1 acres	2026-11-27 19:56:23.278
6ae3117b-4464-489d-853b-ea7b15e1cdb1	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-06 00:00:00	60	g	800	48	Combination: kheera	60 g per acre × 1 acres	2026-11-27 19:56:24.409
659f1b8b-c86b-4e06-bdbd-0961391257ee	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-22 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:57:49.631
cf84b15d-7cf6-4ced-b766-a03ed56b7f67	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-22 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	780 g per acre × 1 acres	2026-11-27 19:57:51.411
f8a9824b-8064-4336-a8df-b9ee93eddaf3	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-22 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	3700 g per acre × 1 acres	2026-11-27 19:57:52.509
d055923e-1d61-4e4e-830a-0e43fa07b0f2	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-22 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:57:53.606
015f06f4-8701-482a-9924-229bcc092aee	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-22 00:00:00	50	g	800	40	Combination: after 1st harvesting	50 g per acre × 1 acres	2026-11-27 19:57:54.697
cbf900f7-3805-4fc9-a6f8-3f53fb00d7b0	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-22 00:00:00	30	g	400	12	Combination: after 1st harvesting	30 g per acre × 1 acres	2026-11-27 19:57:55.799
af2fd191-0251-4e08-9b0c-d6d244557c14	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-22 00:00:00	2	kg	198	396	Combination: after 1st harvesting	2 kg per acre × 1 acres	2026-11-27 19:57:56.896
60af217c-e93d-480d-9253-739ad85b6e1f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-22 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	3 kg per acre × 1 acres	2026-11-27 19:57:58.332
8921c34c-3350-4a4f-af9c-d3ff2c2e9b6b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-22 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	1.5 kg per acre × 1 acres	2026-11-27 19:57:59.429
1f5743e2-1946-4507-828c-16a8c72f6ddb	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-23 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:58:13.249
3f69832c-69ec-4eca-aa69-94a1232044b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-23 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	780 g per acre × 1 acres	2026-11-27 19:58:14.359
6b652bb6-cde9-4e12-84db-0900b15270b0	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-23 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	3700 g per acre × 1 acres	2026-11-27 19:58:15.478
31f37a61-4dfb-4389-90d1-c8b52be9b8be	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-23 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:58:16.597
47e27128-f259-4105-a95b-b9da473f77b2	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-23 00:00:00	50	g	800	40	Combination: after 1st harvesting	50 g per acre × 1 acres	2026-11-27 19:58:17.706
5619d02a-4269-4275-9dd5-c25b50cc5571	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-23 00:00:00	30	g	400	12	Combination: after 1st harvesting	30 g per acre × 1 acres	2026-11-27 19:58:18.822
a39fc240-8290-4fa1-ae17-5c8ef41e816f	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-23 00:00:00	2	kg	198	396	Combination: after 1st harvesting	2 kg per acre × 1 acres	2026-11-27 19:58:19.943
d4b43486-f6f5-4405-86f4-3d468ac9d0e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-23 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	3 kg per acre × 1 acres	2026-11-27 19:58:21.058
aec0e4fe-a04b-4071-be17-1a1f6eb5844e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-23 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	1.5 kg per acre × 1 acres	2026-11-27 19:58:22.181
8d9f0f07-efed-4962-a775-d458b927b36d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-24 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:59:06.117
28b86f3f-32c4-49ab-809a-1a9c7de3c696	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-24 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	780 g per acre × 1 acres	2026-11-27 19:59:07.302
66c6a2d3-f98e-4e76-bab9-757788338ee3	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-24 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	3700 g per acre × 1 acres	2026-11-27 19:59:08.476
80718850-d096-4924-a867-21f72aa82651	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-24 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:59:09.648
e329f375-8a5b-4114-9cf7-ed4e3e8e520d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-24 00:00:00	50	g	800	40	Combination: after 1st harvesting	50 g per acre × 1 acres	2026-11-27 19:59:10.822
1afcb438-32f7-4ab2-8c46-d5a82294cead	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-24 00:00:00	30	g	400	12	Combination: after 1st harvesting	30 g per acre × 1 acres	2026-11-27 19:59:11.996
4f372144-3be4-4dd2-89da-fdafd5b6d716	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-24 00:00:00	2	kg	198	396	Combination: after 1st harvesting	2 kg per acre × 1 acres	2026-11-27 19:59:13.16
2693dd11-424f-4669-87ef-036458357d21	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-24 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	3 kg per acre × 1 acres	2026-11-27 19:59:14.332
c9e77131-cf47-496f-9c13-2caafecbfd8d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-24 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	1.5 kg per acre × 1 acres	2026-11-27 19:59:15.503
77c82c3b-c119-4712-9452-4e59047d2d6b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-25 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:59:29.189
63165e14-f2b2-4402-a656-f299d5db9bd9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-25 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	780 g per acre × 1 acres	2026-11-27 19:59:30.337
049b2061-aa9e-4af9-8aeb-c039209712b4	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-25 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	3700 g per acre × 1 acres	2026-11-27 19:59:31.477
aadf9f5f-2721-4bff-9367-b0fec998b59d	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-25 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 19:59:32.624
197324c3-2abe-4f08-9eb1-25d13d5f53e1	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-25 00:00:00	50	g	800	40	Combination: after 1st harvesting	50 g per acre × 1 acres	2026-11-27 19:59:33.758
20cd24e8-1a1f-4f4a-a1d1-354c4bec84e8	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-25 00:00:00	30	g	400	12	Combination: after 1st harvesting	30 g per acre × 1 acres	2026-11-27 19:59:34.898
8af86079-f974-4b1a-8fea-9abd45df13d0	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-25 00:00:00	2	kg	198	396	Combination: after 1st harvesting	2 kg per acre × 1 acres	2026-11-27 19:59:36.031
aef2a1e6-12a9-4363-9b24-af0c36bfe008	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-25 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	3 kg per acre × 1 acres	2026-11-27 19:59:37.168
5e95a926-fb8c-4f7b-9a9f-156f0e9fbffe	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-25 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	1.5 kg per acre × 1 acres	2026-11-27 19:59:38.306
09a0c16f-bead-4836-aefb-2445923688ca	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-26 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 20:00:01.449
e2ff30c6-6564-49ee-accd-f10e5a9d9fb1	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-26 00:00:00	780	g	46	35.88	Combination: after 1st harvesting	780 g per acre × 1 acres	2026-11-27 20:00:03.659
628b3e15-8733-4f29-898e-3e23ad57401e	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-26 00:00:00	3700	g	72.71465295629821	269.0442159383034	Combination: after 1st harvesting	3700 g per acre × 1 acres	2026-11-27 20:00:07.596
b8cacb62-e5b0-4ed2-b646-77d825d38e41	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-26 00:00:00	1	kg	198	198	Combination: after 1st harvesting	1 kg per acre × 1 acres	2026-11-27 20:00:10.148
e3203670-8b2b-45bd-bfec-2c681c477be9	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-26 00:00:00	50	g	800	40	Combination: after 1st harvesting	50 g per acre × 1 acres	2026-11-27 20:00:11.292
288a9040-860c-4f46-876e-b52aa887d649	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-26 00:00:00	30	g	400	12	Combination: after 1st harvesting	30 g per acre × 1 acres	2026-11-27 20:00:12.436
6e2384f9-065e-46ef-ba3e-f34ce13a8268	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-26 00:00:00	2	kg	198	396	Combination: after 1st harvesting	2 kg per acre × 1 acres	2026-11-27 20:00:13.581
1d888758-f479-4d07-8d4d-e02c9eaa063c	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-26 00:00:00	3	kg	34.34146341463415	103.0243902439024	Combination: after 1st harvesting	3 kg per acre × 1 acres	2026-11-27 20:00:14.722
5deeac3d-06a9-482b-abfe-08688afa3147	352e766e-dc87-4617-ada3-3f8b0b02e40e	9d05f141-ae40-4b8d-b285-a2c379e531ad	c2d0a1c8-df0a-4652-b774-3db0bdf9daca	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-26 00:00:00	1.5	kg	24	36	Combination: after 1st harvesting	1.5 kg per acre × 1 acres	2026-11-27 20:00:15.861
\.


--
-- Data for Name: FertilizerPurchase; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."FertilizerPurchase" (id, "farmId", "inventoryItemId", "purchaseDate", quantity, unit, "ratePerUnit", "totalCost", supplier, notes, "createdAt") FROM stdin;
920c508d-e33c-4936-92ed-aec94a2b9449	352e766e-dc87-4617-ada3-3f8b0b02e40e	5950f9f3-0426-499f-ad33-186c003f7a73	2026-11-20 00:00:00	25	kg	198	4950	\N	\N	2026-11-23 23:02:00.874
8af582b6-fd91-4d40-9c9a-6c3216cb611b	352e766e-dc87-4617-ada3-3f8b0b02e40e	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-23 00:00:00	25	kg	74	1850	\N	\N	2026-11-23 23:02:49.865
f21d626e-5b30-4a29-bc30-5c35bd590462	352e766e-dc87-4617-ada3-3f8b0b02e40e	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-23 00:00:00	25	kg	38	950	\N	\N	2026-11-23 23:03:09.991
ea967ba1-2540-4a51-b670-c5c0b73dbc97	352e766e-dc87-4617-ada3-3f8b0b02e40e	9eee5b98-848a-4978-8659-a6004351cc3c	2026-11-23 00:00:00	50	kg	46	2300	\N	\N	2026-11-23 23:03:34.376
8ce3d9bd-8c95-4d4e-8c61-6ed677582963	352e766e-dc87-4617-ada3-3f8b0b02e40e	87c1f89c-9837-4438-9e49-287c79d3c492	2026-11-23 00:00:00	1	kg	800	800	\N	\N	2026-11-23 23:03:59.177
23497635-5e2e-4154-837a-17fce24594ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	91f0518b-a896-4124-9c64-cf53a277dc2e	2026-11-23 00:00:00	1	kg	400	400	\N	\N	2026-11-23 23:04:12.754
70258ea8-357b-427a-80d5-8dea785102c3	352e766e-dc87-4617-ada3-3f8b0b02e40e	d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	2026-11-23 00:00:00	25	kg	198	4950	\N	\N	2026-11-23 23:04:52.877
2f163d28-01c8-425d-8d40-2cff6ba59e65	352e766e-dc87-4617-ada3-3f8b0b02e40e	9e7fe893-c863-4944-b028-7591cc511bd3	2026-11-23 00:00:00	50	kg	24	1200	\N	\N	2026-11-23 23:05:13.233
c870a042-7619-4063-8158-bb0c10eeeaee	352e766e-dc87-4617-ada3-3f8b0b02e40e	a978158e-e9db-4166-9ef3-f79f43a2aeda	2026-11-23 00:00:00	25	kg	198	4950	\N	\N	2026-11-23 23:17:05.515
44af5ca5-445c-454b-a2a2-4b8d69abb6e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	705cd2a6-df56-4830-9404-b57cc7cf14e4	2026-11-27 00:00:00	25	kg	32	800	\N	\N	2026-11-26 21:01:27.61
d96c4f12-0f5f-429f-9e4d-5db721f3b09a	352e766e-dc87-4617-ada3-3f8b0b02e40e	9c70a0f0-eed2-42b9-bda2-3475da729d14	2026-11-27 00:00:00	25	kg	72	1800	\N	\N	2026-11-26 21:01:28.317
3eb17359-86c0-4e98-b803-fe7a59855d47	352e766e-dc87-4617-ada3-3f8b0b02e40e	42088fbf-353a-4c96-b36d-309a28f14b4c	2026-11-27 00:00:00	50	kg	40	2000	\N	\N	2026-11-26 21:01:29.163
6c56ded9-d937-448b-9082-ec04410abb72	352e766e-dc87-4617-ada3-3f8b0b02e40e	693041d1-6ae3-4243-bc44-634d864d631f	2026-11-27 00:00:00	50	kg	110	5500	\N	\N	2026-11-26 21:01:26.356
38595598-889e-4cce-849b-01df08fbf37c	352e766e-dc87-4617-ada3-3f8b0b02e40e	c8566346-6afb-4e29-9592-276d2a7ae1d6	2026-11-27 00:00:00	300	kg	27.5	8250	\N	\N	2026-11-26 21:04:16.821
a3613192-d3ea-4076-92ad-7d4fbc9f26f9	352e766e-dc87-4617-ada3-3f8b0b02e40e	b364a11e-2bd3-4acb-b328-9dbf3d82b770	2026-11-27 00:00:00	4	kg	300	1200	\N	\N	2026-11-26 21:06:39.049
9a919b84-5777-435c-8313-9a4c30f165e9	352e766e-dc87-4617-ada3-3f8b0b02e40e	222d28fc-664b-411b-9fe1-348ff5eda5f2	2026-11-27 00:00:00	225	kg	6.111111111111111	1375	\N	\N	2026-11-27 18:19:59.762
167f629f-f1ce-43b4-aaf3-b48bebc46ac8	352e766e-dc87-4617-ada3-3f8b0b02e40e	693041d1-6ae3-4243-bc44-634d864d631f	2026-11-27 00:00:00	50	kg	110	5500	\N	\N	2026-11-28 06:06:33.523
f1e10bc0-7098-4e8e-9e4c-a04d374f0e40	352e766e-dc87-4617-ada3-3f8b0b02e40e	42088fbf-353a-4c96-b36d-309a28f14b4c	2026-11-27 00:00:00	50	kg	40	2000	\N	\N	2026-11-28 06:06:34.645
edee67ef-a557-4b3d-99b4-3c3cc44b4413	352e766e-dc87-4617-ada3-3f8b0b02e40e	b364a11e-2bd3-4acb-b328-9dbf3d82b770	2026-11-28 00:00:00	4	kg	300	1200	\N	\N	2026-11-28 18:29:13.265
\.


--
-- Data for Name: Field; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Field" (id, "farmId", name, area, location, "soilType", "irrigationSource", status, notes, "createdAt", "updatedAt") FROM stdin;
60f98c8c-d2ea-40a2-9f27-ab924db1f6c5	352e766e-dc87-4617-ada3-3f8b0b02e40e	003	2		Black Cotton Soil	Canal & Borewell	ACTIVE		2026-11-23 21:07:41.198	2026-11-23 21:07:41.198
2b1b10bc-1e24-4a14-b310-6e9cad5e1d0e	352e766e-dc87-4617-ada3-3f8b0b02e40e	Tomato 2026	3		Black Cotton Soil	Canal & Borewell	ACTIVE	1-acr Abilash+ Adhiraj 27 June\n1-acr saaho  28 august\n1-acr sahoo 8 Sep\n	2026-11-23 20:42:07.466	2026-11-25 20:15:43.21
02bcabc3-02a4-4600-9254-07d8ca0d4baa	352e766e-dc87-4617-ada3-3f8b0b02e40e	khira 2	1		Black Cotton Soil	Canal & Borewell	ACTIVE		2026-11-23 21:40:25.962	2026-11-27 19:28:18.179
c2d0a1c8-df0a-4652-b774-3db0bdf9daca	352e766e-dc87-4617-ada3-3f8b0b02e40e	kheera 1	1		Black Cotton Soil	Canal & Borewell	ACTIVE		2026-11-23 19:41:52.49	2026-11-27 19:32:02.216
\.


--
-- Data for Name: FieldSection; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."FieldSection" (id, "fieldId", name, area, notes, "createdAt", "updatedAt") FROM stdin;
\.


--
-- Data for Name: HarvestLog; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."HarvestLog" (id, "cropId", "fieldId", "harvestDate", quantity, unit, "storageLocation", notes, "createdAt", "cratesCount", grade, "labourCount") FROM stdin;
\.


--
-- Data for Name: InventoryItem; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."InventoryItem" (id, "farmId", name, category, quantity, unit, "minStockAlert", "unitPrice", notes, "updatedAt", "createdAt") FROM stdin;
693041d1-6ae3-4243-bc44-634d864d631f	352e766e-dc87-4617-ada3-3f8b0b02e40e	12.11.18	FERTILIZER	50	kg	5	110	\N	2026-11-28 06:06:33.228	2026-11-26 21:01:25.782
42088fbf-353a-4c96-b36d-309a28f14b4c	352e766e-dc87-4617-ada3-3f8b0b02e40e	polysulphate	FERTILIZER	50	kg	5	40	\N	2026-11-28 06:06:34.505	2026-11-26 21:01:28.877
b364a11e-2bd3-4acb-b328-9dbf3d82b770	352e766e-dc87-4617-ada3-3f8b0b02e40e	HUMIC	FERTILIZER	4	kg	5	300	\N	2026-11-28 18:29:12.965	2026-11-26 21:06:38.12
c8566346-6afb-4e29-9592-276d2a7ae1d6	352e766e-dc87-4617-ada3-3f8b0b02e40e	DAP	FERTILIZER	240	kg	5	27.5	\N	2026-11-27 18:42:28.143	2026-11-26 21:04:15.901
a978158e-e9db-4166-9ef3-f79f43a2aeda	352e766e-dc87-4617-ada3-3f8b0b02e40e	12.61.00	FERTILIZER	5.880000000000003	kg	5	198	\N	2026-11-27 20:00:02.939	2026-11-23 22:55:11.033
9eee5b98-848a-4978-8659-a6004351cc3c	352e766e-dc87-4617-ada3-3f8b0b02e40e	safed potash	FERTILIZER	8.499999999999984	kg	5	46	\N	2026-11-27 20:00:04.368	2026-11-23 23:03:33.805
9c70a0f0-eed2-42b9-bda2-3475da729d14	352e766e-dc87-4617-ada3-3f8b0b02e40e	CN	FERTILIZER	11.900000000000002	kg	5	72.71465295629821	\N	2026-11-27 20:00:09.718	2026-11-23 23:02:49.305
5950f9f3-0426-499f-ad33-186c003f7a73	352e766e-dc87-4617-ada3-3f8b0b02e40e	13.00.45	FERTILIZER	16	kg	5	198	\N	2026-11-27 20:00:10.856	2026-11-23 23:02:00.297
87c1f89c-9837-4438-9e49-287c79d3c492	352e766e-dc87-4617-ada3-3f8b0b02e40e	summit	FERTILIZER	-0.13000000000000017	kg	5	800	\N	2026-11-27 20:00:12.004	2026-11-23 23:03:58.762
222d28fc-664b-411b-9fe1-348ff5eda5f2	352e766e-dc87-4617-ada3-3f8b0b02e40e	Urea	FERTILIZER	200.32799999999997	kg	5	6.111111111111111	\N	2026-11-27 19:56:20.252	2026-11-27 18:19:59.162
91f0518b-a896-4124-9c64-cf53a277dc2e	352e766e-dc87-4617-ada3-3f8b0b02e40e	boron	FERTILIZER	0.6499999999999997	kg	5	400	\N	2026-11-27 20:00:13.148	2026-11-23 23:04:12.47
d4976a27-1b08-41c7-8fb8-3e59a08d8f7f	352e766e-dc87-4617-ada3-3f8b0b02e40e	00.00.50	FERTILIZER	7	kg	5	198	\N	2026-11-27 20:00:14.292	2026-11-23 23:04:52.59
705cd2a6-df56-4830-9404-b57cc7cf14e4	352e766e-dc87-4617-ada3-3f8b0b02e40e	MGso4	FERTILIZER	14.200000000000003	kg	5	34.34146341463415	\N	2026-11-27 20:00:15.427	2026-11-23 23:03:09.451
9e7fe893-c863-4944-b028-7591cc511bd3	352e766e-dc87-4617-ada3-3f8b0b02e40e	amonium sulphate	FERTILIZER	36.5	kg	5	24	\N	2026-11-27 20:00:16.57	2026-11-23 23:05:12.946
\.


--
-- Data for Name: IrrigationLog; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."IrrigationLog" (id, "farmId", "fieldId", date, source, "durationHours", "electricityUnits", "fuelLitres", cost, notes, "createdAt") FROM stdin;
\.


--
-- Data for Name: LabourLog; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."LabourLog" (id, "labourerId", "farmId", "fieldId", "cropId", "activityId", date, "hoursWorked", "dailyWage", "totalEarned", "amountPaid", "paymentStatus", notes, "createdAt", "attendanceStatus") FROM stdin;
6683dc98-d585-4b14-ab6d-018382e4fa00	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:00.617	PRESENT
4bb4d15f-2097-44ea-ab59-f5923ccd73ea	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:02.054	PRESENT
3674c65c-52f0-4391-9941-db4b647e4a1d	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:02.337	PRESENT
fd6c3c48-b9a9-47e4-9f28-e2f143185bfb	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:02.623	PRESENT
a8e2f4da-fbc9-4af4-8160-621d00e556a5	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:02.908	PRESENT
aa7d7207-aa0f-4e50-b3c3-88318671a99d	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:24:17.803	PRESENT
80677e90-8b8b-44f6-b188-f9ce05c96391	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:33:55.166	PRESENT
b044b40f-1482-418b-a4f8-a4c1944f7f10	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:33:54.528	PRESENT
1e3e3cdb-ed73-4cc6-aea8-7c80de59aeea	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:33:56.048	PRESENT
a8ab0c94-7e4d-45d7-a735-1f7b6249459d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:33:55.459	PRESENT
46bdffcb-6444-4f2c-bf8f-d0890bf73519	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:33:55.751	PRESENT
569db29e-085c-48c5-9219-f454b5b2a245	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:47:57.454	PRESENT
9829fec8-1242-484a-83c4-b44f6a660610	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:47:57.166	PRESENT
1a677e41-6a53-4fb1-846b-d87250dd2f0c	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:47:57.746	PRESENT
f78ce625-f301-4082-8e31-aa12e1346145	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:48:43.857	PRESENT
ccd8878e-0943-4f3f-8339-1876600a486c	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:48:44.432	PRESENT
c0dd65cc-72f5-4222-a6c6-a2d09a94cad6	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:48:44.145	PRESENT
256047f6-bc60-4727-8550-af81599fc4ce	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:47:56.577	PRESENT
d35ddc18-baad-4669-b6f0-42b3ff7adb36	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-23 22:47:58.036	PRESENT
4c8e9f11-e03e-45cf-b10c-bd456d933c73	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:01.206	PRESENT
2798e710-0489-4baa-80c1-556866248357	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:01.486	PRESENT
ff5ccf1c-f7f0-4c8c-b99e-01e327a60c66	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:01.772	PRESENT
a9609a76-3ae5-40f2-8609-3183bb13fb3e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-24 19:23:03.19	PRESENT
caae06d3-35fb-45c2-bf7f-88dde17030c2	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:28:54.396	PRESENT
c108762a-fd29-43e7-85d8-0bc0216ff616	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:21.897	PRESENT
9da967dc-9275-4a46-9fb8-62af1d39cbf4	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:22.621	PRESENT
3a31d7d6-3c92-42f2-aaa6-932cedb1a58c	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:23.065	PRESENT
75ff35ba-4c9c-468d-a2ff-d8f624811b5b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:23.504	PRESENT
a04d01a2-4b66-4122-ba4b-cb4e03c08129	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:23.936	PRESENT
c5efe499-6ece-41f1-bc5e-1baf62b9e466	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:24.373	PRESENT
31d8839e-f204-4088-bf9c-981c5d872c22	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:25.52	PRESENT
498b0c3c-77fd-4a2f-b730-a6382f854ddf	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:24:03.703	PRESENT
c6dab54a-43a4-4505-8418-ec780ce6e542	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:24:30.111	PRESENT
58673042-5103-4587-a697-f4469321a1fe	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:24:47.934	PRESENT
ba745a87-ba92-4366-9b10-6a3e669c2068	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:24:59.192	PRESENT
d098a05e-0b8f-4c89-9d67-4f1d6b366e79	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:25:08.203	PRESENT
ce204a7d-52e0-4bb7-980c-4f87d25df4aa	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:25:19.161	PRESENT
332c7913-d7c1-44a8-85d5-778dc0b2370a	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:25:32.121	PRESENT
057c021b-1166-46b7-8bd0-a81d1e0d7d12	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:25:44.024	PRESENT
b40d6f49-fdc1-466e-8390-7433346dc7ac	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:25:57.727	ABSENT
1efddc0d-edfe-43e8-80c1-a064ceece841	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:26:18.544	PRESENT
90948e54-86c0-49cd-9c3a-f121a1c8b933	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:26:31.124	PRESENT
87f3aa25-3528-4b3c-9248-0a06239770f5	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:26:42.145	PRESENT
7b18bf89-163e-4a26-bbe8-c3ad04ca9f16	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:26:57.339	PRESENT
a9c902f5-7553-4890-8eef-10579d96e1b4	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 19:27:08.596	HALF_DAY
b99acc93-6b2d-4c13-bea8-b349048a3506	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:27:54.773	PRESENT
937903ae-5740-43ea-bafc-22e7a966c8fe	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:28:08.642	PRESENT
cd42da57-b268-4c6f-a5cc-fccf721dc4f5	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:28:20.928	PRESENT
1490627b-44e8-4bd0-8ba6-d71c2d065c4b	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 19:28:30.504	HALF_DAY
40f65466-936e-49d0-b75c-e85cbf65170e	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:28:44.374	PRESENT
43b27d26-eb3b-4246-a764-e45db3356e56	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:25.954	PRESENT
3b98f5d0-d828-4e9a-9112-efa9d3af55a6	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:26.4	PRESENT
0c32f4aa-09df-4fcd-86a8-adbc9f697095	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:26.832	ABSENT
250e2710-216f-4dfb-97f7-8266d8597e45	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:27.121	PRESENT
15e11182-049f-498b-9b70-7d9f303ec2ba	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:27.55	PRESENT
f125468f-7b00-42a5-a366-bc31283e2e6e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:27.989	PRESENT
8dd46a40-5472-45f2-8248-78f66f141f35	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:28.429	PRESENT
b609ed58-b123-4380-8309-8758c7284a20	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:28.862	PRESENT
af04a860-3065-4e8c-b028-a289fc081a77	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:29.299	PRESENT
a921cdf5-7df1-4c5b-95f1-d6fdabcffbb8	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:29.739	ABSENT
30431f2e-95de-40ae-9d27-c65075010b40	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:30.037	ABSENT
6a313915-ca6b-495e-8b06-cef6eb8d5935	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:30.764	ABSENT
cf68a435-a166-42d9-b05b-a2cb707cabb3	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:31.054	PRESENT
b290f2d2-53ed-4e10-a98f-a00012951d04	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:31.501	ABSENT
759fc5c1-7413-48d8-b106-200a026949e5	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:32.233	PRESENT
c389955b-f18c-439f-ad18-1a0994ed7584	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:32.666	PRESENT
7c8ea807-2b57-474a-bf4c-85235e10f5ed	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:33.104	PRESENT
866168c9-105f-42db-8ee3-698356720527	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:33.538	PRESENT
ea2729ee-dd78-4681-b1a6-2481ca151f54	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:33.976	ABSENT
a6e7b44c-ae92-48a7-a2bb-fe5b7cf91395	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:34.27	ABSENT
5171f53a-ded1-4c73-a21d-a76db7aacf99	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:34.568	ABSENT
35459738-ed10-4876-8fc9-f406f036f7c9	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:34.862	ABSENT
9310d061-5c0d-4510-9dca-e07a64a221c8	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:35.155	ABSENT
627733c0-66bf-4d4f-9a89-1982b69a9016	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:35.449	ABSENT
13bdda30-84c0-4a6f-bd90-5907cae734db	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:35.74	ABSENT
c8ca0250-e68b-4734-8eaf-e2e04990eed1	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:36.035	PRESENT
dd3c7fdf-ff73-4912-85e3-8bfb162c7e50	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:36.471	PRESENT
d907a319-bd38-45c2-8d41-18bedb1c7926	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:36.914	PRESENT
9945fcf7-d12f-478c-b83f-c03b9e0a3fce	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:37.355	ABSENT
eb267f82-faba-42ed-be72-076056afec1c	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:37.653	ABSENT
f0b9dc14-c661-48e6-9bf8-acef649d7344	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:38.238	ABSENT
1047420c-d30c-4ae2-904a-5d52c51a8322	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:38.535	PRESENT
6cb32026-4c58-4097-8d4a-98d19ae6a2b4	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
bffadf3d-03f4-4624-afa1-2386b6e4f473	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:38.973	PRESENT
15fb5e14-cf12-40cd-8ace-68ca2cfc168e	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:40.105	PRESENT
e0eeebed-4413-4e59-bf5b-449b51969a72	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:40.544	PRESENT
a0cdb226-e2b8-46d1-ab52-185d69cfe1a3	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:40.981	PRESENT
fe440c70-f8f0-400f-9233-e91968b61d6c	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:41.86	PRESENT
705adc75-418a-47dc-ad42-7267d45f9fd3	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:42.298	PRESENT
048a6fe8-2af6-4642-8686-aa005af16c66	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:42.74	PRESENT
d856adb8-e609-4409-b5ad-18dbc3cccc18	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:43.182	PRESENT
8d796889-e705-4fde-8ac9-54bf374e4a5d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:43.621	PRESENT
102aa353-5774-4382-920b-60241fee7588	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:44.402	PRESENT
bb823297-9776-4ca1-b778-fd6b76db1fc9	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:44.837	PRESENT
2a75afa4-42de-4b4b-82bf-150f340f7c8e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:45.276	PRESENT
0cd7e4f0-bf1f-4d0e-b778-cb6343f68e77	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:45.717	PRESENT
1fada631-5c12-40e6-8b97-fbd4b84426c6	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	266.6666666666667	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:46.152	ABSENT
81225a08-fd29-4194-9690-2fbaf4263b45	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:46.449	PRESENT
e4c050f2-bc43-4a1b-b2db-d77d6ec9651b	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:46.887	PRESENT
662a4dc3-365f-4403-9225-6a5f603551c3	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:47.322	PRESENT
969e4f4e-5913-4f12-909e-56175761c618	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:48.196	PRESENT
c86328f3-28a5-4869-b2f1-4288dafc5821	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:48.629	PRESENT
04f7885e-0f67-4db7-ada1-811c8e08679e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:49.418	PRESENT
7a7b58cd-d994-4d1b-90b6-480c3f1b530a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:49.854	PRESENT
92ed7837-6c47-4dce-9d35-39b4f088ddcc	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:50.292	PRESENT
9da4e210-767d-4938-b987-683165cebfd4	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:50.736	PRESENT
eb0663c9-0a5a-4d6c-95d8-211ee5125566	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:51.18	PRESENT
5e370abd-ef4b-44ab-993a-a2294174dc78	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:51.625	PRESENT
b797fb7e-3b27-4da4-b3df-497681dbe512	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:52.503	PRESENT
fde1539d-2ee7-421c-918e-e99d4ca10a0a	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:52.941	PRESENT
253f07b1-bec2-43e4-8688-8cda148dace3	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:53.386	PRESENT
723e8eb3-ba9b-4429-874a-aec5e9c7667d	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:53.828	PRESENT
934f2bdf-5f51-44e8-8782-4af155803b1e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:54.613	PRESENT
70fadde0-06ec-4d46-8331-5090e1a97567	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:55.06	PRESENT
eebcb240-e5bb-4ffd-aa16-59f88ba4a467	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	4	333.3333333333333	166.6666666666667	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 19:55:55.498	HALF_DAY
3aa8f122-c03b-45f7-b842-a4e706dcccd3	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	0	333.3333333333333	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:55:56.226	ABSENT
0bf310e0-e59c-4b1f-ba90-08a6f1df18d5	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:56.954	PRESENT
74cfe69e-e918-44af-b2b8-117fa0c818cd	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:57.687	PRESENT
81a49838-7229-4214-9304-2b7a40812847	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:58.126	PRESENT
0be06f4e-9d29-475d-9d31-171370d0d1ec	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:58.569	PRESENT
ff955692-cd6c-4db9-8fef-92a2278e5fe9	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:59.011	PRESENT
a7947771-f142-4f57-81d9-8166e4699535	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:59.451	PRESENT
3ce56e98-37d1-4ba4-95f3-2dbd07667143	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:55:59.888	PRESENT
b024bf49-28a1-4381-8b9c-f5f735968d20	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:00.322	PRESENT
46f9c755-2c5c-4160-b15f-6c5d009b8f15	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:00.767	PRESENT
2651ac5b-8b1c-40ef-bb8e-15a3178bf67e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:01.555	PRESENT
96b55dfc-3186-4d3b-98d4-9eed2c5a883e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:01.993	PRESENT
b4e97676-0c98-4f90-945e-1e1a7efa904c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:02.433	PRESENT
9e524914-8c49-440d-9af6-c1b0fa310101	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:03.317	PRESENT
ab616992-c946-4af2-965e-2af2cbb3de16	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:03.756	ABSENT
1fa5976c-4485-4422-b0b8-6a47fbe2692f	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:04.055	ABSENT
3162782d-41f7-48ae-be30-a8fd0a9064d1	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:04.349	ABSENT
63067672-131a-4901-94bb-f8ad29d141f2	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:04.642	PRESENT
30e84914-1d29-4cc4-9435-01a9e60d8289	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:05.807	PRESENT
53603728-8f3c-468a-8824-0c44072890e7	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:06.244	PRESENT
7f6458b1-db0a-47db-a0a1-0799254b0604	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:06.684	ABSENT
6800e8b2-cd06-402f-abab-a9efe2a4f962	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:08.795	ABSENT
39bd4faf-a373-4531-8e02-ea1376e8d280	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:09.439	ABSENT
4c9706ba-1660-4dd8-bf5c-7ebdc11e52b0	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:10.43	ABSENT
97912181-bc4e-43bd-ba76-40dde0b7c0e1	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:10.727	ABSENT
91225220-efa8-4291-b29d-983f0567b6b0	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:11.362	PRESENT
0b2c9713-ba85-40f1-a3f0-6baf8fa09368	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:13.23	PRESENT
69c646fd-b917-447f-bd72-d2f6d8532afb	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:13.672	PRESENT
535739bb-5ef8-4145-8fee-0eb343e5d794	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:14.121	PRESENT
073ad49d-15c6-4927-a069-6a250c5cb84d	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:14.566	PRESENT
9507c03f-ef8d-4a90-8775-03805c738d67	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:15.004	PRESENT
ae2c8cd1-91ce-44b2-b235-09320db7737f	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:15.435	ABSENT
2d037a52-1bb3-45e3-bfcb-581fd4dd723b	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:15.723	ABSENT
01162bdd-c3d3-4a3d-a306-313a6b5943b9	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:16.015	PRESENT
583b779d-244e-43d3-aa50-fbc8bcf4f728	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:16.456	PRESENT
253fb711-98db-48e3-bec9-82f79d19c209	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:17.338	PRESENT
4c324195-f97a-4fff-a660-368280a7af86	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:17.776	PRESENT
ec1f2602-b62b-42c9-bae9-10f987c03938	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:18.221	PRESENT
70dcf5dd-97cb-455c-90bf-8642d164ca88	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:18.656	PRESENT
a341ff11-41be-47ce-86f3-64c94ad8e8b3	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:19.096	PRESENT
45f85744-9b13-49a1-aa46-ef8e128b63e9	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:19.825	PRESENT
377292e7-57f9-4396-92b1-50ff43492501	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:20.264	PRESENT
6f23b694-02ca-4a4c-af90-393822c787ad	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:20.706	PRESENT
d20cb9be-cf5b-48d1-b39b-1e6903385e69	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:21.146	PRESENT
ef22f167-dcb5-4361-a114-c639cec9aa50	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:21.587	ABSENT
de39cd50-75cc-466e-921c-73a3642ce89a	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	300	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:21.885	ABSENT
c4e61749-d22b-4f61-ab7e-2dbe0cd0740d	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-12 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:22.18	PRESENT
67ad10ac-32cc-4cc2-b23e-95c399b65e37	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:22.625	PRESENT
712020c8-b630-4eb1-bdf8-37ffbab117bd	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:23.06	PRESENT
8c9bca9f-fceb-4c6d-be17-f3abcaf92844	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:23.504	PRESENT
a9b6a0c2-f548-438a-bd0f-d5cf31f3a64f	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:23.945	PRESENT
f868f922-0d09-4482-bc9e-e212c66208bb	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:24.38	PRESENT
2f8dbb2a-c839-4982-aafd-20ca29691f43	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:24.819	PRESENT
6c73d4e7-bc08-43b7-9445-4d2822216440	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:25.261	PRESENT
c763a5a0-3c34-4e1f-9b49-348326751307	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:25.704	PRESENT
c3af6685-dd42-44d2-956d-7751965d0abf	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:26.143	PRESENT
9a3df032-e595-494f-9586-0566440e1609	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:26.931	PRESENT
9d89e14d-6953-40c3-8a10-27a1cbe60778	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	300	300	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:28.152	PRESENT
77c7439e-e5a8-4029-bef8-300543b2722d	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-01 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:28.584	PRESENT
ffdd0f83-bca4-4ccd-8bcd-781aa77aff4f	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-02 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:30.149	ABSENT
457dc5cd-fa01-49c6-978a-a5c6649dfd56	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-03 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:30.444	ABSENT
68d39171-c135-4e23-b9dd-8d44ae166235	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:30.737	ABSENT
53d69318-175b-4fa7-af55-0872ed008625	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:31.03	ABSENT
bdd60117-f464-4597-9948-84efeea894d3	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:31.324	PRESENT
ece3224c-1e8a-452a-a0fe-083ac424c228	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-07 00:00:00	4	400	200	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 19:56:31.762	HALF_DAY
529c5b95-0b36-440d-a54d-a43065f97236	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-09 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:32.195	ABSENT
c334932b-311a-4d7a-8f53-a35b2d73234a	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-11 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:32.483	ABSENT
324436ad-58d5-443b-bec8-a0140f5d5036	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:32.774	PRESENT
13d15b93-7989-4756-8771-8eafab8fa70d	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:33.213	PRESENT
5d3b2aea-7f96-4cfc-a6e5-ebbd83c8d883	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:33.655	PRESENT
54f0e05f-2f55-49de-a5f3-360e7b86b0fe	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:34.098	ABSENT
1097257d-4441-41b6-bad5-d38c34c41114	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:34.836	PRESENT
f69e2048-ff2b-48c8-ac49-8de7cdae961e	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:35.278	PRESENT
842b775a-75f9-461d-bea6-89383a8619ed	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:36.059	PRESENT
e9a47eb8-5d93-4c4e-a303-c765110fdc25	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:36.497	PRESENT
10d93325-fa28-4a9f-a020-d8908014d284	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:36.941	PRESENT
c320938c-3c24-4d02-99a7-fdd65d94be19	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:37.382	PRESENT
8ccaf722-0cfd-4bd4-81cf-d1a81904b5b0	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:37.822	PRESENT
93324e33-5758-43fb-b375-05d32f9a30b9	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:38.562	PRESENT
a3636ce6-834a-47e0-821d-4e2fa9a42f20	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:38.998	PRESENT
4b10c477-b878-40ab-bca2-8004776ace37	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:39.44	PRESENT
678f5a5a-7f9c-4d3c-aee1-b33093fe6f26	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:40.324	PRESENT
cc85cecf-2414-4fa3-a399-b30ce576c374	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:40.759	PRESENT
03642abb-1381-4f1e-b920-3add25cc9cab	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:41.198	PRESENT
76f1f59f-12f4-485c-b377-9f7d0a434ae4	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:41.641	PRESENT
f6c9e56c-d955-4443-834a-2f8fc1562b03	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:42.085	PRESENT
e8e27fb6-d0d2-4a3b-bb45-47bc1d568eb3	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:42.521	PRESENT
6c4cf2a5-b7bd-44e5-8514-7ea5a556e670	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:42.963	PRESENT
373fc4c4-012e-4b58-b91d-c2b38a72e2f8	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:43.408	PRESENT
a4e039d3-0526-4fa3-88d5-1cad9fcc2cdc	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	4	400	200	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 19:56:43.843	HALF_DAY
2738f28d-264b-4b35-8dd7-88059671ed58	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:44.287	ABSENT
8924e3e4-c101-431f-a9ad-abdfab2f046d	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:44.577	ABSENT
16c72f6c-7186-4572-8a00-e0d3559997ac	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:44.87	ABSENT
f64c23ef-1c8d-4702-8527-ba70f10e59f0	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:45.164	ABSENT
ca246fab-66dc-4ab9-80db-de7371fdbd05	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:45.458	ABSENT
b9a4c64e-12b0-466c-b42d-6e4c61a7ea16	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:45.75	ABSENT
193edc4b-8792-4412-b6a1-72680143a3fd	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:46.045	ABSENT
1ed7e6f5-79b3-415b-bf60-6bee4fcfb5b5	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:46.773	PRESENT
b54e1d5c-2683-47fd-9247-5245d6412f4a	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:47.216	PRESENT
8c657327-9906-47f7-ac3a-d1e1d645dc09	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:47.66	PRESENT
9e867377-f0e5-4696-820e-6cc786c14ee8	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:48.1	PRESENT
385b8a7a-f289-4f9a-8261-f1889f930ff1	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:48.538	PRESENT
11a91fd4-59e3-407a-94d3-d4e5bce7f506	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:48.974	PRESENT
6603cd4f-ea36-4a32-b0fe-46013f5219e0	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:49.415	PRESENT
4ec703c1-32fa-416f-b2de-2e81e2270311	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:49.854	PRESENT
2a63290a-63ea-434b-99e6-95dd231cb12b	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:50.732	PRESENT
45a31b64-00e6-4b3a-b230-241ac0640ec3	1d75c462-111f-4339-b349-5770636ed76f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:51.172	PRESENT
d0757e26-f7cb-4621-96b2-af5b9b98d638	1d75c462-111f-4339-b349-5770636ed76f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:51.618	PRESENT
37add379-c1eb-4351-bf01-65ec5c573c86	1d75c462-111f-4339-b349-5770636ed76f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:52.055	PRESENT
aa3ccffc-eb2a-4435-84c6-d58ce3a44385	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-04 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:52.5	PRESENT
f5d4c4e4-c2c8-4512-a4c5-59dbad789c07	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-05 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:52.943	PRESENT
f5814dea-08fd-4e40-bd64-f5eae7948a55	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-06 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:53.384	PRESENT
51ed253d-35d6-4aa9-af78-82a71e0dd15f	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:53.823	PRESENT
c20b7e83-9018-4aa8-991c-96ff2cbf8c25	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:54.265	PRESENT
f950bb84-1dde-46d3-92fe-88519560b25e	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:54.705	PRESENT
95dc15c3-73a6-4661-a331-fa5fc20cfab1	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:55.145	ABSENT
25faa074-82ad-416a-8986-acc80a0a6f2a	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:55.731	ABSENT
fd5efbc9-5a62-4ac2-a545-cac0489c2848	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:56.368	ABSENT
2bf1536b-98c1-42a7-a1cb-874efe7f80b0	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:56.662	ABSENT
106f2c0b-0318-4242-8399-6eb529bc354d	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:56.961	ABSENT
86d024ce-9264-452c-95d8-cb79147ab35a	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-23 00:00:00	0	400	0	0	PAID	Attendance imported from November 2026 sheet (0)	2026-11-24 19:56:57.255	ABSENT
1fe76f52-ebc6-4cbf-842f-0eccb9a24ed6	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-13 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:57.551	PRESENT
9bfa5aab-8e7c-4242-bfc3-9fb9ac7c51c6	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-14 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:57.991	PRESENT
278eb2f0-4f3d-43e7-95d7-6eb5bc43302c	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-15 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:58.775	PRESENT
6c0c973e-a990-4225-8567-779876a1db57	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-16 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:59.214	PRESENT
5cbfc9dc-5456-45d8-96a7-e198b35d80ef	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-17 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:56:59.666	PRESENT
5a193b07-71ef-4d47-9b43-46069100dd8c	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:00.099	PRESENT
c7d4064a-2e2b-409e-9908-e5ce2c6cdab6	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:00.534	PRESENT
5d641e52-4f5b-415b-99ce-cabcdf6811e5	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:00.983	PRESENT
bd5aa5fd-ced5-4411-9dac-1c1f94a737ce	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:01.425	PRESENT
f2bfebe8-ffe6-4cb7-bf5b-5149cdd78aaf	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:01.866	PRESENT
f974f760-c749-4bc5-9d82-8cb3066a4c25	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:02.748	PRESENT
5fed3476-aba9-4f66-8dbc-13287cfa25ed	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:03.191	PRESENT
e302d87d-3c52-4787-8b9c-ae5fdbe8fb54	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:03.631	PRESENT
e9634aa2-cbae-4329-a69a-6dc85cb35b23	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:04.075	PRESENT
a6e23d65-00e1-4ff0-8832-d4f2643e6a6e	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:04.951	PRESENT
ca3418be-4b97-4314-b4b3-7ffc8202e604	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 19:57:05.838	PRESENT
cc53d05c-6cd3-44e6-83b9-8accbcbbc84a	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-18 00:00:00	4	400	200	0	PENDING	Attendance imported from November 2026 sheet (0.5)	2026-11-24 20:00:46.101	HALF_DAY
18e63423-1524-43b6-9de0-3da43e8474d3	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-19 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 20:00:46.975	PRESENT
cf137c22-3454-491c-8758-08330d92f1de	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-20 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 20:00:47.4	PRESENT
9c3f2ff6-c488-4349-b15d-630eec0cbcf5	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-21 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 20:00:47.831	PRESENT
da55dc81-f9bb-40b2-b48c-0d48fafbe4fd	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-22 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 20:00:48.254	PRESENT
5b8a73a6-a8e5-4660-a5de-41347bcf2731	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-24 00:00:00	8	400	400	0	PENDING	Attendance imported from November 2026 sheet (1)	2026-11-24 20:00:49.397	PRESENT
93f4ae4c-2b70-4ba4-8e3e-90db88c2841b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-10 00:00:00	0	333.3333333333333	0	0	PAID	Attendance: ABSENT	2026-11-24 19:55:56.514	ABSENT
92a4598d-fccc-4d50-80f8-f68d73466ff3	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:06:21.114	PRESENT
255d9d63-0c3e-434b-932d-00f4335d2c13	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:06:21.715	PRESENT
540da17e-936f-49bd-8c8f-30b6e71867a9	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:06:22.009	PRESENT
41023822-707b-44e8-8d44-2ff259d5b659	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-25 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:06:22.297	PRESENT
48bd64dd-4037-4059-b327-95fa9827bea7	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:46.887	PRESENT
86ac4b26-323a-44b2-8c33-c747fc0e91ad	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:47.173	PRESENT
61f385d4-97cb-41a4-9a05-2f58aef4001e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 18:08:47.455	ABSENT
1887f99b-07ad-4d33-b3ec-c6740ee26044	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:47.596	PRESENT
d15dfda4-8905-48bc-9ee4-6e7208103c82	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:47.877	PRESENT
6032bb7e-3d32-4498-a7dd-00eb640e4a82	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:48.528	PRESENT
add42a75-19ac-46cb-827d-f4d2b298007a	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:48.811	PRESENT
0685b7ae-2677-4937-8f18-ff5154299b2b	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:49.094	PRESENT
a5ac9e02-c333-45e4-beca-15a9786fa4e5	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:49.377	PRESENT
10def57e-3e0b-4082-90e8-e7cd9681db46	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:49.665	PRESENT
5a468847-4482-4fd2-b411-1cfb8b87de7e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:49.95	PRESENT
49987a01-427a-4606-abb4-a947496ceba4	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:08:50.243	PRESENT
15e22933-5491-4145-afbf-aa01031a14ab	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:06.452	PRESENT
6170777d-baae-4b63-886e-cdc97d0e3c77	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:06.746	PRESENT
715773a6-1100-42f3-a2fc-eb126020e984	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:07.382	PRESENT
e0741df7-4b3a-428a-a41b-521ea6336d25	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:07.673	PRESENT
d0fb0ee1-c803-4b3e-ab74-9546895e16d8	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:07.962	PRESENT
85f8ff55-bbd1-47f7-9b3c-b7d0f279ef13	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:08.256	PRESENT
a2176ca2-6202-46e5-bc00-6ae6d5331358	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:08.543	PRESENT
0ada8a3c-5972-464b-9a56-ba8773d11940	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:08.829	PRESENT
abfab1bf-6a06-4090-9ae5-a0d1d233d345	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:09.114	PRESENT
f096d40e-adb9-4ceb-a435-8b2bfcdeb339	f07a33be-4a12-4811-ae83-2ec2a8ec2a30	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:09.401	PRESENT
09a1adcf-8993-43ee-8243-27aa4250fbbd	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:09.692	PRESENT
25568268-012d-46e3-aaf9-5774a62b10c8	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:12:09.981	PRESENT
c33dbd0e-3d2a-4696-bbea-aa59fe66df82	ac0b0334-d935-481d-a549-707fc4e88e42	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:10.571	PRESENT
1b32d109-f9d4-44b5-ab4d-97e6ea9166f4	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 18:14:11.145	ABSENT
7adb1d76-8a28-475a-adfd-a05363cfc7b8	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 18:14:11.287	ABSENT
4ec9c10d-3517-4a1d-8cd1-ab6f653c1dd2	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:11.781	PRESENT
ad2c9b9f-8c30-44dd-a5d8-f6e1f456313b	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:12.064	PRESENT
e1db175f-26b1-4744-9223-a192f01c7618	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:12.348	PRESENT
299c03ab-94c8-4aa9-8034-f3e887b0d8de	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:12.633	PRESENT
1edf6986-1cf7-493e-a3b7-395253083272	72b295db-efbd-431a-92c2-563bf30037df	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:12.917	PRESENT
3df38313-3829-4af7-af0d-911037b99a99	1d75c462-111f-4339-b349-5770636ed76f	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:13.201	PRESENT
4d047649-ca04-4618-9483-b88bc089966a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:13.487	PRESENT
1f652ac0-b449-4c2e-ab7a-53e8e71a3c09	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:13.773	PRESENT
d195fd4c-6f4c-4a3d-bf1c-b4d10122f14d	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-11-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 18:14:14.063	PRESENT
a1fd261d-64f0-43bf-90e7-fa05c79ff564	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c7a9cee2-a3b9-4d5c-adaf-e88ee9bf093f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
04f6bf9c-67dd-48d1-8e84-078bdf2637bc	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
be080c46-e486-40ae-8fd0-1f120d3fd16f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
07385cc9-d06b-4d38-af14-a95b812cf088	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1f775307-7fe8-48c2-bf36-7e7bdd8aae49	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d04911d9-962f-45a4-af94-248350761e5c	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
9766ac8f-5a89-418d-9d17-eb10261be881	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f1dcfe82-e302-489b-a6d8-828c37a04d16	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0ff3749f-e7d7-43a8-b497-81fcecda5f3f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
34ce627e-89bd-4880-ad16-4ad25666c8d5	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0f27fd7e-e86d-4e80-b4d9-b7fee4c96fcd	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
d0064f17-de9a-49cb-8769-bbcd755f949f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c6d68e6f-98b2-4eee-895e-6467d4904eac	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
140d020f-4442-47ce-b71c-5145719c9e2c	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
b8b6de01-7425-47c9-90ac-92fcb0b46c66	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d8fe92c5-da3b-467f-9ede-42f822354c47	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
5f848ad6-ae17-4e12-aad5-f85f21487b5f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3ea8b81c-d07f-4e23-b0fe-1a79cca350fd	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
4c34ecde-cbf8-4f4c-8f7c-8cb944e345cf	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
38c38dbb-40bb-4bfe-8273-72129f9eaa84	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
e32bb559-37cb-4d62-9638-1973285bf77e	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f822a488-c941-46ae-8157-9133b90e1bef	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0d09456e-535e-4ac8-8bde-2c2b9a8df59b	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ea0a2a15-3824-4959-a5ee-c7c1dbda72dc	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
eb54eb99-b2c2-496f-a862-0a4176312eb2	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
635ec919-a033-41de-b029-db6059e7b608	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
be164070-0eb6-4858-8271-90e01b0b3a9f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
04d343f0-c997-4fa6-8290-8a4fc8d1a39b	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0d3ae0c1-9272-4184-b06f-2a21e12d6fa7	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
6cd1c0fa-1591-4164-8661-d725b44c0b30	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
e21f0e9e-fce1-4f5b-8779-4e155d8c52fa	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8ba13271-b446-4fd6-a9ef-8bed62b90605	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
393eccd5-111c-4cd7-85d8-0fd88c9f5061	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
7e81ccdb-6c94-409a-86cb-0430f4fab16b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
44f200d0-f09b-4dc9-ba94-ed052805b367	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
97552485-f0fc-46a1-8348-d77e07468963	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b7a6ea72-039f-4e1d-aa92-e1c096bd69b1	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
e5e4f16e-afa8-44a7-a8a1-682f2e535a46	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
07c1c736-6c1d-4fd8-86ec-ba395d825633	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
557a8816-5a83-46b6-ab14-dc2dc9f5e323	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3c639ddf-2913-45a9-9d6b-6658e73dde0b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
7bc02da4-0714-4a73-a6cf-5b7cce35e5ec	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3d9d4e38-35c4-4689-8bc6-b5440e2e73ba	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b0f82169-e91f-4bee-8f4f-ee4dedaafd2e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1fa4caf6-447d-450e-8cef-429e09736eb5	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
bac182b4-d63c-4c34-b492-fd5b2e62dbcf	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d653f68f-9ea5-4660-89d9-764ff1017aa6	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c40e3da6-5889-4cb7-bf83-c8170de1e6f5	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
d392fced-577f-421e-8b89-20c57321cb50	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
4dcd97b9-89d6-4bbd-9763-3ff08e6cd0b8	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
6e5f4edf-3624-45c9-83b9-a01bfe2cc09b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
00064cad-984b-4a6c-adaf-91757037a706	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
86130700-2c6d-4f48-bee6-0ec4d76f0b14	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3bae07d4-5621-4023-beb5-3d925b21880f	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
9121d0fd-9480-4054-81f7-ac6ce6dc88d3	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
63f6861e-9cfc-4144-9e16-03e0defff500	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
406129ef-7979-4421-bbc8-2e1e183aefc4	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3f7efc7e-115e-4314-8836-ea7b509749f2	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
27d0f934-9105-4833-a230-4e594c60125a	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0d6bfea3-0f02-4d44-9750-b6e0259b3b43	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
99bd4d5b-2fe5-4740-81f6-83b2e41ef568	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b58dc70a-785d-4b3f-ab33-f1e178ca157b	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
44ab8a93-c65f-4082-83fd-656275bcbb46	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
659548c8-8db2-44c4-b431-789c5382327c	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ccc0e67d-ca9f-4f4e-b699-618fc25bd717	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8c6ce59d-2363-4093-8a83-486bd5830d9b	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
95b76416-5fb4-4832-992d-52453f101ea5	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d459a5cf-4e59-4442-9b52-f6cebf7cda18	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
fc0275c9-2986-41d5-bd5e-6a0f34a794f5	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b3370640-1707-4ef9-8ef4-a0d756eb1366	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
1e3fb9bb-7210-40a7-a4a4-e153375135d1	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
8095f3ea-d5f6-4713-b1d3-65da6b4e3749	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
f96e4b4c-5e69-44e4-852a-6fc1186463b3	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
65b3820a-9a29-4163-8a44-f760c09a50e7	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
5b36f9e3-15ab-4c58-aa5a-d655bd26023e	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
6266ee83-b130-4b57-a987-dd9318fcb138	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
73153a87-1049-455e-b005-8ae7696baf2a	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
bcc0b11c-1969-4cb3-acb3-1b0b9a5b3d0a	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
985ebf2a-4a07-423a-aa2b-91c8e1e9ffe0	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
a043d012-eee2-4898-a8be-011ef3bfb527	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
5e59be7c-dc13-4a08-b2d4-5fb8c5d35d9e	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a7a1e2b6-2718-493e-98aa-e465772501db	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
21f15d34-8131-40d6-b7c6-0efcc7f2be9a	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f7026a3f-8bf7-4d25-a63b-5da8e3650183	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
57f55d2d-3dfb-4347-a5bf-e497ebdbb95d	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3a476b93-773c-41fd-b1e7-864dd673d675	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
55fa1f56-1da6-4cfa-8745-750e2331c442	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
77121fbd-e1d4-451a-8298-92f6efa16cbe	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
076acf3c-d588-4a21-96da-e05995f6d4c9	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
fa26c959-1788-4e99-9aa7-18e4dfca0aab	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
21f393ec-1b17-4540-86f8-44b4787d4ce0	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
890014cb-d560-45a3-9329-bb6a5e812405	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
723110eb-af3a-4b6c-9935-8136f3fd61c0	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
72404e10-3577-41de-9ef0-8d5d82e01cfb	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3bc42597-971b-4033-a985-fe60894f394b	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
61a83c7e-19ce-419b-be63-aa2974d881d4	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3bd56779-793e-42cf-bd24-9fed34a844ad	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
84998973-64da-4d7d-8ac1-c4fb5cbaf5d3	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8516ec63-6167-4c99-99b5-7340c0ba1faa	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a718e117-dce0-4223-9b3b-00f88839eb6d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
14e7734a-731b-4182-9ad0-7445423b3d6d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0a30cfc4-81fa-4300-b63f-e3cab59d12bb	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8e6d4ce9-f58f-4e54-af73-60f228c23a63	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
5719c50f-40b6-42ed-a677-61fed1850214	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d6686ac2-fadb-4025-a2ce-d03ee98ce19d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
564eced7-31e4-4519-8073-db408021da36	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
18c1f8e4-7e27-456d-9922-ae1a65f06a7e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8583e816-7d5c-454e-b314-8f4975c061b9	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d63e8630-1ace-41f1-b70f-662e669878c0	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
b5fbcdd1-689c-436c-b654-50fbb93a3e5c	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
ed91293f-0682-4f8f-bb5f-a1dc678b36bf	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
530c5b3f-5741-477d-8c51-710efcde8c09	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	4	258.0645161290323	129.0322580645161	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
0d78ec3b-475f-431d-b752-62a2a066b447	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	0	258.0645161290323	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
3531f33e-70b7-471d-8f01-739f1a997c59	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d2a752b9-6df0-4f39-8bde-8465b510a90a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
2274ccd3-c85c-46a8-8904-2ce04270e617	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ea9df6db-eadf-4249-9ca6-424e1fd9931e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
51e490d8-4716-4803-9964-6d528599afa0	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d50febbf-328e-4e7b-adb8-e50101bd196d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
59810c20-9f4c-4328-b68c-dacadc705c3a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
68a384ea-5170-4a03-b33f-37963f29a05d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1a2492fb-6316-4769-8da4-47b1ffc17b33	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	8	258.0645161290323	258.0645161290323	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
2f085bca-dcf3-46b1-95c3-6934f54db1a8	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
81ab559f-82bf-451c-8653-93c92727bb76	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
531bdde5-c0b3-4e98-b6c2-86f8738e3069	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
17329fac-8452-4e3d-ae8b-6b60a0c52748	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
4b9d4fe5-9cc0-484b-8dd9-4e0462ac0d56	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f69c318c-bfad-48ff-b343-67897a48187b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
8e49f817-0d4d-4f0b-ada9-d89c03562740	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	0	322.5806451612903	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
ad4ca8df-1462-47b1-9f6f-67377d552dfe	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a7cfeea1-f98a-43d4-91be-69afd3038702	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
fc5a0eb4-6124-40e5-bbe0-8bc8b1cffa0e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f50ed307-9b0f-4836-9841-cfee7888666d	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c53b830f-54ef-44f2-804a-d045810ff381	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	4	322.5806451612903	161.2903225806452	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
ae2f9702-782c-4241-86e7-3b8fe9e51f1d	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	4	322.5806451612903	161.2903225806452	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
274de4a2-52ae-45c4-abad-bd4132abd669	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
cf0fab69-fd75-41d1-8353-7eca9fb366c3	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
0c1a786c-3512-4505-a980-5a5d29f16f6c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
7ae1dd35-460f-4e7d-9423-5a7109f09513	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	0	322.5806451612903	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
985e14e0-a865-4f00-b058-28996742aeb4	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ba6c3eea-e1db-413a-b2ab-83c6e80c2aba	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	322.5806451612903	161.2903225806452	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
f54f2ec6-1e5a-46a6-9f76-8f116d0ae390	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1cfa67f8-254d-4573-a6ea-7b941656572c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ef1b1752-7614-40d4-9f1c-9feb60aed4d8	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f6e5d85c-9221-4a84-bce6-8728a465ee51	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1adbcd29-1964-48a3-9e60-634d0598f2e4	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
53798d81-eeb9-4bd1-aa55-804c2f787b6b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
65d09cbd-7035-48ed-84fa-4165cd42a693	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1b15c0e1-81e5-487d-b25e-864be5389407	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c05f2ace-0b2b-4525-9c05-736de7fefabf	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
77610542-2922-40ac-9e4b-afa8fc40ec55	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d8245993-d71a-47c8-8c2e-1fadb6c0cbd3	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
62fdffa7-77b1-4fec-a785-0ecb8d6b48e2	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	8	322.5806451612903	322.5806451612903	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
dd7bb0c8-ccbf-401c-ae50-729ace9d0688	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
4b433479-1e23-4a71-967c-913cf70c1a1c	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
1c7a4a39-820a-4ef8-8def-6d9cc8430537	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
bef1878c-b199-41cc-8458-c98b05736268	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
436b45ee-d4f2-486c-b9fa-366540531a97	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
b6d29583-1c5a-4258-b75a-3b69e93b5394	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
85d86b70-6ab1-4862-b708-45cf3de8364e	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
3e571b7a-7b7c-48e9-9f63-5506d9271376	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
7fb03261-8317-40f2-9880-4c2a4d0d6e58	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
57d649e5-5ac7-4404-b378-748ae5b64cf4	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
f7544956-1a8f-41c4-a7c1-a225075b1374	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
673e8a60-82df-4751-a125-fb21f82230b6	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
42869eba-b6d8-479d-b641-cc9f50a073fe	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
53e30f03-e72f-4864-8d56-011fd37f53ff	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
02d8aca1-c1a2-47af-8519-9f20afb51f6b	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1f26aa22-5691-4822-9b74-f7e27b728099	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
a949ad27-5128-4917-bc2f-c4fe1011b64e	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
7c0714b5-a2ea-4a9d-b517-081176ec3319	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
4c09465c-5437-44b7-ba79-b4b0c71e8e6f	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	290.3225806451613	145.1612903225806	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
ff2b4fff-d75e-44b1-9afa-17580263b321	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
8441898f-5ed8-42a7-94b5-ee45f6acf441	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
2882228c-6bab-4ece-b66d-f04861d71fd9	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
4d42173e-7aab-4943-b921-a6a5f3e11996	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
cbbe6e42-1825-4010-9c37-3b9eca82e260	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
f58868ab-b018-4976-ab6c-44a20cda61ae	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
88ad41e3-c004-4cf7-996d-20545a919bc1	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
ced93b73-8b44-4414-913d-fdf83368143d	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a3e5eafd-695b-40bd-9910-4ff0f35b6cd7	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a34abf2c-2fc5-4ea5-8eb5-ddd999c49cc9	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
e48e6fb0-940f-4cd3-b7b8-d39ae56deee0	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	4	290.3225806451613	145.1612903225806	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
cd1ec78f-8743-4b4b-a023-a0dc4769eb94	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
558e4f31-ece4-4c23-bade-4b48f1df4438	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
84d37a4f-4a17-409e-853d-526aedbdabee	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
309b41f7-2c8c-473a-9bb0-f1b3e36dd105	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
9e6b9415-40b0-4354-9b61-29e915dd6ba3	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
3fbb21f5-0f6c-44d0-a4b6-d972081effac	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
325080cf-34e1-40c3-82a0-5ed1a4dcbb00	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f37fb114-3370-45eb-b90e-1141cf453268	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
a822132d-7547-4986-b9e9-5116fe3cabfd	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
bff1ea45-0257-49a7-ad81-d0de241d452c	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f3a5bdf0-94dc-45cc-b0a6-19f392d04f5e	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1aca689a-5305-49a3-9f52-35490ba01979	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
69136ede-1893-45df-9b66-f636d8bea136	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
027a5931-8338-4584-adb0-a08782bd32ca	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
debee53b-e544-44c8-b6b3-45b4b82d1b3e	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-14 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
99b78532-0885-4e60-8663-966b4a67ca61	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-15 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d4b1b657-3318-42fc-b547-246cd16fdc7b	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-16 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b0024e23-ab91-47be-8977-c353c4efd8ab	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-17 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c9b8bf9c-adc9-44a1-b59c-a53f0ff57270	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-18 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d4884afd-e061-48be-b44e-9a14b44fcaaa	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-19 00:00:00	4	290.3225806451613	145.1612903225806	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
212ba843-0a2a-4ba8-b71f-ae4be00e7c71	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-20 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
949aa654-1176-44f9-970c-251f3c0bd9de	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-21 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b96b8698-fea7-4e2f-8964-2114b4ba0605	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
9623df41-5fb5-41b4-bef2-44e3607276b3	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
e5bdf5be-e7b6-4d21-a199-6655ae234c01	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
4e810c2b-0c9e-4620-a853-67f04bd56e9f	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	290.3225806451613	290.3225806451613	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c81082f5-6101-40a4-9758-97381ec419f6	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
beced2fb-1c5e-4d7d-9f76-4dc98a32b8be	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
b2de4bb2-c4c9-43a3-b109-8d6e64987910	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
aa97efc3-2523-4cd2-98b4-aef7978e51ef	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
566c10dd-62b5-40d5-87a9-a9e0b3961fc0	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
1d0890e0-8ce4-4685-aaf2-db4fb36ef8a3	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	0	290.3225806451613	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
f4da669a-1160-44e3-88eb-7026a4524168	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
acc2d1cf-f153-47fd-90de-352fe2e65a8d	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-02 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
51ef329d-b938-4a20-b6d0-59149baba791	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-03 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
efb3ed62-2dfe-48fc-902f-79a93c92d920	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
aa0c4a9b-9c59-4fe7-9738-59deb2980545	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
537925d6-596e-4458-8328-5a3461679c56	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
2fce48a1-c856-4bd6-b1fc-bc32f9d6c9b7	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
49754a97-e0aa-4f83-ac3c-a0cadc315893	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
c93c79d8-2c76-41ab-996a-5b4c71f33699	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
52ff6fd4-6259-499f-877e-4c67ebd48c1c	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-10 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b85b2356-717a-4e72-9265-209aab7aa1af	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
b8717d24-e73c-4170-9bac-d36c15e858e9	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-12 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
75dd8c5f-0796-464f-8a9b-0f1ae80a7cca	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
7a954523-02a0-44a9-8279-8ed04b2106a5	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-22 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
6933dc10-344c-4c0f-a7a0-09eef18cffa3	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-23 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
d80afa68-0465-4161-b03c-d7bc8aee3eea	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-24 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
1947b4f9-073c-4ffc-a682-4a72234d3a37	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-25 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
54cdaf51-6b2a-4522-95f7-75dc4e14e075	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
9246914f-6d29-4938-8273-1eb666649417	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
f645c259-f28d-48f2-bf5a-7d1bb17b3199	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
bd7c0570-7050-4c0c-a7e9-f4b9d233f6fb	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-29 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:01:06.517	HALF_DAY
f0486bc1-fc8e-4d89-a4d5-7a36b036ffd8	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-30 00:00:00	0	400	0	0	PAID	Attendance: ABSENT	2026-11-28 19:01:06.517	ABSENT
cf6220e9-2924-4e72-ad4a-4b98825d1dad	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-31 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:01:06.517	PRESENT
63de71c0-817a-42b5-a9ef-884655bc2538	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-01 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:14:10.792	PRESENT
e66f868d-c631-4387-8b90-821cb5c46487	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-04 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:14:23.079	PRESENT
aa33f8e5-cf94-4d77-a5ef-73b5b5726414	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-05 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:14:32.205	PRESENT
176a4aef-ba81-4dc5-9224-8aa69b616bb4	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-06 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:14:42.085	PRESENT
dcee20ab-8f1e-4d42-a81a-51b96ab37fd3	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-07 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:14:52.622	HALF_DAY
7eaa90ac-bc19-49e0-9522-4fd7ad9f3c96	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-08 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:15:01.753	PRESENT
feacd99a-67db-4a19-b510-98ac6bd8b05f	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-09 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:15:13.937	PRESENT
62b216a2-0ea2-4127-8ace-31ed934dff48	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-11 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:15:30.888	PRESENT
186f584e-27ce-4bab-9449-e861fe42399e	868da8e2-a0bb-4252-aeb5-38488f7c958c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-10-13 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:15:40.916	HALF_DAY
37fad2b5-fb80-4ac6-8b38-8c3621fee490	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
356b08e1-ebcc-4e98-8fc9-d5c51472315c	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f9fe00bc-62a8-4726-b3c8-e0cf998232b5	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f1c884e3-558f-4b7b-b816-4bb102ee5571	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
3ee80834-d1df-4a19-b4e3-2896c003f340	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f66dfbc5-9e88-4256-9a16-52bbd3117a06	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
03fc1d6a-3877-4943-a768-46c5b12bf786	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
18c91115-ab4e-479b-b501-8627cd4a6d3b	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
d0ad9a48-1ea9-43cc-a7d2-dff45ed63ee5	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2ae6dda8-2f02-42e9-a7a7-621bb0da77f2	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
150ffe09-1323-4fa2-b2fe-63688649f393	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
54f0718f-cf54-4d9d-aa9b-a6f4253a3da2	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2fd13d86-0112-4103-944c-e5f89110a83f	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
29e8223a-9262-41ac-9187-23f613c33350	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
6b2c5f69-1320-4841-bf4a-d41c1e107ced	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ec89598d-fa3e-4f5c-8036-7e7328937326	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
36fb921a-514e-4e86-ad8f-9b935eb730b7	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
1056408c-7353-4d40-990a-fda01cfd3024	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
74bf6d50-7e49-4aad-a81d-a1a09d694ea4	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
019717e4-0ab7-40a3-ade1-3826c529b36c	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
aff125b4-607b-4094-8367-8fead2f25adf	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
da09b568-6590-4354-bf09-f288d0282cde	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
31b7b9c7-a84a-413d-b838-ca4aeff7c2fa	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
47cca878-ad0c-4a1c-b6c4-06c3ea541280	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
7701d60f-7ff0-4024-8ad7-57e140cbc164	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
f2b9857f-b7d5-4f90-b377-43094f4bba5d	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
352c3789-3274-4fa5-891e-c3b0205e6046	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
706da6d3-ed77-4b83-80b8-17bb37acad2c	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
4e241693-0cee-40fc-a6c9-16ce2e862970	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e4490fc6-1ecf-4112-b9bb-2d112e8f821a	2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c93280e1-4b9b-4d4d-92bc-0ef3bd115fb4	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
0ef4817a-4fdd-4ff3-8c79-7ceb7cd46853	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
fdfa85d3-e5f5-4508-b4a1-4c7a39584a14	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
75e4e2fe-0ee5-4a43-af44-3b18844cb7bd	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
e8790c51-e4ff-43aa-936e-c6c90341e913	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
366737ae-4c6b-4b44-a60a-a3d1a77e2ffd	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
42801b65-ab8f-46b8-aab8-8770e81e9afe	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b839ff11-e51d-4a2d-819f-2a7ef81efd6d	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f4cdeea7-2af3-4b94-a776-e1ecf48902a5	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
896690ad-fb09-434b-85d7-9ff440062089	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
5857f5c3-3cf0-48ae-a340-080d055d26a6	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
09edfe69-8011-4020-a454-25cbf00bca93	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c4a023bd-7b91-46d6-ba45-d8392a2abe05	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
54fa4103-ddb5-4610-b2b7-dc01a382699e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ae8ddd27-fb85-4820-9c2d-d91c00f4d75b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c600ab62-6971-479b-8e09-99e45a49c26e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b7bca0a2-e2ea-410b-8b62-6d0b846443d4	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
1e4f72d0-b772-4ebb-ab7f-d8fa3e7cd087	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3a33b670-2049-4fb7-af99-6607157503eb	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
07cd10b6-3e82-40b0-94f5-5329686f33ea	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b9a68fc6-73ed-4803-a7c6-f77db9466747	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
231ca0ac-7b4a-4cc8-a0a3-00920a0bb510	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ad590a03-12f1-4fdd-9dd6-814dd67b37a3	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
9f34bcf8-334a-45cc-b010-c0cc88bb0347	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2226215a-bd9f-4eb9-a08f-1b5733047f56	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
6c0319ce-252a-48bc-9bb2-a5467341571e	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
1d5d42cd-bf22-484a-9b3c-dafaeb1ec28b	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c3e054cb-2574-4453-89ae-835cabd57eb3	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b8ba3a78-61a8-4d48-af19-608acd4bcf57	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2537edb8-0b3b-43dc-a0bd-32b15ffaecdb	cc219252-78ef-4efe-ae13-be1d7fd70a9e	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5f6ffbe6-6720-47cf-b3f2-40f303d6b407	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
bbc5ea6b-3937-438b-9aae-2faf2cea216a	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
4688863f-0127-439b-8e3c-c100d447e9a7	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
6e53c2ad-5c45-4f16-830e-8e5e0b23c358	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
04267173-c615-4bf7-8331-8570f3704971	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
dbd0aa49-69e1-431c-87b6-3bf6fdc05e03	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
98008e4e-59bc-4583-ad36-777a8b85c272	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
52749d7b-347f-4a08-810b-7070e6789cbe	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
859aab26-c1fa-47a6-8cdb-e3113f14d1d9	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
1517207b-a4e4-421a-adea-873ee2ca9458	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
58c7eeee-3daf-466f-a23e-caf057bd024d	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
1af1d59b-fc34-4fc8-9865-a91e3b0c2242	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
0367ca75-c118-4f51-9ebe-9e503d484ba1	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
a76ca9c0-79a7-4fd3-a244-321e19b92ba6	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
adc4ad91-ada7-4f2a-9fb2-1a9164c84623	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
eea111f1-abad-4f80-86af-772b73b041bc	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
2c272bb3-c0fa-44c1-ad8c-3112e99f4579	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
870f1344-cbe8-4ca3-a0e8-ed8535145243	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
feeca6cb-ae06-4fa2-ae61-4520f5fa7569	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ba60c0e8-3208-4292-8f55-7778fb77b40e	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
e51378c6-48d7-419d-b527-90642c830489	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
9cf93c9d-118e-49b0-ac8d-9bdd46664a32	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2ab1e460-a3db-4f8e-ab11-f5ddd7a63fa7	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8248e612-759c-478d-afe9-a7ead586d475	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
dc9cf642-8798-4046-a9d6-b3d1307de20f	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
4153ebe2-8dc3-4fda-9de1-3319b403e0e6	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
37194aa2-31c1-4c42-8427-ed378cafbbcd	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
0140d1b2-a62e-4bf3-bf2b-6966d0d8ec3b	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f08bfdde-fcc7-470a-bcf1-b4219d70d12f	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
49fe19ab-941c-43cc-9247-c310cbb6ed10	ef6fc266-1cf2-4715-836c-8866c40982e5	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5f1c6837-77c4-40ca-8616-8cfd886b889a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
973ae873-c4d8-47ea-a473-079b3487005b	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
f801def0-2e7e-4bc1-972a-44daf57c577b	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
3899dc0f-06d6-4cc0-a493-ed14a5219081	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
42662572-53aa-4024-9258-2cb94c1093d6	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
a7ca9f1b-ce70-4c33-ade2-94bfa12a0e8e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
cdf337a3-9187-4e1f-ab77-f97237317462	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e949621d-4738-4597-a05e-85de0b608a19	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b19f7d49-481e-46d8-9000-fa75c63a6b1f	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
66a71cf6-c7e0-477a-a4da-c252619c8965	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
9a9fa721-6932-49ce-b1db-2611298786bd	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
4e49fdb6-6b13-40cf-b5ed-b8aa651b803d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
e46d65af-4d7d-4209-bb2c-0a81e2dd8525	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2e89a05b-353d-452f-8e44-73045b105892	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
36368553-8291-4dd7-8efd-10b92e9d2ff5	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
dcb07854-d558-4639-b45d-12c837ea6d6e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3cbae774-36df-4a55-98a6-dcddbc3236c8	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3a8deb4b-f87a-4021-92e5-13a613c0758c	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3f221573-c77d-4cad-9daa-d73305c12c77	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
0e9f9caf-03a4-4b08-9264-c9b6adb3f61f	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
ac9c553c-58d2-493c-8da4-49070b97064a	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
55614073-b25b-4967-9f93-654756953090	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
657b2e36-3783-43e6-8aa5-feb5889bced7	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
970197d8-0df1-4255-9da9-e54cc38703ea	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
baa2c4f0-7e5e-4ddf-9bcd-1b8df12d8451	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
90965811-d806-47d7-b93e-d20cff24c07d	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ae2affc2-7c6f-4d3b-8342-b1c4c72bc59e	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	266.6666666666667	266.6666666666667	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
0cd576c7-d007-444b-9559-a4a81cae2164	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	4	266.6666666666667	133.3333333333333	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
17b37cb3-4b0d-42d5-bae3-2d166f830170	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	4	333.3333333333333	166.6666666666667	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
75749c7e-be56-4a5a-967c-5c4aa8299dd7	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	0	333.3333333333333	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
106d1127-9c99-4af8-8188-3a17f432d44c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	0	333.3333333333333	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
2aed925d-eff6-4247-bb8f-139fc9344483	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	333.3333333333333	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
22990b97-acb5-4e75-8357-4046fc99391f	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c7a41b46-cff9-4ddb-9b81-17c346d5ed6b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e6263a56-1ae8-4331-a6e3-b4db80899e7b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
36691073-1e28-47f5-a040-49c383c2a05b	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c864b7bd-d4d1-402d-a52c-a45dab432fd4	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
55db9cd2-0cb6-402f-b738-2e8a9e1615c5	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	4	333.3333333333333	166.6666666666667	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
9d5452d9-6d12-4bdb-b816-c1838d7ee38e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
6e435a16-1685-49f0-a7bf-0131d3c96dc3	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
4e887612-c744-4705-9bf8-fb21a7f30c27	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8096b86e-1c38-4dcb-ab76-d4798cc8bc04	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3d76edd7-b32a-4c61-b6f5-8924c272351c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
a7bd1039-e6a2-4117-9cb0-ff18e949f469	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f52874db-bebb-4052-b75e-94429d12dd86	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e7e7c776-68d3-4f1d-a2fd-2d8a46aa55ff	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5ef53b08-4c71-4fff-86ee-82a5d4b21f57	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
cf99596f-af83-4b22-8abc-b889bd38ea46	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
a021a4ea-595f-46c5-9514-7f316a0a5d1e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e9dce2db-6554-445b-9c06-6ce090313a9c	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
be6afd99-1383-4bea-a55e-5601b2da4295	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
950aeb93-6dce-4758-9cc6-48b095f7adc9	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
bc88151a-2cdf-41d6-856a-f1ae66c27be7	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2b8f373e-23e2-4468-a3ef-cf87cde4465e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
6ea27a35-b0a4-46d1-982c-6b84d138235e	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
545dcef7-b971-468c-9785-35b794162663	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5807e25f-1e70-48fc-b33c-43247539f883	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c92964c5-b188-484e-8878-78f3b021d4ed	c91d7267-4611-4606-8318-e05f203567d7	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	333.3333333333333	333.3333333333333	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
27b64ec1-5ca5-4379-b297-a48d02590774	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5cb95261-1bbb-4338-9d74-e32a599fca61	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8c2d884d-818b-4a72-bc97-81c92d8d2ca3	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5ac23a49-c17b-4d26-8f28-dd9fd0aaeb21	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
71646fc1-492b-4c49-bc66-8df1ea700cb4	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
5eb821e0-0bae-46f2-9b1b-a2b184312111	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
3c14b3c0-d88a-4905-8588-6bae2053ccb4	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
36de6ba4-6721-43db-b31e-9ed577204f49	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
7e8b1f71-1b79-4b22-a1be-cdd3fa14e80c	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
2ba011b4-0169-4a5e-9336-2e75c9ae02ac	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
7fe66882-2d82-4009-a99a-bb2d4f461344	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
790579bb-9d49-41cb-9f3f-1459f65f88a8	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
77125830-dac7-4e37-ae20-db16ef678acd	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	4	300	150	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
eb68350d-3590-45f2-9151-f2eb9cb4a2d3	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
538825d5-65f1-4ba6-b056-f8a97312d085	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	300	150	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
209239f5-6b99-45ca-9d0d-637736069395	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8fe49838-9a75-41f6-8e2a-612a57246cec	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
cd9f0d85-6fba-4c23-a332-c4b5a0deba62	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
7d8f1128-a1a4-43cf-928c-bd0aecf8af69	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
45bff331-8815-47ff-930b-2cd7c64ba04a	6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8a4ac4a0-8bf2-4045-bd49-1ee59303d91f	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-01 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8a14e30e-e4b7-47d2-85bd-eee8a9faafdf	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-02 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
4f0c68ca-3ed3-4037-ab20-e0c01aa8469b	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
09e8d008-42da-4cad-be36-1da3d94f46d3	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-04 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
6cce4bbc-d18b-40b2-a4b9-59a36cc20015	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-05 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
b4bc1ff5-358d-4d89-abec-6c715de5b89f	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-06 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
e085c496-101b-427a-a0e4-f0a9fe1158ed	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
5b9ff507-c41d-4b26-b0c4-1c06a0c86115	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c52e5c1f-5f87-47d0-b0f3-c5c527ae7ba7	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ebbdf9a3-0ce9-41d0-a596-3b3e32fef4ed	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
341d9d62-89ea-4ec2-a992-04be1a4f19ce	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
06c027ef-7bb2-4564-90a8-36862cc65116	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f19a2ed5-5f8e-47fd-80a6-f7c34b1a14ff	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
9cad298b-df39-488f-9c9b-d382cb76bc9f	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
b02f51a7-7030-406a-9b23-9ed803e29c56	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-15 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
0ef983b5-cd64-47a8-9b38-678f2a518161	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-16 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8e870d76-a0c8-43bc-b4d0-5831a382bcb0	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-17 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
55918381-d86a-4595-a6a7-25659af53a5c	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-18 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e99ee497-e416-4299-9e62-f64bf98863a6	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-19 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
e54d928e-55a5-4f0a-a030-93685fcc9fde	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
744958e6-e47c-44f6-8bf0-9ed3f2b313cd	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
7275938d-1ee2-4a79-86cc-afdd4798c4c4	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
a6a07e3c-cfa3-45dc-abdf-dda7d608e889	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
ce4edff9-d032-414f-81be-49bd64a58d73	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
6257f1d7-1267-471d-bb71-fe2c741c4a9d	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	300	150	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
5aa95207-2bd1-408b-a577-027044d07210	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	300	300	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
952ad53e-5d6f-4939-8472-05948ec9a587	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
47a3aeca-18ee-436b-8d44-65650be7897b	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
6393bbaa-fd3a-480f-b22d-b8e3df04df4a	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
aa2df3ec-8987-49a6-b922-09b4999ccd43	1d210165-7e88-4add-9401-d6c9c77fb3c1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	0	300	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
47a4da7c-2563-4f37-ad50-a8260989baed	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-03 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
64a17de0-0aea-4f79-b469-f6383af6541f	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
1930d05a-3adc-43a5-8988-44d3d0cd36f7	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
b03ad899-5e17-4572-aede-12a96652bd6d	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
9f5e5d84-c596-4d7d-8b29-49dcce87a564	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	400	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
35a71783-c8f7-4574-ae59-378e001e66a6	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-11 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8df3d1b0-a7e6-4700-80e4-a32062ab70a9	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-12 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
20e83c5d-7f7b-4b70-b58e-44a16653e422	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-13 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f75fd18b-b84f-4c89-bc52-18ed38de9dbe	ce65aa99-5824-4047-a9ff-1fb1dd36ee65	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-14 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
c1c77d16-35c4-4baf-86a4-5fe5f11d1dbc	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
36da43b7-2d74-4e2d-a550-f56171432856	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
67dbf96a-5106-4f60-b819-3391d0418bd5	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	0	400	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
b4df33a6-4674-4db0-bad6-23007abaee93	fce9e264-242d-4d6d-86da-4e8a2fb241ed	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-10 00:00:00	0	400	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
a74f6ba8-9d00-412b-8dc8-17cdc727a6ae	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-20 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
8f4ed433-b17e-45c3-a53a-d8e260b4d4ab	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-21 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
9e7689da-288d-4a1a-a073-7069856b6b30	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-22 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
efcad2f8-18a4-4100-91f8-d154f1ae7fe3	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-23 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
89d9edb9-3d8d-4dc8-a916-9ee0a2d1c15c	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-24 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
16875495-9084-4fc9-abf4-b936ba527492	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-25 00:00:00	4	400	200	0	PENDING	Attendance: HALF DAY	2026-11-28 19:21:32.414	HALF_DAY
eff5ff37-097e-4a9c-8e3f-cce7a01c17f0	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-26 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
f1bdf0bf-b6d3-4522-bb1f-85244204ea26	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-27 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
42e35d7d-8e97-4f83-a0be-83584186f69a	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
24062102-1c66-4e6d-af7a-035f20dfd9a8	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-29 00:00:00	0	400	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
a71df60a-4871-4ba7-b757-9e187655d3f3	f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-30 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:21:32.414	PRESENT
10d222c4-c541-4f31-b82c-c9a4e369a442	beb4da3b-66cb-4b11-b195-61a07fc1472c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-28 00:00:00	0	266.6666666666667	0	0	PAID	Attendance: ABSENT	2026-11-28 19:21:32.414	ABSENT
bbfa5df3-4c36-44c3-ba8f-90c52f335f6f	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-07 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:30:08.269	PRESENT
e9c138e6-df49-4342-8a7a-f26238d397a2	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-08 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:30:22.46	PRESENT
17b72b32-5589-411c-baf7-20115845dc89	daca4ddd-871e-4279-9628-4068a996dd6c	352e766e-dc87-4617-ada3-3f8b0b02e40e	\N	\N	\N	2026-09-09 00:00:00	8	400	400	0	PENDING	Attendance: PRESENT	2026-11-28 19:30:31.675	PRESENT
\.


--
-- Data for Name: LabourPayment; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."LabourPayment" (id, "labourerId", date, amount, "paymentMode", notes, "createdAt") FROM stdin;
\.


--
-- Data for Name: Labourer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Labourer" (id, name, phone, "workerType", "dailyWage", "emergencyContact", status, notes, "createdAt", "updatedAt", "monthlySalary") FROM stdin;
2c34e811-c2d6-4fb5-a05b-82a22fabd0ab	kusum bai		PERMANENT	0		ACTIVE		2026-11-23 22:26:08.038	2026-11-23 22:26:08.038	8000
ef6fc266-1cf2-4715-836c-8866c40982e5	soram bai		PERMANENT	0		ACTIVE		2026-11-23 22:26:26.92	2026-11-23 22:26:26.92	8000
cc219252-78ef-4efe-ae13-be1d7fd70a9e	gayatri bai		PERMANENT	0		ACTIVE		2026-11-23 22:26:43.568	2026-11-23 22:26:43.568	8000
beb4da3b-66cb-4b11-b195-61a07fc1472c	rajmani bai		PERMANENT	0		ACTIVE		2026-11-23 22:27:03.019	2026-11-23 22:27:03.019	8000
c91d7267-4611-4606-8318-e05f203567d7	sonu		PERMANENT	0		ACTIVE		2026-11-23 22:27:35.37	2026-11-23 22:27:35.37	10000
6bf2ee6f-9295-4a0d-b136-6837d3fcdb0d	bhabi S		PERMANENT	0		ACTIVE		2026-11-23 22:34:35.394	2026-11-23 22:34:35.394	9000
1d210165-7e88-4add-9401-d6c9c77fb3c1	bhabi R		PERMANENT	0		ACTIVE		2026-11-23 22:35:15.139	2026-11-23 22:35:15.139	9000
868da8e2-a0bb-4252-aeb5-38488f7c958c	kaku		DAILY_WAGE	400		ACTIVE		2026-11-23 22:35:32.834	2026-11-23 22:35:32.834	\N
f6ee8bf6-12a6-4581-ac0f-fdc0ab4043b1	golu		DAILY_WAGE	400		ACTIVE		2026-11-23 22:35:45.349	2026-11-23 22:35:45.349	\N
ac0b0334-d935-481d-a549-707fc4e88e42	Betli		DAILY_WAGE	400		ACTIVE		2026-11-23 22:36:06.383	2026-11-23 22:36:06.383	\N
fce9e264-242d-4d6d-86da-4e8a2fb241ed	madhu		DAILY_WAGE	400		ACTIVE		2026-11-23 22:36:58.516	2026-11-23 22:36:58.516	\N
daca4ddd-871e-4279-9628-4068a996dd6c	kamni		DAILY_WAGE	400		ACTIVE		2026-11-23 22:37:07.122	2026-11-23 22:37:07.122	\N
f07a33be-4a12-4811-ae83-2ec2a8ec2a30	roshni		DAILY_WAGE	400		ACTIVE		2026-11-23 22:37:27.061	2026-11-23 22:37:27.061	\N
1d75c462-111f-4339-b349-5770636ed76f	rachna		DAILY_WAGE	400		ACTIVE		2026-11-23 22:37:40.398	2026-11-23 22:37:40.398	\N
ce65aa99-5824-4047-a9ff-1fb1dd36ee65	pappi		DAILY_WAGE	400		ACTIVE		2026-11-23 22:37:50.712	2026-11-23 22:37:50.712	\N
72b295db-efbd-431a-92c2-563bf30037df	maya		DAILY_WAGE	400		ACTIVE		2026-11-23 22:37:59.035	2026-11-23 22:37:59.035	\N
\.


--
-- Data for Name: Machinery; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."Machinery" (id, "farmId", name, model, ownership, "fuelType", "hourlyRentalRate", status, notes, "createdAt") FROM stdin;
\.


--
-- Data for Name: MachineryLog; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."MachineryLog" (id, "machineryId", "farmId", "fieldId", date, "hoursUsed", "fuelLitres", "fuelCost", "maintenanceCost", "rentalCost", notes, "createdAt") FROM stdin;
\.


--
-- Data for Name: ProductionBatch; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProductionBatch" (id, "cropId", "entryDate", "transportCost", "hamaliCost", "commissionCost", "createdAt") FROM stdin;
00d2214e-306a-4201-8818-140a91f2ac7d	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-15 18:30:00	0	42	566.94	2026-11-23 20:31:55.235
13c0f809-aa58-404a-a548-9faded9b75b4	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-17 18:30:00	0	90	1368.8	2026-11-23 20:32:17.655
5f489191-eb1f-4987-bcff-61211e33a528	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-19 18:30:00	0	39	520	2026-11-23 20:32:31.714
01aaa15b-d5e3-4cfa-b0be-799a48ef416f	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-20 18:30:00	0	111	1184	2026-11-23 20:32:49.029
972378a2-e847-4d73-945a-53f661e46d6c	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-10 00:00:00	0	6	140	2026-11-23 21:26:15.14
b32588f3-7f94-4752-b450-0e53b9a13ed3	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-18 00:00:00	0	9	252	2026-11-23 21:26:15.14
dfd86966-7fab-4f7c-9a7a-78022312321e	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-24 00:00:00	0	18	331.2	2026-11-23 21:26:15.14
8ade9db8-d8b1-462f-9b4f-6d9adba5aebf	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-25 00:00:00	0	30	516	2026-11-23 21:26:15.14
7706c23d-c0cd-4565-a842-587840e0fe02	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-26 00:00:00	0	24	298.2	2026-11-23 21:26:15.14
ad40fc4e-cbfa-4d73-94f5-367ecbf672ed	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-04 00:00:00	0	78	977.92	2026-11-23 21:26:15.14
0dd38a65-cab5-469b-a1ae-cb4a36451e1e	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-05 00:00:00	0	81	834.08	2026-11-23 21:26:15.14
f74b3a42-c987-490f-bec4-dfacf793539b	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-06 00:00:00	0	51	652.8	2026-11-23 21:26:15.14
9e06763b-dccd-42e8-849f-b8b4d828459e	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-13 00:00:00	0	30	228	2026-11-23 21:26:15.14
0d0596a1-1cb6-4cc2-a504-99a131880991	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-14 00:00:00	0	87	753.28	2026-11-23 21:26:15.14
55a2b551-14e1-4534-bc6a-d9189255a7c0	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-15 00:00:00	0	66	702	2026-11-23 21:26:15.14
e6fce95e-1212-497a-942f-bd7bf2ca7b3d	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-16 00:00:00	0	45	468	2026-11-23 21:29:20.394
874efa50-07f4-4c56-86b2-2fefb68578fa	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-17 00:00:00	0	84	739.2	2026-11-23 21:29:21.105
4e5242b9-b5f8-48b9-8135-a8d378b70e82	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-18 00:00:00	0	27	229.68	2026-11-23 21:29:21.529
1e4bb016-bda5-4bf2-b7de-a07cdd40bd85	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-02 18:30:00	0	39	414.4	2026-11-23 21:26:15.14
ca101e14-84fb-4e9d-a127-00f9d05839b0	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-22 18:30:00	0	129	1376	2026-11-24 08:41:03.691
9d2422cf-eaf8-4c3a-ad70-7ac2669ad09b	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-23 18:30:00	400	81	1051.2	2026-11-25 18:44:20.284
0fcd4967-6a23-46bd-b5a7-20b99a7fea24	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-24 18:30:00	424.08	159	1763.2	2026-11-26 18:29:41.3
\.


--
-- Data for Name: ProductionEntry; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public."ProductionEntry" (id, "cropId", "entryDate", "productionKg", "ratePerKg", "createdAt", "commissionCost", "hamaliCost", "transportCost", "batchId") FROM stdin;
55f50542-92a1-4270-bf59-a08bad934d1f	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-15 18:30:00	275	25.77	2026-11-23 20:31:55.235	0	0	0	00d2214e-306a-4201-8818-140a91f2ac7d
d054318d-aa99-488f-8e2d-7d5cae9d375d	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-17 18:30:00	590	29	2026-11-23 20:32:17.655	0	0	0	13c0f809-aa58-404a-a548-9faded9b75b4
ed26b6a9-7f23-4932-84ba-9e95001e7c06	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-19 18:30:00	260	25	2026-11-23 20:32:31.714	0	0	0	5f489191-eb1f-4987-bcff-61211e33a528
d73d8504-df30-4a24-a1ef-fecfbba4ea27	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-20 18:30:00	740	20	2026-11-23 20:32:49.029	0	0	0	01aaa15b-d5e3-4cfa-b0be-799a48ef416f
584874d2-834a-4823-b317-1e65fd2830bd	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-10 00:00:00	25	70	2026-11-23 21:26:15.427	0	0	0	972378a2-e847-4d73-945a-53f661e46d6c
8ac4653b-13b6-4eff-b417-3f8e89b002d6	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-18 00:00:00	45	70	2026-11-23 21:26:15.427	0	0	0	b32588f3-7f94-4752-b450-0e53b9a13ed3
87fc95a2-78ce-40c7-8365-860b59ec7d3f	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-24 00:00:00	90	46	2026-11-23 21:26:15.427	0	0	0	dfd86966-7fab-4f7c-9a7a-78022312321e
770f5c81-5a4e-47c4-be1e-618c638097b0	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-25 00:00:00	150	43	2026-11-23 21:26:15.427	0	0	0	8ade9db8-d8b1-462f-9b4f-6d9adba5aebf
38040bd1-a669-45cc-992e-58448fc5d092	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-10-26 00:00:00	106.5	35	2026-11-23 21:26:15.427	0	0	0	7706c23d-c0cd-4565-a842-587840e0fe02
f59a5911-87d5-4e63-ac34-e8626fee9b69	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-04 00:00:00	382	32	2026-11-23 21:26:15.427	0	0	0	ad40fc4e-cbfa-4d73-94f5-367ecbf672ed
d9158cb7-1680-40a6-907f-046f7977a669	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-05 00:00:00	401	26	2026-11-23 21:26:15.427	0	0	0	0dd38a65-cab5-469b-a1ae-cb4a36451e1e
ba78b504-62d0-4f06-9851-efe904706c6b	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-06 00:00:00	255	32	2026-11-23 21:26:15.427	0	0	0	f74b3a42-c987-490f-bec4-dfacf793539b
c9384e07-ac8e-4130-8470-e992266d1517	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-13 00:00:00	142.5	20	2026-11-23 21:26:15.427	0	0	0	9e06763b-dccd-42e8-849f-b8b4d828459e
518f0b87-3f15-4ad6-baf0-b958f521d955	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-14 00:00:00	428	22	2026-11-23 21:26:15.427	0	0	0	0d0596a1-1cb6-4cc2-a504-99a131880991
2eebdde2-737f-4f7c-aeba-b38c4654b7f4	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-15 00:00:00	325	27	2026-11-23 21:26:15.427	0	0	0	55a2b551-14e1-4534-bc6a-d9189255a7c0
f6e53991-bfc5-40df-8d05-d64e14aa2dba	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-16 00:00:00	225	26	2026-11-23 21:29:20.678	0	0	0	e6fce95e-1212-497a-942f-bd7bf2ca7b3d
961f943e-2154-4618-bd6f-f4ebb02eb330	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-17 00:00:00	420	22	2026-11-23 21:29:21.245	0	0	0	874efa50-07f4-4c56-86b2-2fefb68578fa
7d88f920-6da8-4e1b-903d-ba243d2553d8	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-18 00:00:00	130.5	22	2026-11-23 21:29:21.676	0	0	0	4e5242b9-b5f8-48b9-8135-a8d378b70e82
1e35bca2-0545-4483-a82a-888aa1f2b257	2664a83e-0316-4fa8-82c7-5dcba3c56687	2026-11-02 18:30:00	185	28	2026-11-23 21:37:15.164	0	0	0	1e4bb016-bda5-4bf2-b7de-a07cdd40bd85
b4023d23-bca6-4363-a177-07e857f99a74	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-22 18:30:00	860	20	2026-11-24 08:41:03.691	0	0	0	ca101e14-84fb-4e9d-a127-00f9d05839b0
0acef6eb-5fc9-4aba-948a-edf1befe6b5a	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-23 18:30:00	420	25	2026-11-25 18:44:20.284	0	0	0	9d2422cf-eaf8-4c3a-ad70-7ac2669ad09b
b3116d65-d6dd-446c-ac1f-29f8e111b5ca	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-23 18:30:00	120	22	2026-11-25 18:44:20.284	0	0	0	9d2422cf-eaf8-4c3a-ad70-7ac2669ad09b
a8c2bd2b-0a7f-420a-9ad7-a3b8eaafc0a4	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-24 18:30:00	420	22	2026-11-26 18:29:41.3	0	0	0	0fcd4967-6a23-46bd-b5a7-20b99a7fea24
5a0393be-9f1c-4a64-ab17-93ae997acb72	9d05f141-ae40-4b8d-b285-a2c379e531ad	2026-11-24 18:30:00	640	20	2026-11-26 18:29:41.3	0	0	0	0fcd4967-6a23-46bd-b5a7-20b99a7fea24
\.


--
-- Data for Name: schema_migrations; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.schema_migrations (version, inserted_at) FROM stdin;
20211116024918	2026-11-23 17:43:09
20211116045059	2026-11-23 17:43:09
20211116050929	2026-11-23 17:43:09
20211116051442	2026-11-23 17:43:09
20211116212300	2026-11-23 17:43:09
20211116213355	2026-11-23 17:43:09
20211116213934	2026-11-23 17:43:09
20211116214523	2026-11-23 17:43:09
20211122062447	2026-11-23 17:43:09
20211124070109	2026-11-23 17:43:09
20211202204204	2026-11-23 17:43:09
20211202204605	2026-11-23 17:43:09
20211210212804	2026-11-23 17:43:09
20211228014915	2026-11-23 17:43:09
20220107221237	2026-11-23 17:43:09
20220228202821	2026-11-23 17:43:09
20220312004840	2026-11-23 17:43:09
20220603231003	2026-11-23 17:43:09
20220603232444	2026-11-23 17:43:09
20220615214548	2026-11-23 17:43:09
20220712093339	2026-11-23 17:43:09
20220908172859	2026-11-23 17:43:09
20220916233421	2026-11-23 17:43:09
20230119133233	2026-11-23 17:43:09
20230128025114	2026-11-23 17:43:09
20230128025212	2026-11-23 17:43:09
20230227211149	2026-11-23 17:43:09
20230228184745	2026-11-23 17:43:09
20230308225145	2026-11-23 17:43:09
20230328144023	2026-11-23 17:43:09
20231018144023	2026-11-23 17:43:09
20231204144023	2026-11-23 17:43:09
20231204144024	2026-11-23 17:43:09
20231204144025	2026-11-23 17:43:09
20240108234812	2026-11-23 17:43:09
20240109165339	2026-11-23 17:43:09
20240227174441	2026-11-23 17:43:09
20240311171622	2026-11-23 17:43:09
20240321100241	2026-11-23 17:43:09
20240401105812	2026-11-23 17:43:09
20240418121054	2026-11-23 17:43:09
20240523004032	2026-11-23 17:43:09
20240618124746	2026-11-23 17:43:09
20240801235015	2026-11-23 17:43:09
20240805133720	2026-11-23 17:43:09
20240827160934	2026-11-23 17:43:09
20240919163303	2026-11-23 17:43:09
20240919163305	2026-11-23 17:43:09
20241019105805	2026-11-23 17:43:09
20241030150047	2026-11-23 17:43:09
20241108114728	2026-11-23 17:43:09
20241121104152	2026-11-23 17:43:09
20241130184212	2026-11-23 17:43:09
20241220035512	2026-11-23 17:43:09
20241220123912	2026-11-23 17:43:09
20241224161212	2026-11-23 17:43:09
20250107150512	2026-11-23 17:43:09
20250110162412	2026-11-23 17:43:09
20250123174212	2026-11-23 17:43:09
20250128220012	2026-11-23 17:43:09
20250506224012	2026-11-23 17:43:09
20250523164012	2026-11-23 17:43:09
20250714121412	2026-11-23 17:43:09
20250905041441	2026-11-23 17:43:09
20251103001201	2026-11-23 17:43:09
20251120212548	2026-11-23 17:43:09
20251120215549	2026-11-23 17:43:09
20260218120000	2026-11-23 17:43:09
20260326120000	2026-11-23 17:43:09
20260514120000	2026-11-23 17:43:09
20260527120000	2026-11-23 17:43:09
20260528120000	2026-11-23 17:43:09
20260603120000	2026-11-23 17:43:09
20260605120000	2026-11-23 17:43:09
20260606110000	2026-11-23 17:43:09
20260616120000	2026-11-23 17:43:09
20260624120000	2026-11-23 17:43:09
20260626120000	2026-11-23 17:43:09
20260706120000	2026-11-23 17:43:09
20260707120000	2026-11-23 17:43:09
20260709120000	2026-11-23 17:43:09
20260714120000	2026-11-23 17:43:09
20260827120000	2026-11-23 17:43:09
20260914120000	2026-11-23 17:43:09
20260916120000	2026-11-23 17:43:09
20260922120000	2026-11-23 17:43:09
20260925120000	2026-11-23 17:43:09
20260928120000	2026-11-23 17:43:09
20261002120000	2026-11-23 17:43:09
20261007120000	2026-11-23 17:43:09
20261008120000	2026-11-23 17:43:09
20261009120000	2026-11-23 17:43:09
20261022120000	2026-11-23 17:43:09
20261027120000	2026-11-23 17:43:09
20261029120000	2026-11-23 17:43:09
20261103130000	2026-11-23 17:43:09
20261111120000	2026-11-23 17:43:09
\.


--
-- Data for Name: subscription; Type: TABLE DATA; Schema: realtime; Owner: -
--

COPY realtime.subscription (id, subscription_id, entity, filters, claims, created_at, action_filter, selected_columns) FROM stdin;
\.


--
-- Data for Name: bucket_lifecycle_states; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.bucket_lifecycle_states (bucket_id, generation, next_run_at, claim_id, claim_until, continuation, last_started_at, last_completed_at, last_success_at, last_result, failure_count, last_error, updated_at) FROM stdin;
\.


--
-- Data for Name: buckets; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets (id, name, owner, created_at, updated_at, public, avif_autodetection, file_size_limit, allowed_mime_types, owner_id, type, versioning_status, lifecycle_configuration, lifecycle_configuration_generation) FROM stdin;
\.


--
-- Data for Name: buckets_analytics; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_analytics (name, type, format, created_at, updated_at, id, deleted_at) FROM stdin;
\.


--
-- Data for Name: buckets_vectors; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.buckets_vectors (id, type, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: lifecycle_abandoned_artifacts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.lifecycle_abandoned_artifacts (bucket_id, key, name, version, attempted_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.migrations (id, name, hash, executed_at) FROM stdin;
0	create-migrations-table	e18db593bcde2aca2a408c4d1100f6abba2195df	2026-11-23 17:43:07.404044
1	initialmigration	6ab16121fbaa08bbd11b712d05f358f9b555d777	2026-11-23 17:43:07.449168
2	storage-schema	cdc19a79b298ce37cc730487821a1a7b06b98105	2026-11-23 17:43:07.455011
3	pathtoken-column	2cb1b0004b817b29d5b0a971af16bafeede4b70d	2026-11-23 17:43:07.496089
4	add-migrations-rls	427c5b63fe1c5937495d9c635c263ee7a5905058	2026-11-23 17:43:07.516141
5	add-size-functions	79e081a1455b63666c1294a440f8ad4b1e6a7f84	2026-11-23 17:43:07.522549
6	change-column-name-in-get-size	ded78e2f1b5d7e616117897e6443a925965b30d2	2026-11-23 17:43:07.529172
7	add-rls-to-buckets	e7e7f86adbc51049f341dfe8d30256c1abca17aa	2026-11-23 17:43:07.535907
8	add-public-to-buckets	fd670db39ed65f9d08b01db09d6202503ca2bab3	2026-11-23 17:43:07.541063
9	fix-search-function	af597a1b590c70519b464a4ab3be54490712796b	2026-11-23 17:43:07.546566
10	search-files-search-function	b595f05e92f7e91211af1bbfe9c6a13bb3391e16	2026-11-23 17:43:07.559367
11	add-trigger-to-auto-update-updated_at-column	7425bdb14366d1739fa8a18c83100636d74dcaa2	2026-11-23 17:43:07.564848
12	add-automatic-avif-detection-flag	8e92e1266eb29518b6a4c5313ab8f29dd0d08df9	2026-11-23 17:43:07.571667
13	add-bucket-custom-limits	cce962054138135cd9a8c4bcd531598684b25e7d	2026-11-23 17:43:07.577478
14	use-bytes-for-max-size	941c41b346f9802b411f06f30e972ad4744dad27	2026-11-23 17:43:07.583976
15	add-can-insert-object-function	934146bc38ead475f4ef4b555c524ee5d66799e5	2026-11-23 17:43:07.61672
16	add-version	76debf38d3fd07dcfc747ca49096457d95b1221b	2026-11-23 17:43:07.622149
17	drop-owner-foreign-key	f1cbb288f1b7a4c1eb8c38504b80ae2a0153d101	2026-11-23 17:43:07.627755
18	add_owner_id_column_deprecate_owner	e7a511b379110b08e2f214be852c35414749fe66	2026-11-23 17:43:07.632802
19	alter-default-value-objects-id	02e5e22a78626187e00d173dc45f58fa66a4f043	2026-11-23 17:43:07.640969
20	list-objects-with-delimiter	cd694ae708e51ba82bf012bba00caf4f3b6393b7	2026-11-23 17:43:07.646147
21	s3-multipart-uploads	8c804d4a566c40cd1e4cc5b3725a664a9303657f	2026-11-23 17:43:07.654361
22	s3-multipart-uploads-big-ints	9737dc258d2397953c9953d9b86920b8be0cdb73	2026-11-23 17:43:07.671574
23	optimize-search-function	9d7e604cddc4b56a5422dc68c9313f4a1b6f132c	2026-11-23 17:43:07.682446
24	operation-function	8312e37c2bf9e76bbe841aa5fda889206d2bf8aa	2026-11-23 17:43:07.687738
25	custom-metadata	d974c6057c3db1c1f847afa0e291e6165693b990	2026-11-23 17:43:07.692985
26	objects-prefixes	215cabcb7f78121892a5a2037a09fedf9a1ae322	2026-11-23 17:43:07.698153
27	search-v2	859ba38092ac96eb3964d83bf53ccc0b141663a6	2026-11-23 17:43:07.703126
28	object-bucket-name-sorting	c73a2b5b5d4041e39705814fd3a1b95502d38ce4	2026-11-23 17:43:07.707706
29	create-prefixes	ad2c1207f76703d11a9f9007f821620017a66c21	2026-11-23 17:43:07.712442
30	update-object-levels	2be814ff05c8252fdfdc7cfb4b7f5c7e17f0bed6	2026-11-23 17:43:07.717151
31	objects-level-index	b40367c14c3440ec75f19bbce2d71e914ddd3da0	2026-11-23 17:43:07.722705
32	backward-compatible-index-on-objects	e0c37182b0f7aee3efd823298fb3c76f1042c0f7	2026-11-23 17:43:07.727674
33	backward-compatible-index-on-prefixes	b480e99ed951e0900f033ec4eb34b5bdcb4e3d49	2026-11-23 17:43:07.732285
34	optimize-search-function-v1	ca80a3dc7bfef894df17108785ce29a7fc8ee456	2026-11-23 17:43:07.737169
35	add-insert-trigger-prefixes	458fe0ffd07ec53f5e3ce9df51bfdf4861929ccc	2026-11-23 17:43:07.741884
36	optimise-existing-functions	6ae5fca6af5c55abe95369cd4f93985d1814ca8f	2026-11-23 17:43:07.746657
37	add-bucket-name-length-trigger	3944135b4e3e8b22d6d4cbb568fe3b0b51df15c1	2026-11-23 17:43:07.753012
38	iceberg-catalog-flag-on-buckets	02716b81ceec9705aed84aa1501657095b32e5c5	2026-11-23 17:43:07.758896
39	add-search-v2-sort-support	6706c5f2928846abee18461279799ad12b279b78	2026-11-23 17:43:07.771953
40	fix-prefix-race-conditions-optimized	7ad69982ae2d372b21f48fc4829ae9752c518f6b	2026-11-23 17:43:07.776832
41	add-object-level-update-trigger	07fcf1a22165849b7a029deed059ffcde08d1ae0	2026-11-23 17:43:07.782626
42	rollback-prefix-triggers	771479077764adc09e2ea2043eb627503c034cd4	2026-11-23 17:43:07.787669
43	fix-object-level	84b35d6caca9d937478ad8a797491f38b8c2979f	2026-11-23 17:43:07.79259
44	vector-bucket-type	99c20c0ffd52bb1ff1f32fb992f3b351e3ef8fb3	2026-11-23 17:43:07.79733
45	vector-buckets	049e27196d77a7cb76497a85afae669d8b230953	2026-11-23 17:43:07.803042
46	buckets-objects-grants	fedeb96d60fefd8e02ab3ded9fbde05632f84aed	2026-11-23 17:43:07.822123
47	iceberg-table-metadata	649df56855c24d8b36dd4cc1aeb8251aa9ad42c2	2026-11-23 17:43:07.828394
48	iceberg-catalog-ids	e0e8b460c609b9999ccd0df9ad14294613eed939	2026-11-23 17:43:07.833564
49	buckets-objects-grants-postgres	072b1195d0d5a2f888af6b2302a1938dd94b8b3d	2026-11-23 17:43:07.85168
50	search-v2-optimised	6323ac4f850aa14e7387eb32102869578b5bd478	2026-11-23 17:43:07.857168
51	index-backward-compatible-search	2ee395d433f76e38bcd3856debaf6e0e5b674011	2026-11-23 17:43:07.876847
52	drop-not-used-indexes-and-functions	5cc44c8696749ac11dd0dc37f2a3802075f3a171	2026-11-23 17:43:07.879087
53	drop-index-lower-name	d0cb18777d9e2a98ebe0bc5cc7a42e57ebe41854	2026-11-23 17:43:07.889203
54	drop-index-object-level	6289e048b1472da17c31a7eba1ded625a6457e67	2026-11-23 17:43:07.892253
55	prevent-direct-deletes	262a4798d5e0f2e7c8970232e03ce8be695d5819	2026-11-23 17:43:07.894242
56	fix-optimized-search-function	b823ed1e418101032fa01374edc9a436e54e3ed4	2026-11-23 17:43:07.900198
57	s3-multipart-uploads-metadata	f127886e00d1b374fadbc7c6b31e09336aad5287	2026-11-23 17:43:07.906527
58	operation-ergonomics	00ca5d483b3fe0d522133d9002ccc5df98365120	2026-11-23 17:43:07.911995
59	drop-unused-functions	38456f13e39691c2bbb4b5151d0d1cdbabd4a8c4	2026-11-23 17:43:07.917612
60	optimize-existing-functions-again	db35e1c91a9201e59f4fef8d972c2f277d68b157	2026-11-23 17:43:07.922894
61	mark-filename-immutable	fe0096517ae9d60aaec1d110172ba9036dc66bb7	2026-11-23 17:43:07.928238
62	object-versioning-core	c6567e688f8c4a76887e7c1b117b2d58f4feccba	2026-11-23 17:43:07.93392
63	fix-search-name-relative-to-prefix	c7485e417624f795ce8bb2da21927f48e088904d	2026-11-23 17:43:07.942967
64	fix-search-by-timestamp-sqli	0af424ecd388a39bb1645184b222185a12149675	2026-11-23 17:43:07.950908
65	objects-key-version-index	da319c4b89ba800ce795d1b699f3a70675138058	2026-11-23 17:43:08.011784
66	objects-current-version-index	191466c93aa2c46a00e36505577c5fcab8d7cb4b	2026-11-23 17:43:08.021686
67	objects-null-version-index	15bfe8c35b66642b6c78ba60060fa8793bd2207a	2026-11-23 17:43:08.030655
68	bucket-lifecycle-configuration	3c08f6f889922f399519722a932b51007c11bebc	2026-11-23 17:43:08.032662
69	validate-bucket-lifecycle-constraints	4febacaaaa0e61e2b783bef081fe03a287e65eb3	2026-11-23 17:43:08.041663
70	list-objects-with-versions	5c17c3777616cd8d7b18b82835525fa3205af57b	2026-11-23 17:43:08.047277
71	objects-delete-marker-index	6d14858e66c66f8d6accf8a2630aefd1527fddba	2026-11-23 17:43:08.072577
72	drop-bucketid-objname-index	302beb09e1b469d7d4db19566f2389d280b64aa3	2026-11-23 17:43:08.079043
73	revoke-grants-to-unused-operations	ba9244051be09f22f714fc0170a2539f8b5f0e68	2026-11-23 17:43:08.081054
74	unlock-object-versioning	dacb58ecb37678de855505b3e1c5aec0d5df7894	2026-11-23 17:43:08.087743
75	enforce-bucket-lifecycle-update-role	8454a556116c985db857d3b99de94a31a68ad273	2026-11-23 17:43:08.093452
76	noncurrent-lifecycle	052cbe11956fd14b85861fc19537c0303b73010e	2026-11-23 17:43:08.098861
77	noncurrent-lifecycle-archived-order-index	d68b03438a987aa1324a0fca68f7078cb2ffb849	2026-11-23 17:43:08.117594
78	noncurrent-lifecycle-archived-due-index	c82ba0e577ec5c3496b1077ff385ce4645497698	2026-11-23 17:43:08.126794
79	lifecycle-writer-coordination	3b38458424d2099e6b2e3cb4233590060f527fe1	2026-11-23 17:43:08.128909
80	revoke-extra-lifecycle-postgres-grants	18cfbf5c5b356469e1e95f3aa1b59ba111d82a06	2026-11-23 17:43:08.149728
81	s3-multipart-uploads-parts-index	ffc7c8ec576435de8231e5d2f5b3f76679fde502	2026-11-27 19:24:08.062572
\.


--
-- Data for Name: objects; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.objects (id, bucket_id, name, owner, created_at, updated_at, last_accessed_at, metadata, version, owner_id, user_metadata, archived_at, is_delete_marker, is_versioned) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads (id, in_progress_size, upload_signature, bucket_id, key, version, owner_id, created_at, user_metadata, metadata) FROM stdin;
\.


--
-- Data for Name: s3_multipart_uploads_parts; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.s3_multipart_uploads_parts (id, upload_id, size, part_number, bucket_id, key, etag, owner_id, version, created_at) FROM stdin;
\.


--
-- Data for Name: vector_indexes; Type: TABLE DATA; Schema: storage; Owner: -
--

COPY storage.vector_indexes (id, name, bucket_id, data_type, dimension, distance_metric, metadata_configuration, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: secrets; Type: TABLE DATA; Schema: vault; Owner: -
--

COPY vault.secrets (id, name, description, secret, key_id, nonce, created_at, updated_at) FROM stdin;
\.


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE SET; Schema: auth; Owner: -
--

SELECT pg_catalog.setval('auth.refresh_tokens_id_seq', 1, false);


--
-- Name: subscription_id_seq; Type: SEQUENCE SET; Schema: realtime; Owner: -
--

SELECT pg_catalog.setval('realtime.subscription_id_seq', 1, false);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: custom_oauth_providers custom_oauth_providers_identifier_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_key UNIQUE (identifier);


--
-- Name: custom_oauth_providers custom_oauth_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_key UNIQUE (mfa_factor_id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_key UNIQUE (user_id);


--
-- Name: mfa_recovery_codes mfa_recovery_codes_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_code_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_code_key UNIQUE (authorization_code);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_id_key UNIQUE (authorization_id);


--
-- Name: oauth_authorizations oauth_authorizations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_pkey PRIMARY KEY (id);


--
-- Name: oauth_client_states oauth_client_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_client_states
    ADD CONSTRAINT oauth_client_states_pkey PRIMARY KEY (id);


--
-- Name: oauth_clients oauth_clients_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_user_client_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_client_unique UNIQUE (user_id, client_id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: scim_tokens scim_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_pkey PRIMARY KEY (id);


--
-- Name: scim_users scim_users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: webauthn_challenges webauthn_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_pkey PRIMARY KEY (id);


--
-- Name: webauthn_credentials webauthn_credentials_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_pkey PRIMARY KEY (id);


--
-- Name: Activity Activity_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Activity"
    ADD CONSTRAINT "Activity_pkey" PRIMARY KEY (id);


--
-- Name: CropFertilizerMix CropFertilizerMix_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropFertilizerMix"
    ADD CONSTRAINT "CropFertilizerMix_pkey" PRIMARY KEY (id);


--
-- Name: CropSale CropSale_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropSale"
    ADD CONSTRAINT "CropSale_pkey" PRIMARY KEY (id);


--
-- Name: CropStage CropStage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropStage"
    ADD CONSTRAINT "CropStage_pkey" PRIMARY KEY (id);


--
-- Name: Crop Crop_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Crop"
    ADD CONSTRAINT "Crop_pkey" PRIMARY KEY (id);


--
-- Name: Expense Expense_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Expense"
    ADD CONSTRAINT "Expense_pkey" PRIMARY KEY (id);


--
-- Name: FarmReminder FarmReminder_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FarmReminder"
    ADD CONSTRAINT "FarmReminder_pkey" PRIMARY KEY (id);


--
-- Name: Farm Farm_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Farm"
    ADD CONSTRAINT "Farm_pkey" PRIMARY KEY (id);


--
-- Name: FertilizerApplication FertilizerApplication_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerApplication"
    ADD CONSTRAINT "FertilizerApplication_pkey" PRIMARY KEY (id);


--
-- Name: FertilizerPurchase FertilizerPurchase_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerPurchase"
    ADD CONSTRAINT "FertilizerPurchase_pkey" PRIMARY KEY (id);


--
-- Name: FieldSection FieldSection_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FieldSection"
    ADD CONSTRAINT "FieldSection_pkey" PRIMARY KEY (id);


--
-- Name: Field Field_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Field"
    ADD CONSTRAINT "Field_pkey" PRIMARY KEY (id);


--
-- Name: HarvestLog HarvestLog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."HarvestLog"
    ADD CONSTRAINT "HarvestLog_pkey" PRIMARY KEY (id);


--
-- Name: InventoryItem InventoryItem_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."InventoryItem"
    ADD CONSTRAINT "InventoryItem_pkey" PRIMARY KEY (id);


--
-- Name: IrrigationLog IrrigationLog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."IrrigationLog"
    ADD CONSTRAINT "IrrigationLog_pkey" PRIMARY KEY (id);


--
-- Name: LabourLog LabourLog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_pkey" PRIMARY KEY (id);


--
-- Name: LabourPayment LabourPayment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourPayment"
    ADD CONSTRAINT "LabourPayment_pkey" PRIMARY KEY (id);


--
-- Name: Labourer Labourer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Labourer"
    ADD CONSTRAINT "Labourer_pkey" PRIMARY KEY (id);


--
-- Name: MachineryLog MachineryLog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MachineryLog"
    ADD CONSTRAINT "MachineryLog_pkey" PRIMARY KEY (id);


--
-- Name: Machinery Machinery_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Machinery"
    ADD CONSTRAINT "Machinery_pkey" PRIMARY KEY (id);


--
-- Name: ProductionBatch ProductionBatch_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProductionBatch"
    ADD CONSTRAINT "ProductionBatch_pkey" PRIMARY KEY (id);


--
-- Name: ProductionEntry ProductionEntry_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProductionEntry"
    ADD CONSTRAINT "ProductionEntry_pkey" PRIMARY KEY (id);


--
-- Name: messages messages_payload_exclusive; Type: CHECK CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_payload_exclusive CHECK (((payload IS NULL) OR (binary_payload IS NULL))) NOT VALID;


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_pkey PRIMARY KEY (bucket_id);


--
-- Name: buckets_analytics buckets_analytics_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_analytics
    ADD CONSTRAINT buckets_analytics_pkey PRIMARY KEY (id);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: buckets_vectors buckets_vectors_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_vectors
    ADD CONSTRAINT buckets_vectors_pkey PRIMARY KEY (id);


--
-- Name: lifecycle_abandoned_artifacts lifecycle_abandoned_artifacts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.lifecycle_abandoned_artifacts
    ADD CONSTRAINT lifecycle_abandoned_artifacts_pkey PRIMARY KEY (bucket_id, key);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: vector_indexes vector_indexes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: custom_oauth_providers_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_created_at_idx ON auth.custom_oauth_providers USING btree (created_at);


--
-- Name: custom_oauth_providers_enabled_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_enabled_idx ON auth.custom_oauth_providers USING btree (enabled);


--
-- Name: custom_oauth_providers_identifier_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_identifier_idx ON auth.custom_oauth_providers USING btree (identifier);


--
-- Name: custom_oauth_providers_provider_type_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_provider_type_idx ON auth.custom_oauth_providers USING btree (provider_type);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_oauth_client_states_created_at; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_oauth_client_states_created_at ON auth.oauth_client_states USING btree (created_at);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: idx_users_created_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_created_at_desc ON auth.users USING btree (created_at DESC);


--
-- Name: idx_users_email; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_email ON auth.users USING btree (email);


--
-- Name: idx_users_last_sign_in_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_last_sign_in_at_desc ON auth.users USING btree (last_sign_in_at DESC);


--
-- Name: idx_users_name; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_name ON auth.users USING btree (((raw_user_meta_data ->> 'name'::text))) WHERE ((raw_user_meta_data ->> 'name'::text) IS NOT NULL);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: mfa_recovery_codes_set_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_recovery_codes_set_id_idx ON auth.mfa_recovery_codes USING btree (mfa_recovery_code_set_id);


--
-- Name: oauth_auth_pending_exp_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);


--
-- Name: oauth_clients_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);


--
-- Name: oauth_consents_active_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_client_idx ON auth.oauth_consents USING btree (client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_active_user_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_user_client_idx ON auth.oauth_consents USING btree (user_id, client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_user_order_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_user_order_idx ON auth.oauth_consents USING btree (user_id, granted_at DESC);


--
-- Name: one_time_tokens_link_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_link_token_hash_hash_idx ON auth.one_time_tokens USING hash (link_token_hash);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: scim_tokens_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_expires_at_idx ON auth.scim_tokens USING btree (expires_at);


--
-- Name: scim_tokens_revoked_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_revoked_at_idx ON auth.scim_tokens USING btree (revoked_at);


--
-- Name: scim_tokens_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_sso_provider_id_idx ON auth.scim_tokens USING btree (sso_provider_id);


--
-- Name: scim_tokens_token_hash_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_tokens_token_hash_key ON auth.scim_tokens USING btree (token_hash);


--
-- Name: scim_users_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_created_at_idx ON auth.scim_users USING btree (sso_provider_id, created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_deleted_at_idx ON auth.scim_users USING btree (deleted_at);


--
-- Name: scim_users_external_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_external_id_key ON auth.scim_users USING btree (sso_provider_id, external_id) WHERE ((external_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: scim_users_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_id_idx ON auth.scim_users USING btree (sso_provider_id, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_sso_provider_id_idx ON auth.scim_users USING btree (sso_provider_id);


--
-- Name: scim_users_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_updated_at_idx ON auth.scim_users USING btree (sso_provider_id, updated_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_id_idx ON auth.scim_users USING btree (user_id);


--
-- Name: scim_users_user_name_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_name_idx ON auth.scim_users USING btree (sso_provider_id, user_name COLLATE "C", id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_name_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_user_name_key ON auth.scim_users USING btree (sso_provider_id, user_name) WHERE (deleted_at IS NULL);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_oauth_client_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_oauth_client_id_idx ON auth.sessions USING btree (oauth_client_id);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: sso_providers_resource_id_pattern_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_providers_resource_id_pattern_idx ON auth.sso_providers USING btree (resource_id text_pattern_ops);


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


--
-- Name: webauthn_challenges_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_expires_at_idx ON auth.webauthn_challenges USING btree (expires_at);


--
-- Name: webauthn_challenges_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_user_id_idx ON auth.webauthn_challenges USING btree (user_id);


--
-- Name: webauthn_credentials_credential_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX webauthn_credentials_credential_id_key ON auth.webauthn_credentials USING btree (credential_id);


--
-- Name: webauthn_credentials_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_credentials_user_id_idx ON auth.webauthn_credentials USING btree (user_id);


--
-- Name: CropFertilizerMix_cropId_createdAt_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "CropFertilizerMix_cropId_createdAt_idx" ON public."CropFertilizerMix" USING btree ("cropId", "createdAt");


--
-- Name: CropSale_invoiceNumber_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "CropSale_invoiceNumber_key" ON public."CropSale" USING btree ("invoiceNumber");


--
-- Name: CropStage_cropId_stageNumber_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX "CropStage_cropId_stageNumber_key" ON public."CropStage" USING btree ("cropId", "stageNumber");


--
-- Name: FertilizerApplication_cropId_applicationDate_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "FertilizerApplication_cropId_applicationDate_idx" ON public."FertilizerApplication" USING btree ("cropId", "applicationDate");


--
-- Name: FertilizerApplication_farmId_applicationDate_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "FertilizerApplication_farmId_applicationDate_idx" ON public."FertilizerApplication" USING btree ("farmId", "applicationDate");


--
-- Name: FertilizerPurchase_farmId_purchaseDate_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "FertilizerPurchase_farmId_purchaseDate_idx" ON public."FertilizerPurchase" USING btree ("farmId", "purchaseDate");


--
-- Name: FertilizerPurchase_inventoryItemId_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "FertilizerPurchase_inventoryItemId_idx" ON public."FertilizerPurchase" USING btree ("inventoryItemId");


--
-- Name: ProductionEntry_cropId_entryDate_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX "ProductionEntry_cropId_entryDate_idx" ON public."ProductionEntry" USING btree ("cropId", "entryDate");


--
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: messages_replay_index; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX messages_replay_index ON ONLY realtime.messages USING btree (topic, inserted_at DESC, COALESCE(expires_at, 'infinity'::timestamp without time zone)) WHERE ((extension = 'broadcast'::text) AND (private = true));


--
-- Name: subscription_subscription_id_entity_filters_hash_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_hash_key ON realtime.subscription USING btree (subscription_id, entity, realtime.filters_hash(filters), action_filter, COALESCE(selected_columns, '{}'::text[]));


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucket_lifecycle_states_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX bucket_lifecycle_states_due_idx ON storage.bucket_lifecycle_states USING btree (next_run_at, bucket_id) WHERE (next_run_at IS NOT NULL);


--
-- Name: buckets_analytics_unique_name_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_multipart_uploads_parts_upload_part; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_parts_upload_part ON storage.s3_multipart_uploads_parts USING btree (upload_id, part_number);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_bucket_id_name_lower; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name_lower ON storage.objects USING btree (bucket_id, lower(name) COLLATE "C");


--
-- Name: idx_objects_current_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_current_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (archived_at IS NULL);


--
-- Name: idx_objects_delete_markers; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_delete_markers ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE is_delete_marker;


--
-- Name: idx_objects_null_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_null_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (NOT is_versioned);


--
-- Name: lifecycle_abandoned_artifacts_attempted_at_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX lifecycle_abandoned_artifacts_attempted_at_idx ON storage.lifecycle_abandoned_artifacts USING btree (attempted_at);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_archived_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX objects_archived_due_idx ON storage.objects USING btree (bucket_id, archived_at, name COLLATE "C") INCLUDE (id, version, is_delete_marker) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_archived_order_uq; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_archived_order_uq ON storage.objects USING btree (bucket_id, name COLLATE "C", archived_at) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_bucket_id_name_version_key; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_name_version_key ON storage.objects USING btree (bucket_id, name COLLATE "C", version) NULLS NOT DISTINCT;


--
-- Name: vector_indexes_name_bucket_id_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);


--
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: buckets enforce_bucket_name_length_trigger; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();


--
-- Name: buckets enforce_versioning_status_transition; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_versioning_status_transition BEFORE UPDATE OF versioning_status ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_versioning_status_transition();


--
-- Name: buckets protect_active_lifecycle_states; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_active_lifecycle_states BEFORE DELETE ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_active_lifecycle_states();


--
-- Name: buckets protect_bucket_control_insert; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_insert BEFORE INSERT ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns('service_role');


--
-- Name: buckets protect_bucket_control_update; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update BEFORE UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns();


--
-- Name: buckets protect_bucket_control_update_role; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update_role AFTER UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_lifecycle_service_role('service_role');


--
-- Name: buckets protect_buckets_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects protect_objects_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: buckets wake_lifecycle_on_policy_write; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_policy_write AFTER INSERT OR UPDATE OF lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: buckets wake_lifecycle_on_versioning_enable; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_versioning_enable AFTER UPDATE OF versioning_status ON storage.buckets FOR EACH ROW WHEN ((new.lifecycle_configuration IS NOT NULL)) EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_fkey FOREIGN KEY (mfa_factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_codes mfa_recovery_codes_mfa_recovery_code_set_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_mfa_recovery_code_set_id_fkey FOREIGN KEY (mfa_recovery_code_set_id) REFERENCES auth.mfa_recovery_code_sets(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_tokens scim_tokens_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_oauth_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: webauthn_challenges webauthn_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: webauthn_credentials webauthn_credentials_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: Activity Activity_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Activity"
    ADD CONSTRAINT "Activity_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Activity Activity_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Activity"
    ADD CONSTRAINT "Activity_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Activity Activity_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Activity"
    ADD CONSTRAINT "Activity_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: CropFertilizerMix CropFertilizerMix_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropFertilizerMix"
    ADD CONSTRAINT "CropFertilizerMix_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: CropSale CropSale_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropSale"
    ADD CONSTRAINT "CropSale_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: CropStage CropStage_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."CropStage"
    ADD CONSTRAINT "CropStage_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Crop Crop_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Crop"
    ADD CONSTRAINT "Crop_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Crop Crop_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Crop"
    ADD CONSTRAINT "Crop_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Crop Crop_fieldSectionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Crop"
    ADD CONSTRAINT "Crop_fieldSectionId_fkey" FOREIGN KEY ("fieldSectionId") REFERENCES public."FieldSection"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Expense Expense_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Expense"
    ADD CONSTRAINT "Expense_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: Expense Expense_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Expense"
    ADD CONSTRAINT "Expense_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Expense Expense_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Expense"
    ADD CONSTRAINT "Expense_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: FarmReminder FarmReminder_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FarmReminder"
    ADD CONSTRAINT "FarmReminder_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FarmReminder FarmReminder_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FarmReminder"
    ADD CONSTRAINT "FarmReminder_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FertilizerApplication FertilizerApplication_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerApplication"
    ADD CONSTRAINT "FertilizerApplication_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FertilizerApplication FertilizerApplication_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerApplication"
    ADD CONSTRAINT "FertilizerApplication_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FertilizerApplication FertilizerApplication_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerApplication"
    ADD CONSTRAINT "FertilizerApplication_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: FertilizerApplication FertilizerApplication_inventoryItemId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerApplication"
    ADD CONSTRAINT "FertilizerApplication_inventoryItemId_fkey" FOREIGN KEY ("inventoryItemId") REFERENCES public."InventoryItem"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FertilizerPurchase FertilizerPurchase_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerPurchase"
    ADD CONSTRAINT "FertilizerPurchase_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FertilizerPurchase FertilizerPurchase_inventoryItemId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FertilizerPurchase"
    ADD CONSTRAINT "FertilizerPurchase_inventoryItemId_fkey" FOREIGN KEY ("inventoryItemId") REFERENCES public."InventoryItem"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: FieldSection FieldSection_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."FieldSection"
    ADD CONSTRAINT "FieldSection_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Field Field_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Field"
    ADD CONSTRAINT "Field_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: HarvestLog HarvestLog_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."HarvestLog"
    ADD CONSTRAINT "HarvestLog_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: HarvestLog HarvestLog_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."HarvestLog"
    ADD CONSTRAINT "HarvestLog_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: InventoryItem InventoryItem_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."InventoryItem"
    ADD CONSTRAINT "InventoryItem_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: IrrigationLog IrrigationLog_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."IrrigationLog"
    ADD CONSTRAINT "IrrigationLog_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: IrrigationLog IrrigationLog_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."IrrigationLog"
    ADD CONSTRAINT "IrrigationLog_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: LabourLog LabourLog_activityId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_activityId_fkey" FOREIGN KEY ("activityId") REFERENCES public."Activity"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: LabourLog LabourLog_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: LabourLog LabourLog_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: LabourLog LabourLog_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: LabourLog LabourLog_labourerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourLog"
    ADD CONSTRAINT "LabourLog_labourerId_fkey" FOREIGN KEY ("labourerId") REFERENCES public."Labourer"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: LabourPayment LabourPayment_labourerId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."LabourPayment"
    ADD CONSTRAINT "LabourPayment_labourerId_fkey" FOREIGN KEY ("labourerId") REFERENCES public."Labourer"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: MachineryLog MachineryLog_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MachineryLog"
    ADD CONSTRAINT "MachineryLog_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: MachineryLog MachineryLog_fieldId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MachineryLog"
    ADD CONSTRAINT "MachineryLog_fieldId_fkey" FOREIGN KEY ("fieldId") REFERENCES public."Field"(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: MachineryLog MachineryLog_machineryId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."MachineryLog"
    ADD CONSTRAINT "MachineryLog_machineryId_fkey" FOREIGN KEY ("machineryId") REFERENCES public."Machinery"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: Machinery Machinery_farmId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Machinery"
    ADD CONSTRAINT "Machinery_farmId_fkey" FOREIGN KEY ("farmId") REFERENCES public."Farm"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProductionBatch ProductionBatch_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProductionBatch"
    ADD CONSTRAINT "ProductionBatch_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProductionEntry ProductionEntry_batchId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProductionEntry"
    ADD CONSTRAINT "ProductionEntry_batchId_fkey" FOREIGN KEY ("batchId") REFERENCES public."ProductionBatch"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: ProductionEntry ProductionEntry_cropId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."ProductionEntry"
    ADD CONSTRAINT "ProductionEntry_cropId_fkey" FOREIGN KEY ("cropId") REFERENCES public."Crop"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id) ON DELETE CASCADE;


--
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: vector_indexes vector_indexes_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: bucket_lifecycle_states; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.bucket_lifecycle_states ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_analytics; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_analytics ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_vectors; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_vectors ENABLE ROW LEVEL SECURITY;

--
-- Name: lifecycle_abandoned_artifacts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.lifecycle_abandoned_artifacts ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: vector_indexes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.vector_indexes ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

\unrestrict j0XfyZjDHTtqC1lbd48EWxszXpUq4YN75ZzVUz7eaXiKKWoGvg2FrCftV9tJWSs

