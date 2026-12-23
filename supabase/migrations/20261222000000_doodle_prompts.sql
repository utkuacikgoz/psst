-- Psst 1.0.13 (owner picks 1A 2A 3A 4A 5A, 22 Dec 2026, "Psst 1.0.13 Round" page).
--
-- 1. The daily doodle prompt (1A 2A 3A). The app shows everyone the same small
--    prompt each day ("Draw your breakfast"), picked on the phone by its own
--    calendar day. A doodle drawn for it carries the prompt's number, so the
--    other person's polaroid can say "from Mia · your breakfast". The prompt
--    texts live in the app (localized); the server keeps only the number. Only
--    doodles carry one; it's ignored on anything else. No reminder push (3A).
--
-- 2. Psst+ for two (4A 5A). Someone with their own verified Psst+ chooses one
--    connected person who gets Psst+ too. They can change who at most once
--    every 30 days (the first choice, and clearing, are always allowed; a share
--    that ended because the connection was removed or blocked can be replaced
--    straight away). A share ends when the connection goes (remove, block,
--    account deletion) or the owner's own Psst+ ends, and never chains: only
--    your own purchase can be shared. Every server-side Psst+ check now goes
--    through private.has_plus, which counts a live share. plus_is_current (the
--    verify-plus "checked recently" shortcut) and the metrics stay about your
--    own purchase.
--
-- Each function below is its latest definition with only these changes.

-- 1. Daily doodle prompt ---------------------------------------------------------

alter table public.signal_events add column prompt smallint
    check (prompt is null or prompt between 0 and 999);

-- One function with every argument defaulted after the third, so the calls the
-- edge function already makes (three or four named arguments, from older apps)
-- resolve to it unchanged; a second overload would make them ambiguous.
drop function public.send_signal(uuid, uuid, text, jsonb);
create function public.send_signal(p_event_id uuid, p_connection_id uuid, p_effect_id text,
                                   p_doodle jsonb default null, p_prompt integer default null)
returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    c public.connections;
    other uuid;
    ev public.signal_events;
begin
    if p_event_id is null then
        raise exception 'invalid_event_id' using errcode = 'PT422';
    end if;

    -- Serialize all sends from this account: concurrent daily/pacing checks are atomic.
    perform pg_advisory_xact_lock(hashtextextended(me::text, 61011));

    -- Idempotent retry: the same ID from the same sender returns the original.
    select * into ev from public.signal_events where id = p_event_id;
    if found then
        if ev.sender_id <> me then
            raise exception 'invalid_event_id' using errcode = 'PT422';
        end if;
        return jsonb_build_object('id', ev.id, 'created_at', ev.created_at,
            'push_status', ev.push_status, 'duplicate', true,
            'same_moment', ev.same_moment);
    end if;

    select * into c from public.connections where id = p_connection_id and me in (user_a, user_b);
    if not found then
        raise exception 'not_connected' using errcode = 'PT403';
    end if;
    other := case when c.user_a = me then c.user_b else c.user_a end;
    if private.is_blocked(me, other) then
        raise exception 'not_connected' using errcode = 'PT403';
    end if;

    if not exists (select 1 from public.effects where id = p_effect_id and is_free) then
        raise exception 'effect_unavailable' using errcode = 'PT403';
    end if;

    -- A doodle carries its drawing; nothing else carries anything.
    if p_effect_id = 'doodle' then
        if not private.valid_doodle(p_doodle) then
            raise exception 'invalid_doodle' using errcode = 'PT422';
        end if;
        -- The daily prompt it answers, if any (1.0.13, 1A).
        if p_prompt is not null and p_prompt not between 0 and 999 then
            raise exception 'invalid_doodle' using errcode = 'PT422';
        end if;
    elsif p_doodle is not null then
        raise exception 'invalid_doodle' using errcode = 'PT422';
    end if;

    if p_effect_id = 'super_psst'
       and not private.has_plus(me)
       and exists (select 1 from private.super_usage where user_id = me
                   and day = (now() at time zone 'UTC')::date) then
        raise exception 'super_daily_limit' using errcode = 'PT409';
    end if;

    -- Pacing: at most 10 per minute to one person and 30 per minute overall.
    if (select count(*) from public.signal_events
        where sender_id = me and recipient_id = other
          and created_at > now() - interval '1 minute') >= 10
       or (select count(*) from public.signal_events
           where sender_id = me and created_at > now() - interval '1 minute') >= 30 then
        raise exception 'rate_limited' using errcode = 'PT429';
    end if;

    insert into public.signal_events (id, connection_id, sender_id, recipient_id, effect_id, doodle, prompt)
    values (p_event_id, c.id, me, other, p_effect_id, p_doodle,
            case when p_effect_id = 'doodle' then p_prompt end)
    on conflict (id) do nothing
    returning * into ev;

    if ev.id is null then
        -- A concurrent request with the same ID won the insert.
        select * into ev from public.signal_events where id = p_event_id;
        if ev.sender_id <> me then
            raise exception 'invalid_event_id' using errcode = 'PT422';
        end if;
        return jsonb_build_object('id', ev.id, 'created_at', ev.created_at,
            'push_status', ev.push_status, 'duplicate', true,
            'same_moment', ev.same_moment);
    end if;

    if p_effect_id = 'super_psst' then
        insert into private.super_usage(user_id, day)
        values (me, (now() at time zone 'UTC')::date) on conflict do nothing;
    end if;

    return jsonb_build_object('id', ev.id, 'created_at', ev.created_at,
        'push_status', ev.push_status, 'duplicate', false,
        'same_moment', ev.same_moment);
