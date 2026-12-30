-- Security audit fixes (owner: "fix everything but 2", 30 Dec 2026).
--
-- Each function below is its latest definition with only the changes named in
-- its section.

-- 1. Sandbox purchases on the production server ---------------------------------
--
-- verify-plus checks Production first and then Sandbox, because App Review and
-- TestFlight buy in Sandbox with the production build. That has to keep working,
-- but a Sandbox purchase costs nothing, so:
--   * the environment Apple verified it in is recorded (plus_entitlements.environment);
--   * a Sandbox-verified entitlement lasts 24 hours instead of 30 days. The app
--     re-verifies at launch (verify-plus asks Apple again once the 6-hour shortcut
--     in plus_is_current has passed), so reviewers and testers keep it for as long
--     as they use the app;
--   * a Sandbox purchase can still be shared (App Review tries Psst+ for two), but
--     only for its 24 hours: plus_sharer counts a share only while the owner's own
--     entitlement is live.
-- appAccountToken is deliberately NOT bound to the account: accounts are
-- anonymous and live on one phone, so restoring a purchase on a new phone makes
-- a new account, and that restore must keep working. Sharing a leaked proof
-- stays limited to 3 accounts (20261018000000_plus_entitlement_window.sql).
-- record_verified_plus gets a fourth, defaulted argument, so the three-argument
-- call keeps working (and means Production, as before). One function, not an
-- overload, so named three-argument calls aren't ambiguous.

alter table private.plus_entitlements
    add column environment text not null default 'Production'
        check (environment in ('Production', 'Sandbox'));

drop function public.record_verified_plus(uuid, text, boolean);
create function public.record_verified_plus(p_user_id uuid, p_original_id text, p_active boolean,
                                            p_environment text default 'Production')
returns void language plpgsql security definer set search_path = '' as $$
begin
    if p_environment is null or p_environment not in ('Production', 'Sandbox') then
        raise exception 'invalid_environment' using errcode = 'PT422';
    end if;
    insert into private.plus_entitlements(user_id, original_transaction_id, valid_until, verified_at, environment)
    values(p_user_id, p_original_id,
           case when not p_active then now()
                when p_environment = 'Sandbox' then now() + interval '24 hours'
                else now() + interval '30 days' end,
           now(), p_environment)
    on conflict(user_id) do update set
        original_transaction_id = excluded.original_transaction_id,
        valid_until = excluded.valid_until, verified_at = excluded.verified_at,
        environment = excluded.environment;
    -- A refund or revocation ends it for every account holding this purchase.
    if not p_active then
        update private.plus_entitlements set valid_until = now() where original_transaction_id = p_original_id;
    end if;
    delete from private.plus_entitlements
    where original_transaction_id = p_original_id
      and user_id not in (select user_id from private.plus_entitlements
                          where original_transaction_id = p_original_id
                          order by verified_at desc limit 3);
end;
$$;
revoke execute on function public.record_verified_plus(uuid, text, boolean, text) from public, anon, authenticated;
grant execute on function public.record_verified_plus(uuid, text, boolean, text) to service_role;

-- Your own purchase, the Psst+ that can be shared. A Sandbox one counts too: App Review
-- buys in Sandbox and must be able to try Psst+ for two. Its 24 hours bound the share,
-- since the share ends the moment the owner's own entitlement does.
create function private.own_shareable_plus(p_user uuid) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select 1 from private.plus_entitlements
                   where user_id = p_user and valid_until > now());
$$;
revoke execute on function private.own_shareable_plus(uuid) from public, anon, authenticated;

-- Changed: goes through own_shareable_plus (was own_plus); same rule, one place.
create or replace function private.plus_sharer(p_user uuid) returns uuid
language sql stable security definer set search_path = '' as $$
    select s.owner_id
    from private.plus_shares s
    join public.connections c on c.id = s.connection_id
    where s.partner_id = p_user
      and p_user in (c.user_a, c.user_b) and s.owner_id in (c.user_a, c.user_b)
      and not private.is_blocked(s.owner_id, p_user)
      and private.own_shareable_plus(s.owner_id)
    order by s.changed_at desc
    limit 1;
$$;

-- 2. Refunds: App Store Server Notifications --------------------------------------
--
-- The app-store-notifications edge function (Apple calls it; no user token)
-- verifies Apple's signed notification and, for a refund or revocation, ends the
-- purchase for every account holding it, the same way record_verified_plus(...,
-- false) does. Returns how many accounts held it. Server-only.

create function public.revoke_verified_plus(p_original_id text) returns integer
language plpgsql security definer set search_path = '' as $$
declare n integer;
begin
    update private.plus_entitlements set valid_until = now()
    where original_transaction_id = p_original_id;
    get diagnostics n = row_count;
    return n;
end;
$$;
revoke execute on function public.revoke_verified_plus(text) from public, anon, authenticated;
grant execute on function public.revoke_verified_plus(text) to service_role;

