-- Psst 1.0.14 (owner pick 3A, 29 Dec 2026, "Psst 1.0.14 Round" page).
--
-- A doodle link for someone new (a Psst link holding a drawing) now carries the
-- daily prompt it answers, like a doodle to one of your people does since 1.0.13.
-- The link keeps only the number (invites.prompt, 0-999); the web page and the
-- app's code check learn it while the link waits ("Ada drew you something: your
-- breakfast."), and when they join, the drawing arrives as their first moment
-- with the prompt on it, so their polaroid shows the caption. Never the strokes.
-- Older apps call create_psst_invite() or create_psst_invite(p_doodle) exactly as
-- before.
--
-- Each function below is its latest definition with only these changes.

alter table public.invites add column prompt smallint
    check (prompt is null or prompt between 0 and 999);

-- One function with both arguments defaulted, so the calls older apps make (none,
-- or p_doodle alone) resolve to it unchanged; a second overload would make them
-- ambiguous.
drop function public.create_psst_invite(jsonb);
create function public.create_psst_invite(p_doodle jsonb default null, p_prompt integer default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    new_code text;
    inv public.invites;
begin
    if not exists (select 1 from public.profiles where id = me) then
        raise exception 'profile_required' using errcode = 'PT409';
    end if;
    if p_doodle is not null and not private.valid_doodle(p_doodle) then
        raise exception 'invalid_doodle' using errcode = 'PT422';
    end if;
    -- The daily prompt the drawing answers, if any (1.0.14, 3A).
    if p_prompt is not null and p_prompt not between 0 and 999 then
        raise exception 'invalid_doodle' using errcode = 'PT422';
    end if;
    if (select count(*) from public.invites
        where inviter_id = me and created_at > now() - interval '1 day') >= 20 then
        raise exception 'too_many_invites' using errcode = 'PT429';
    end if;
    loop
        new_code := private.new_invite_code();
        begin
            -- Only a drawing keeps a prompt; a plain Psst link ignores it.
            insert into public.invites (code, inviter_id, kind, max_uses, doodle, prompt)
            values (new_code, me, 'psst', 1, p_doodle,
                    case when p_doodle is not null then p_prompt end) returning * into inv;
            exit;
        exception when unique_violation then
            -- Code collision: try another.
        end;
    end loop;
    return jsonb_build_object('code', inv.code, 'expires_at', inv.expires_at, 'max_uses', inv.max_uses,
                              'kind', inv.kind, 'doodle', inv.doodle is not null, 'prompt', inv.prompt);
end;
$$;

revoke execute on function public.create_psst_invite(jsonb, integer) from public, anon, authenticated;
grant execute on function public.create_psst_invite(jsonb, integer) to authenticated;

-- The app's code check: "prompt" only while the link waits and has one, so every
-- other answer is exactly as before.
create or replace function public.preview_invite(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    inv public.invites;
    status text;
begin
    perform private.check_invite_attempts(me::text);
    select * into inv from public.invites where code = private.normalize_code(p_code);
    status := private.invite_status(inv, me);
    if status in ('invalid', 'used', 'revoked', 'expired') then
        perform private.note_invite_miss(me::text);
    end if;
    return jsonb_build_object(
        'status', status,
        'kind', coalesce(inv.kind, 'code'),
        'inviter_name', case when status in ('pending', 'already_connected')
            then (select display_name from public.profiles where id = inv.inviter_id) end
    ) || case when status = 'pending' and inv.doodle is not null and inv.prompt is not null
              then jsonb_build_object('prompt', inv.prompt) else '{}'::jsonb end;
end;
$$;

create or replace function public.accept_invite(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    me uuid := private.require_user();
    inv public.invites;
    status text;
    conn_id uuid;
    held boolean := false;
begin
    if not exists (select 1 from public.profiles where id = me) then
        raise exception 'profile_required' using errcode = 'PT409';
    end if;
    perform private.check_invite_attempts(me::text);
    -- The row lock makes concurrent joins on one code take turns, so uses never passes max_uses.
    select * into inv from public.invites where code = private.normalize_code(p_code) for update;
    status := private.invite_status(inv, me);

    if status = 'pending' then
        insert into public.connections (user_a, user_b)
        values (least(me, inv.inviter_id), greatest(me, inv.inviter_id))
        returning id into conn_id;
        -- The drawing (and its prompt) moves to their first moment; the link keeps no copy.
        update public.invites set uses = uses + 1, accepted_by = me, accepted_at = now(), doodle = null, prompt = null
        where id = inv.id;
        insert into private.invite_uses (invite_id, user_id) values (inv.id, me)
        on conflict (invite_id, user_id) do update set accepted_at = now();
        -- 5A: the Psst the link was holding (or its doodle) arrives as their first,
        -- sent when the link was. A doodle keeps the daily prompt it answers (1.0.14, 3A).
        if inv.kind = 'psst' then
            insert into public.signal_events (id, connection_id, sender_id, recipient_id, effect_id, doodle, prompt, created_at)
            values (gen_random_uuid(), conn_id, inv.inviter_id, me,
                    case when inv.doodle is null then 'psst' else 'doodle' end, inv.doodle,
                    case when inv.doodle is not null then inv.prompt end, inv.created_at);
            held := true;
        end if;
        status := 'accepted';
    elsif status = 'already_connected' then
        select id into conn_id from public.connections
        where user_a = least(me, inv.inviter_id) and user_b = greatest(me, inv.inviter_id);
    elsif status = 'own' then
        raise exception 'invite_own' using errcode = 'PT409';
    else
        -- A miss: counted, then refused without raising so the count is kept.
        perform private.note_invite_miss(me::text);
        return private.refusal('invite_' || status, case status
            when 'invalid' then 404
            when 'used' then 409
            else 410 end);
    end if;
    return jsonb_build_object('status', status, 'connection_id', conn_id, 'held_psst', held);
end;
$$;

-- The web page and its preview: that a drawing is waiting and, now, the prompt it
-- answers (a number; the page has the English captions). Still never the strokes.
create or replace function public.public_invite_card(p_code text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
    inv public.invites;
begin
    select * into inv from public.invites where code = private.normalize_code(p_code);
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

-- Cancelling a doodle link drops its drawing, and its prompt, straight away.
create or replace function private.drop_revoked_doodle() returns trigger
language plpgsql set search_path = '' as $$
begin
    if new.revoked_at is not null then
        new.doodle := null;
        new.prompt := null;
    end if;
    return new;
end;
$$;
