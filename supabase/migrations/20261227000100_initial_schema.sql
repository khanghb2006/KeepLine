-- KL-02: initial schema, per-user isolation and account bootstrap.
-- All objects are scoped to the application. Run in a fresh Supabase local project.

-- 1. Tables and seed data ----------------------------------------------------

create table public.plan_limits (
    plan text primary key,
    daily_ai integer not null,
    storage_bytes bigint not null,
    constraint plan_limits_valid_plan check (plan in ('free', 'pro')),
    constraint plan_limits_daily_ai_nonnegative check (daily_ai >= 0),
    constraint plan_limits_storage_bytes_nonnegative check (storage_bytes >= 0)
);

-- Decimal GB; bigint is necessary for the 5 GB Pro plan.
insert into public.plan_limits (plan, daily_ai, storage_bytes)
values ('free', 5, 500000000), ('pro', 10, 5000000000);

create table public.profiles (
    id uuid primary key,
    plan text not null default 'free',
    plan_expires_at timestamptz default null,
    constraint profiles_user_fk foreign key (id)
        references auth.users (id) on delete cascade,
    constraint profiles_plan_fk foreign key (plan)
        references public.plan_limits (plan),
    constraint profiles_valid_plan check (plan in ('free', 'pro'))
);

create table public.books (
    id uuid primary key default pg_catalog.gen_random_uuid(),
    user_id uuid not null default auth.uid(),
    title text not null,
    author text,
    isbn text,
    cover_url text,
    constraint books_user_fk foreign key (user_id)
        references auth.users (id) on delete cascade,
    constraint books_id_user_unique unique (id, user_id),
    constraint books_title_not_blank check (title ~ '[^[:space:]]')
);

create table public.notes (
    id uuid primary key default pg_catalog.gen_random_uuid(),
    user_id uuid not null default auth.uid(),
    type text not null,
    title text,
    content text not null,
    answer text,
    book_id uuid,
    page text,
    image_path text,
    created_at timestamptz not null default pg_catalog.now(),
    updated_at timestamptz not null default pg_catalog.now(),
    constraint notes_user_fk foreign key (user_id)
        references auth.users (id) on delete cascade,
    constraint notes_id_user_unique unique (id, user_id),
    -- MATCH SIMPLE permits no book (book_id NULL) but rejects another owner's book.
    constraint notes_book_owner_fk foreign key (book_id, user_id)
        references public.books (id, user_id) match simple
        on delete no action not deferrable,
    constraint notes_valid_type check (type in ('quote', 'note', 'formula', 'problem')),
    constraint notes_content_not_blank check (content ~ '[^[:space:]]')
);

create table public.tags (
    id uuid primary key default pg_catalog.gen_random_uuid(),
    user_id uuid not null default auth.uid(),
    name text not null,
    constraint tags_user_fk foreign key (user_id)
        references auth.users (id) on delete cascade,
    constraint tags_id_user_unique unique (id, user_id),
    constraint tags_name_not_blank check (name ~ '[^[:space:]]')
);

-- user_id in this junction table is intentional. The two composite FKs protect
-- both endpoints even in administrative operations which bypass RLS.
create table public.note_tags (
    note_id uuid not null,
    tag_id uuid not null,
    user_id uuid not null default auth.uid(),
    constraint note_tags_pkey primary key (note_id, tag_id),
    constraint note_tags_note_owner_fk foreign key (note_id, user_id)
        references public.notes (id, user_id) on delete cascade,
    constraint note_tags_tag_owner_fk foreign key (tag_id, user_id)
        references public.tags (id, user_id) on delete cascade
);

create table public.messages (
    id uuid primary key default pg_catalog.gen_random_uuid(),
    note_id uuid not null,
    user_id uuid not null default auth.uid(),
    role text not null,
    content text not null,
    created_at timestamptz not null default pg_catalog.now(),
    constraint messages_user_fk foreign key (user_id)
        references auth.users (id) on delete cascade,
    constraint messages_note_owner_fk foreign key (note_id, user_id)
        references public.notes (id, user_id) on delete cascade,
    constraint messages_valid_role check (role in ('user', 'assistant')),
    constraint messages_content_not_blank check (content ~ '[^[:space:]]')
);

-- 2. Indexes for owner isolation, relations and list pagination ---------------