-- 3. Invite card guessing ----------------------------------------------------------
--
-- public_invite_card (the web page and link preview, called with the public anon
-- key) had no attempt limit, so codes could be guessed to read first names. A
-- global limiter: misses (codes that don't exist) are counted per UTC minute;
-- after 300 in the current minute every code answers 'unavailable' for the rest
-- of that minute, good ones included, so nothing is revealed. A found code costs
-- one primary-key read of the counter. The function is now volatile (it writes),
-- which PostgREST needs to let it write; the site already calls it with POST.

create table private.invite_card_misses (
    window_start timestamptz primary key,  -- the UTC minute
    misses int not null default 0
);
revoke all on private.invite_card_misses from public, anon, authenticated;

create or replace function public.public_invite_card(p_code text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
    inv public.invites;
    minute timestamptz := date_trunc('minute', now(), 'UTC');
begin
    if coalesce((select m.misses from private.invite_card_misses m where m.window_start = minute), 0) >= 300 then
        return jsonb_build_object('status', 'unavailable');
    end if;
    select * into inv from public.invites where code = private.normalize_code(p_code);
    if inv.id is null then
        insert into private.invite_card_misses as m (window_start, misses) values (minute, 1)
        on conflict (window_start) do update set misses = m.misses + 1;
        delete from private.invite_card_misses where window_start < minute - interval '10 minutes';
    end if;
    if inv.id is null or inv.uses >= inv.max_uses or inv.revoked_at is not null or inv.expires_at <= now() then
        return jsonb_build_object('status', 'unavailable');
    end if;
    return jsonb_build_object(
        'status', 'pending',
        'kind', inv.kind,
        'doodle', inv.doodle is not null,
        'prompt', case when inv.doodle is not null then inv.prompt end,
        'first_name', split_part(btrim((select display_name from public.profiles where id = inv.inviter_id)), ' ', 1),
        'expires_at', inv.expires_at);
end;
$$;

-- 4. send-signal duplicates: the edge function only (no SQL change). --------------

-- 5. Purchase-failure log flooding -------------------------------------------------
--
-- Any signed-in account could make verify-plus log failures and push real ones
-- out of the 500 kept lines. verify-plus now passes the account: at most 20 lines
-- per account per hour are kept; extra ones are dropped silently. The account id
-- is never shown by recent_purchase_failures (diagnose-purchases is unchanged)
-- and goes when the account is deleted. The two-argument call still works.

alter table private.purchase_failures
    add column user_id uuid references auth.users (id) on delete set null;
create index purchase_failures_user_idx on private.purchase_failures (user_id, at) where user_id is not null;

drop function public.log_purchase_failure(text, text);
create function public.log_purchase_failure(p_stage text, p_reason text, p_user_id uuid default null) returns void
language sql security definer set search_path = '' as $$
    insert into private.purchase_failures (stage, reason, user_id)
    select left(p_stage, 40), left(p_reason, 500), p_user_id
    where p_user_id is null
       or (select count(*) from private.purchase_failures f
           where f.user_id = p_user_id and f.at > now() - interval '1 hour') < 20;
    delete from private.purchase_failures
    where at < now() - interval '7 days'
       or id <= (select max(id) - 500 from private.purchase_failures);
$$;
revoke execute on function public.log_purchase_failure(text, text, uuid) from public, anon, authenticated;
grant execute on function public.log_purchase_failure(text, text, uuid) to service_role;

-- 6. Report and block need a link to the person -----------------------------------
--
-- Any account could report (and block) any account id, flooding the owner's
-- report alerts. Now report_user needs a current connection, a Psst between the
-- two (either way), or the reporter's own block of them (report after blocking).
-- block_user needs a connection or a Psst between them; blocking someone you
-- already blocked changes nothing and is still allowed (report_user calls it).
-- Without a link both answer 'invalid_user', as for an unknown account.

create function private.linked(p_me uuid, p_other uuid) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select 1 from public.connections
                   where user_a = least(p_me, p_other) and user_b = greatest(p_me, p_other))
        or exists (select 1 from public.signal_events
                   where (sender_id = p_me and recipient_id = p_other)
                      or (sender_id = p_other and recipient_id = p_me));
$$;
revoke execute on function private.linked(uuid, uuid) from public, anon, authenticated;

-- Changed: the link check.
create or replace function public.block_user(p_user_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
begin
    if p_user_id is null or p_user_id = me
       or not exists (select 1 from public.profiles where id = p_user_id)
       or not (private.linked(me, p_user_id)
               or exists (select 1 from public.blocks where blocker_id = me and blocked_id = p_user_id)) then
        raise exception 'invalid_user' using errcode = 'PT422';
    end if;
    insert into public.blocks (blocker_id, blocked_id) values (me, p_user_id)
    on conflict do nothing;
    delete from public.connections
    where user_a = least(me, p_user_id) and user_b = greatest(me, p_user_id);
end;
$$;

-- Changed: the link check.
create or replace function public.report_user(p_user_id uuid, p_event_id uuid default null) returns void
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    shown public.signal_events;
begin
    if p_user_id is null or p_user_id = me
       or not exists (select 1 from public.profiles where id = p_user_id)
       or not (private.linked(me, p_user_id)
               or exists (select 1 from public.blocks where blocker_id = me and blocked_id = p_user_id)) then
        raise exception 'invalid_user' using errcode = 'PT422';
    end if;
    -- One open report per pair per day is enough; repeats add nothing.
    if not exists (
        select 1 from public.reports
        where reporter_id = me and reported_id = p_user_id
          and created_at > now() - interval '1 day'
    ) then
        -- The copy is taken before block_user deletes the connection and its Pssts.
        -- A given event counts only if the reported person sent it to the reporter
        -- on the connection between the two.
        if p_event_id is not null then
            select e.* into shown
            from public.signal_events e
            join public.connections c on c.id = e.connection_id
            where e.id = p_event_id and e.sender_id = p_user_id and e.recipient_id = me
              and c.user_a = least(me, p_user_id) and c.user_b = greatest(me, p_user_id);
        end if;
        if shown.id is null then
            select e.* into shown
            from public.signal_events e
            where e.sender_id = p_user_id and e.recipient_id = me
              and e.effect_id = 'doodle' and e.doodle is not null
              and e.created_at > now() - interval '30 days'
            order by e.created_at desc
            limit 1;
        end if;
        insert into public.reports (reporter_id, reported_id, reported_name, event_id, evidence)
        select me, p_user_id, p.display_name, shown.id,
               case when shown.id is not null then jsonb_build_object(
                   'effect', shown.effect_id, 'doodle', shown.doodle, 'created_at', shown.created_at) end
        from public.profiles p
        where p.id = p_user_id;
    end if;
    perform public.block_user(p_user_id);
end;
$$;

-- 7. Psst+ for two: the 30 days survive removing the connection --------------------
--
-- A share that ended because the connection went could be replaced at once, so
-- removing and re-adding a connection got around the once-every-30-days rule.
-- Now the 30 days from changed_at always apply; the first choice is still free,
-- and so is the next one after the partner deletes their account (that deletes
-- the share row). plus_status's can_change_at says the same. Sharing also needs
-- a Production purchase now (section 1).

create or replace function public.plus_status() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    sh private.plus_shares;
    live boolean;
begin
    select * into sh from private.plus_shares where owner_id = me;
    live := sh.connection_id is not null and sh.partner_id is not null;
    return jsonb_build_object(
        'own', private.own_plus(me),
        'shared_by', (select p.display_name from public.profiles p where p.id = private.plus_sharer(me)),
        'shared_with', case when live then (
            select jsonb_build_object('connection_id', sh.connection_id, 'name', p.display_name)
            from public.profiles p where p.id = sh.partner_id) end,
        'can_change_at', case
            when sh.owner_id is null then null
            when sh.changed_at + interval '30 days' > now() then sh.changed_at + interval '30 days'
        end);
end;
$$;

create or replace function public.set_plus_share(p_connection_id uuid) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    c public.connections;
    other uuid;
    sh private.plus_shares;
begin
    perform pg_advisory_xact_lock(hashtextextended(me::text, 61222));
    select * into sh from private.plus_shares where owner_id = me;

    if p_connection_id is null then
        -- Clearing is always allowed and keeps the 30-day clock.
        update private.plus_shares set partner_id = null, connection_id = null where owner_id = me;
        return public.plus_status();
    end if;

    if not private.own_shareable_plus(me) then
        raise exception 'plus_required' using errcode = 'PT403';
    end if;
    select * into c from public.connections where id = p_connection_id and me in (user_a, user_b);
    if not found then
        raise exception 'not_connected' using errcode = 'PT403';
    end if;
    other := case when c.user_a = me then c.user_b else c.user_a end;
    if private.is_blocked(me, other) then
        raise exception 'not_connected' using errcode = 'PT403';
    end if;

    if sh.owner_id is not null then
        if sh.connection_id = c.id then
            return public.plus_status();  -- already them: nothing changes
        end if;
        -- The first choice is free; after that once every 30 days, also when
        -- the share ended because the connection went.
        if sh.changed_at + interval '30 days' > now() then
            raise exception 'too_soon' using errcode = 'PT409';
        end if;
    end if;

    insert into private.plus_shares (owner_id, partner_id, connection_id, changed_at)
    values (me, other, c.id, now())
    on conflict (owner_id) do update set
        partner_id = excluded.partner_id, connection_id = excluded.connection_id, changed_at = excluded.changed_at;
    return public.plus_status();
end;
$$;
