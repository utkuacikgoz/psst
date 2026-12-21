-- Notifications in the reader's language (owner pick 8A, 1.0.11 round; texts approved on
-- the "Psst Notifications" page). Every push function now also returns the reader's app
-- build, and the recap, streak reminder and quiet week return their text as keys with
-- values ('loc'). The edge functions send iOS those keys only for build 52 (1.0.12) and
-- later, whose string catalog has them; older apps get the same English as before.
-- Each function below is its latest definition with only those fields added.

create or replace function public.push_targets(p_event_id uuid) returns jsonb
language sql security definer set search_path = '' as $$
    select jsonb_build_object(
        'event_id',s.id,'connection_id',s.connection_id,
        'effect_id',case when s.effect_id = 'super_psst' and not r.super_effects_enabled then 'psst' else s.effect_id end,
        'same_moment',s.same_moment,
        'sound',case when s.effect_id = 'super_psst' and r.super_effects_enabled then 'psst-super.wav' else r.notification_sound end,
        'push_status',s.push_status,'sender_name',p.display_name,'app_build',r.app_build,
        'word',case when s.effect_id = 'psst' then private.word_of(s.sender_id) end,
        'tokens',coalesce((select jsonb_agg(jsonb_build_object('token',t.token,'environment',t.environment))
                          from public.device_tokens t where t.user_id = s.recipient_id),'[]'::jsonb))
    from public.signal_events s
    join public.profiles p on p.id = s.sender_id
    join public.profiles r on r.id = s.recipient_id where s.id = p_event_id;
$$;

create or replace function public.joined_push_targets(p_connection_id uuid) returns jsonb
language sql security definer set search_path = '' as $$
    select jsonb_build_object(
        'connection_id', c.id,
        'joiner_name', j.display_name,
        'held_psst', inv.kind = 'psst',
        'held_doodle', inv.kind = 'psst' and exists (
            select 1 from public.signal_events s
            where s.connection_id = c.id and s.sender_id = inv.inviter_id and s.effect_id = 'doodle'),
        'sound', r.notification_sound,
        'app_build', r.app_build,
        'tokens', coalesce((select jsonb_agg(jsonb_build_object('token', t.token, 'environment', t.environment))
                            from public.device_tokens t where t.user_id = inv.inviter_id), '[]'::jsonb))
    from public.connections c
    join lateral (
        select i.inviter_id, i.kind, u.user_id as joiner_id from private.invite_uses u
        join public.invites i on i.id = u.invite_id
        where i.inviter_id in (c.user_a, c.user_b) and u.user_id in (c.user_a, c.user_b)
        order by u.accepted_at desc limit 1
    ) inv on true
    join public.profiles j on j.id = inv.joiner_id
    join public.profiles r on r.id = inv.inviter_id
    where c.id = p_connection_id;
$$;

create or replace function public.invite_reminder_targets() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    result jsonb;
begin
    with due as (
        update public.invites i set reminded_at = now()
        where i.kind = 'psst'
          and i.reminded_at is null
          and i.uses = 0
          and i.accepted_at is null
          and i.revoked_at is null
          and i.expires_at > now()
          and i.created_at <= now() - interval '5 days'
          -- Only apps that open the share sheet from this push (build 40 and later);
          -- an older app's link waits and is reminded once its sender updates.
          and exists (select 1 from public.profiles pr
                      where pr.id = i.inviter_id and coalesce(pr.app_build, 0) >= 40)
        returning i.inviter_id, i.code,
            case when i.kind = 'code' then 'code' when i.doodle is not null then 'doodle' else 'psst' end as kind
    )
    select coalesce(jsonb_agg(jsonb_build_object(
        'user_id', d.inviter_id,
        'code', d.code,
        'kind', d.kind,
        'sound', p.notification_sound,
        'app_build', p.app_build,
        'tokens', coalesce((select jsonb_agg(jsonb_build_object('token', t.token, 'environment', t.environment))
                            from public.device_tokens t where t.user_id = d.inviter_id), '[]'::jsonb))), '[]'::jsonb)
    into result
    from due d
    join public.profiles p on p.id = d.inviter_id;
    return result;
end;
$$;

