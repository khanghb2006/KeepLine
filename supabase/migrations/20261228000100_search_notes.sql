-- KL-06: match all terms before paging, with the caller's RLS policies.
create extension if not exists unaccent with schema extensions;

create function public.search_notes(q text)
returns table (
    id uuid, type text, title text, content text, answer text, book_id uuid,
    page text, image_path text, created_at timestamptz, updated_at timestamptz,
    books jsonb
)
language sql stable security invoker
set search_path = ''
as $$
    select n.id, n.type, n.title, n.content, n.answer, n.book_id,
           n.page, n.image_path, n.created_at, n.updated_at,
           case when b.id is not null then
               jsonb_build_object('id', b.id, 'title', b.title, 'author', b.author)
           end
    from public.notes n
    left join public.books b on (b.id, b.user_id) = (n.book_id, n.user_id)
    where n.user_id = (select auth.uid())
      and not exists (
          select 1
          from regexp_split_to_table(
              lower(extensions.unaccent(coalesce(q, ''))), '[[:space:]]+'
          ) as terms(word)
          where word <> ''
            and strpos(lower(extensions.unaccent(concat_ws(' ',
                n.title, n.content, n.answer, b.title, b.author
            ))), word) = 0
      )
    order by n.created_at desc, n.id asc;
$$;

revoke execute on function public.search_notes(text) from public, anon;
grant execute on function public.search_notes(text) to authenticated;