create index books_user_id_idx on public.books (user_id);
create index notes_user_created_id_idx on public.notes (user_id, created_at desc, id);
create index notes_book_owner_idx on public.notes (book_id, user_id);
create index tags_user_id_idx on public.tags (user_id);
create index note_tags_user_id_idx on public.note_tags (user_id);
create index note_tags_tag_owner_idx on public.note_tags (tag_id, user_id);
-- The note_tags primary key already has note_id as its leading column.
create index messages_user_id_idx on public.messages (user_id);
create index messages_note_owner_created_id_idx
    on public.messages (note_id, user_id, created_at, id);

-- 3. Row-level security and explicit least-privilege grants ------------------

alter table public.plan_limits enable row level security;
alter table public.profiles enable row level security;
alter table public.books enable row level security;
alter table public.notes enable row level security;
alter table public.tags enable row level security;
alter table public.note_tags enable row level security;
alter table public.messages enable row level security;

-- Supabase can grant broad table permissions through default privileges.
-- Reset privileges only on these new tables; do not change global role grants.
revoke all privileges on table
    public.plan_limits, public.profiles, public.books, public.notes,
    public.tags, public.note_tags, public.messages
from public, anon, authenticated, service_role;

grant select on table public.plan_limits, public.profiles to authenticated;
grant select, insert, update, delete on table
    public.books, public.notes, public.tags, public.note_tags, public.messages
to authenticated;

-- service_role is exclusively for trusted server/admin use; it bypasses RLS
-- but is still subject to all relational constraints above.
grant select, insert, update, delete on table
    public.plan_limits, public.profiles, public.books, public.notes,
    public.tags, public.note_tags, public.messages
to service_role;

-- The plan configuration is shared, but still requires a real authenticated
-- identity. A request with the role but a missing UID must fail closed.
create policy plan_limits_select_authenticated on public.plan_limits
    for select to authenticated
    using ((select auth.uid()) is not null);

create policy profiles_select_owner on public.profiles
    for select to authenticated
    using (id = (select auth.uid()));

-- Separate policies per command make old-row and new-row checks explicit.
-- The UID is derived from the trusted auth session, never request metadata.
create policy books_select_owner on public.books
    for select to authenticated
    using (user_id = (select auth.uid()));
create policy books_insert_owner on public.books
    for insert to authenticated
    with check (user_id = (select auth.uid()));
create policy books_update_owner on public.books
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));
create policy books_delete_owner on public.books
    for delete to authenticated
    using (user_id = (select auth.uid()));

create policy notes_select_owner on public.notes
    for select to authenticated
    using (user_id = (select auth.uid()));
create policy notes_insert_owner on public.notes
    for insert to authenticated
    with check (user_id = (select auth.uid()));
create policy notes_update_owner on public.notes
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));
create policy notes_delete_owner on public.notes
    for delete to authenticated
    using (user_id = (select auth.uid()));

create policy tags_select_owner on public.tags
    for select to authenticated
    using (user_id = (select auth.uid()));
create policy tags_insert_owner on public.tags
    for insert to authenticated
    with check (user_id = (select auth.uid()));
create policy tags_update_owner on public.tags
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));
create policy tags_delete_owner on public.tags
    for delete to authenticated
    using (user_id = (select auth.uid()));

create policy note_tags_select_owner on public.note_tags
    for select to authenticated
    using (user_id = (select auth.uid()));
create policy note_tags_insert_owner on public.note_tags
    for insert to authenticated
    with check (user_id = (select auth.uid()));
create policy note_tags_update_owner on public.note_tags
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));
create policy note_tags_delete_owner on public.note_tags
    for delete to authenticated
    using (user_id = (select auth.uid()));

create policy messages_select_owner on public.messages
    for select to authenticated
    using (user_id = (select auth.uid()));
create policy messages_insert_owner on public.messages
    for insert to authenticated
    with check (user_id = (select auth.uid()));
create policy messages_update_owner on public.messages
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));
create policy messages_delete_owner on public.messages
    for delete to authenticated
    using (user_id = (select auth.uid()));

-- 4. Deterministic account bootstrap and server-managed note timestamps -------

-- An auth signup must create a profile and all default tags in the same
-- transaction. No client privileges or JWT user metadata are used here.
-- SECURITY DEFINER is required because the auth trigger writes protected tables.
create function public.handle_new_user()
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
        (new.id, 'nghị luận'),
        (new.id, 'toán'),
        (new.id, 'hoá');

    return new;
end;
$$;

revoke all privileges on function public.handle_new_user()
    from public, anon, authenticated, service_role;

create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

create function public.set_notes_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
    new.updated_at := pg_catalog.now();
    return new;
end;
$$;

revoke all privileges on function public.set_notes_updated_at()
    from public, anon, authenticated, service_role;

create trigger on_notes_updated
    before update on public.notes
    for each row execute function public.set_notes_updated_at();