create or replace function public.recap_push_targets() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    p record;
    week_end date;
    recap jsonb;
    title text; body text; first_line text; loc jsonb;
    result jsonb := '[]'::jsonb;
begin
    for p in
        select pr.id, pr.notification_sound, pr.app_build
        from public.profiles pr
        where pr.weekly_recap
          -- Only apps that have the recap and its off switch (1.0.5 is build 26 and later).
          and coalesce(pr.app_build, 0) >= 26
          and extract(isodow from (now() at time zone coalesce(pr.time_zone, 'UTC'))) = 7
          and extract(hour from (now() at time zone coalesce(pr.time_zone, 'UTC'))) >= 18
    loop
        week_end := private.local_day(p.id, now());
        if exists (select 1 from private.recap_state where user_id = p.id and last_week >= week_end) then
            continue;
        end if;
        recap := private.recap_for(p.id, week_end);
        insert into private.recap_state as rs (user_id, last_week, last_top, prev_top)
        values (p.id, week_end, (recap #>> '{top,connection_id}')::uuid, null)
        on conflict (user_id) do update set
            prev_top = rs.last_top, last_top = excluded.last_top, last_week = excluded.last_week;
        continue when (recap ->> 'total')::int = 0;

        title := 'Your week: ' || (recap ->> 'total') || case when (recap ->> 'total')::int = 1 then ' Psst' else ' Pssts' end;
        first_line := case
            when (recap #>> '{top,still}')::boolean then 'is still your #1.'
            when exists (select 1 from private.recap_state where user_id = p.id and prev_top is not null) then 'is your new #1.'
            else 'is your #1.' end;
        body := (recap #>> '{top,name}') || ' ' || first_line;
        loc := jsonb_build_object('title', case when (recap ->> 'total')::int = 1
            then jsonb_build_object('key', 'Your week: 1 Psst')
            else jsonb_build_object('key', 'Your week: %@ Pssts', 'args', jsonb_build_array(recap ->> 'total')) end);
        if recap -> 'streak' <> 'null'::jsonb then
            body := body || ' You and ' || (recap #>> '{streak,name}') || ' are on a '
                || (recap #>> '{streak,days}') || '-day streak.';
            loc := loc || jsonb_build_object('body', jsonb_build_object(
                'key', '%1$@ ' || first_line || ' You and %2$@ are on a %3$@-day streak.',
                'args', jsonb_build_array(recap #>> '{top,name}', recap #>> '{streak,name}', recap #>> '{streak,days}')));
        else
            loc := loc || jsonb_build_object('body', jsonb_build_object(
                'key', '%@ ' || first_line, 'args', jsonb_build_array(recap #>> '{top,name}')));
        end if;
        result := result || jsonb_build_array(jsonb_build_object(
            'user_id', p.id, 'title', title, 'body', body, 'sound', p.notification_sound,
            'loc', loc, 'app_build', p.app_build,
            'tokens', coalesce((select jsonb_agg(jsonb_build_object('token', t.token, 'environment', t.environment))
                                from public.device_tokens t where t.user_id = p.id), '[]'::jsonb)));
    end loop;
    return result;
end;
$$;

create or replace function private.streak_reminder_targets_at(p_now timestamptz) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    p record;
    today date;
    risk record;
    result jsonb := '[]'::jsonb;
begin
    for p in
        select pr.id, pr.notification_sound, pr.app_build
        from public.profiles pr
        where pr.streak_reminders
          and extract(hour from (p_now at time zone coalesce(pr.time_zone, 'UTC'))) >= 20
    loop
        today := private.local_day(p.id, p_now);
        continue when exists (select 1 from private.streak_reminder_state where user_id = p.id and last_day >= today);

        select c.id, o.display_name as name, private.streak_days_on(c.id, today) as days,
               (s.last_day = today - 1 and private.pair_freezer(c.id, today) is not null) as frozen_ok into risk
        from public.connections c
        join private.pair_streaks s on s.connection_id = c.id
        join public.profiles o on o.id = case when c.user_a = p.id then c.user_b else c.user_a end
        where p.id in (c.user_a, c.user_b)
          and s.last_day < today
          and private.streak_days_on(c.id, today) >= 3
          and not exists (select 1 from public.blocks b
                          where (b.blocker_id = p.id and b.blocked_id = o.id)
                             or (b.blocker_id = o.id and b.blocked_id = p.id))
        order by 3 desc, o.display_name, c.id
        limit 1;
        continue when risk.id is null;

        -- The claim: only one run gets past this per person per day.
        insert into private.streak_reminder_state as st (user_id, last_day) values (p.id, today)
        on conflict (user_id) do update set last_day = excluded.last_day where st.last_day < excluded.last_day;
        continue when not found;

        result := result || jsonb_build_array(jsonb_build_object(
            'user_id', p.id,
            'connection_id', risk.id,
            'body', 'Your ' || risk.days || '-day streak with ' || risk.name
                    || case when risk.frozen_ok then ' needs a Psst today 🔥' else ' ends at midnight 🔥' end,
            'loc', jsonb_build_object('body', jsonb_build_object(
                'key', case when risk.frozen_ok then 'Your %1$@-day streak with %2$@ needs a Psst today 🔥'
                            else 'Your %1$@-day streak with %2$@ ends at midnight 🔥' end,
                'args', jsonb_build_array(risk.days::text, risk.name))),
            'app_build', p.app_build,
            'sound', p.notification_sound,
            'tokens', coalesce((select jsonb_agg(jsonb_build_object('token', t.token, 'environment', t.environment))
                                from public.device_tokens t where t.user_id = p.id), '[]'::jsonb)));
    end loop;
    return result;
end;
$$;

create or replace function private.quiet_week_targets_at(p_now timestamptz) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    p record;
    week_end date;
    st private.quiet_week_state;
    this_week jsonb; last_week jsonb;
    top uuid; other uuid;
    result jsonb := '[]'::jsonb;
begin
    for p in
        select pr.id, pr.notification_sound, pr.app_build
        from public.profiles pr
        where pr.weekly_recap
          and extract(isodow from (p_now at time zone coalesce(pr.time_zone, 'UTC'))) = 7
          and extract(hour from (p_now at time zone coalesce(pr.time_zone, 'UTC'))) >= 18
    loop
        week_end := private.local_day(p.id, p_now);
        select * into st from private.quiet_week_state where user_id = p.id;
        continue when st.last_checked >= week_end;

        -- The claim: one look per person per Sunday, even with two runs at once.
        insert into private.quiet_week_state as q (user_id, last_checked) values (p.id, week_end)
        on conflict (user_id) do update set last_checked = excluded.last_checked
            where q.last_checked is null or q.last_checked < excluded.last_checked;
        continue when not found;

        continue when st.last_sent > week_end - 21;
        this_week := private.recap_for(p.id, week_end);
        continue when (this_week ->> 'total')::int > 0;
        last_week := private.recap_for(p.id, week_end - 7);
        continue when (last_week ->> 'total')::int = 0;
        top := (last_week #>> '{top,connection_id}')::uuid;
        continue when top is null;

        select case when c.user_a = p.id then c.user_b else c.user_a end into other
        from public.connections c where c.id = top and p.id in (c.user_a, c.user_b);
        continue when other is null;
        continue when exists (select 1 from public.blocks b
                              where (b.blocker_id = p.id and b.blocked_id = other)
                                 or (b.blocker_id = other and b.blocked_id = p.id));

        update private.quiet_week_state set last_sent = week_end where user_id = p.id;
        result := result || jsonb_build_array(jsonb_build_object(
            'user_id', p.id,
            'connection_id', top,
            'body', 'Quiet week. Psst ' || (select display_name from public.profiles where id = other) || '?',
            'loc', jsonb_build_object('body', jsonb_build_object(
                'key', 'Quiet week. Psst %@?',
                'args', jsonb_build_array((select display_name from public.profiles where id = other)))),
            'app_build', p.app_build,
            'sound', p.notification_sound,
            'tokens', coalesce((select jsonb_agg(jsonb_build_object('token', t.token, 'environment', t.environment))
                                from public.device_tokens t where t.user_id = p.id), '[]'::jsonb)));
    end loop;
    return result;
end;
$$;