end;
$$;

revoke execute on function public.send_signal(uuid, uuid, text, jsonb, integer) from public, anon;
grant execute on function public.send_signal(uuid, uuid, text, jsonb, integer) to authenticated;

-- Unseen signals now include a doodle's prompt number.
drop function public.list_unseen();
create function public.list_unseen() returns table (
    id uuid, connection_id uuid, sender_id uuid, sender_name text, effect_id text,
    created_at timestamptz, same_moment boolean, doodle jsonb, word text, prompt smallint
) language plpgsql security definer set search_path = '' as $$
declare me uuid := private.require_user();
begin
    return query
    select s.id,s.connection_id,s.sender_id,p.display_name,
           case when s.effect_id = 'super_psst' and not r.super_effects_enabled then 'psst' else s.effect_id end,
           s.created_at,s.same_moment,s.doodle,
           case when s.effect_id = 'psst' then private.word_of(s.sender_id) end,
           s.prompt
    from public.signal_events s
    join public.profiles p on p.id = s.sender_id
    join public.profiles r on r.id = s.recipient_id
    where s.recipient_id = me and s.seen_at is null
    order by s.created_at desc limit 50;
end;
$$;
revoke execute on function public.list_unseen() from public, anon;
grant execute on function public.list_unseen() to authenticated;

-- latest_doodle() and widget_state() both read this: now with the prompt number.
create or replace function private.latest_doodle_for(p_user uuid) returns jsonb
language sql stable security definer set search_path = '' as $$
    select jsonb_build_object('event_id', s.id, 'connection_id', s.connection_id,
                              'sender_name', p.display_name, 'created_at', s.created_at, 'doodle', s.doodle,
                              'prompt', s.prompt)
    from public.signal_events s
    join public.profiles p on p.id = s.sender_id
    where s.recipient_id = p_user and s.effect_id = 'doodle' and s.doodle is not null
      and exists (select 1 from public.connections c where c.id = s.connection_id)
      and not private.is_blocked(s.recipient_id, s.sender_id)
      and not exists (select 1 from public.signal_events r
                      where r.connection_id = s.connection_id and r.sender_id = s.recipient_id
                        and r.created_at > s.created_at)
    order by s.created_at desc
    limit 1;
$$;

-- 2. Psst+ for two ----------------------------------------------------------------

