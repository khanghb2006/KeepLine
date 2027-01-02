-- KL-02: science features were dropped, so new accounts no longer get math/chemistry tags.
-- Existing accounts keep their tags. Privileges and the trigger stay as they were.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, plan, plan_expires_at)
    values (new.id, 'free', null);

    insert into public.tags (user_id, name)
    values
        (new.id, 'động lực'),
        (new.id, 'tình yêu'),
        (new.id, 'nghị luận');

    return new;
end;
$$;