-- One row per owner. connection_id goes null when the connection is removed or
-- blocked (both delete it); the row is deleted with either account.
-- partner_id kept with a null connection_id = the share ended by removal (a new
-- choice is allowed at once); both null = the owner cleared it (the 30 days hold).
create table private.plus_shares (
    owner_id uuid primary key references public.profiles (id) on delete cascade,
    partner_id uuid references public.profiles (id) on delete cascade,
    connection_id uuid references public.connections (id) on delete set null,
    changed_at timestamptz not null default now(),
    check (partner_id is null or partner_id <> owner_id)
);
create index plus_shares_partner_idx on private.plus_shares (partner_id);
revoke all on private.plus_shares from public, anon, authenticated;

-- Your own verified purchase only: what can be shared.
create function private.own_plus(p_user uuid) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select 1 from private.plus_entitlements where user_id = p_user and valid_until > now());
$$;

-- The person sharing their Psst+ with p_user right now (the newest share), or null.
create function private.plus_sharer(p_user uuid) returns uuid
language sql stable security definer set search_path = '' as $$
    select s.owner_id
    from private.plus_shares s
    join public.connections c on c.id = s.connection_id
    where s.partner_id = p_user
      and p_user in (c.user_a, c.user_b) and s.owner_id in (c.user_a, c.user_b)
      and not private.is_blocked(s.owner_id, p_user)
      and private.own_plus(s.owner_id)
    order by s.changed_at desc
    limit 1;
$$;

-- Psst+ for every server-side check: your own, or shared with you (never onward).
create or replace function private.has_plus(p_user uuid) returns boolean
language sql stable security definer set search_path = '' as $$
    select private.own_plus(p_user) or private.plus_sharer(p_user) is not null;
$$;

-- {own, shared_by, shared_with: {connection_id, name} | null, can_change_at}
-- can_change_at: when you may choose someone else; null = now.
create function public.plus_status() returns jsonb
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
            when sh.connection_id is null and sh.partner_id is not null then null
            when sh.changed_at + interval '30 days' > now() then sh.changed_at + interval '30 days'
        end);
end;
$$;

-- Choose who also gets your Psst+ (null clears it). Needs your own Psst+.
create function public.set_plus_share(p_connection_id uuid) returns jsonb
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

    if not private.own_plus(me) then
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
        -- The first choice, and replacing a share that ended because the
        -- connection went, are free; otherwise once every 30 days.
        if not (sh.connection_id is null and sh.partner_id is not null)
           and sh.changed_at + interval '30 days' > now() then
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

revoke execute on function private.own_plus(uuid), private.plus_sharer(uuid),
    public.plus_status(), public.set_plus_share(uuid) from public, anon, authenticated;
grant execute on function public.plus_status(), public.set_plus_share(uuid) to authenticated;

-- Every other Psst+ check, now through has_plus.

create or replace function private.word_of(p_user uuid) returns text
language sql stable set search_path = '' as $$
    select pr.psst_word from public.profiles pr
    where pr.id = p_user
      and private.has_plus(p_user);
$$;

create or replace function public.set_psst_word(p_word text) returns void
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    word text := nullif(nullif(btrim(p_word), ''), 'psst');
begin
    if word is not null and word not in ('hey', 'boop', 'oi', 'yo', 'hiii', 'mwah', 'psst psst') then
        raise exception 'invalid_word' using errcode = 'PT422';
    end if;
    if word is not null and not private.has_plus(me) then
        raise exception 'plus_required' using errcode = 'PT403';
    end if;
    update public.profiles set psst_word = word where id = me;
    if not found then
        raise exception 'profile_required' using errcode = 'PT409';
    end if;
end;
$$;

create or replace function public.super_allowance() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare me uuid := private.require_user();
begin
    return jsonb_build_object(
        'remaining', case when exists(select 1 from private.super_usage where user_id = me and day = (now() at time zone 'UTC')::date) then 0 else 1 end,
        'unlimited', private.has_plus(me),
        'resets_at', (((now() at time zone 'UTC')::date + 1)::timestamp at time zone 'UTC'),
        'effects_enabled', coalesce((select super_effects_enabled from public.profiles where id = me), true));
end;
$$;
