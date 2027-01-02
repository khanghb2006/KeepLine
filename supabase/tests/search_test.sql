-- KL-06. Run on a disposable local database. Fixtures never leave this transaction.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users(id) values
 ('10000000-0000-4000-8000-000000000001'),
 ('10000000-0000-4000-8000-000000000002');

insert into books(id,user_id,title,author) values
 ('20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','Dế Mèn','Tô Hoài'),
 ('20000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000002','Sách riêng B','Người viết');

insert into notes(user_id,type,title,content,answer,book_id) values
 ('10000000-0000-4000-8000-000000000001','problem','Nghị luận xã hội','Chung 100% a_b','biệt thức','20000000-0000-4000-8000-000000000001'),
 ('10000000-0000-4000-8000-000000000001','note',null,'Đường đi 1000 axb',null,null),
 ('10000000-0000-4000-8000-000000000001','quote',null,$txt$duong di \ '$txt$,null,null),
 ('10000000-0000-4000-8000-000000000002','note','Chung','Riêng B',null,'20000000-0000-4000-8000-000000000002');

select ok(not prosecdef and provolatile = 's' and proconfig @> array['search_path=""'],
          '14 invoker, stable, fixed path')
from pg_proc where oid='public.search_notes(text)'::regprocedure;
select ok(not exists(select from pg_proc, lateral aclexplode(proacl) a
                     where oid='public.search_notes(text)'::regprocedure
                       and a.grantee=0 and a.privilege_type='EXECUTE'), '14 public');
select ok(not has_function_privilege('anon','public.search_notes(text)','EXECUTE'), '14 anon');
select ok(has_function_privilege('authenticated','public.search_notes(text)','EXECUTE'), '14 authenticated');

-- Keep pgTAP bookkeeping in the test runner while executing RPCs as the caller.
set local role anon;
select throws_ok($$select * from public.search_notes('x')$$,'42501',null,'13 anon');
reset role;
set local request.jwt.claim.sub = '';
set local request.jwt.claims = '{"role":"authenticated"}';
set local role authenticated;
select ok(auth.uid() is null, '13 missing UID');
select is_empty('select * from public.search_notes(null)','13 missing sub sees nothing');
set local request.jwt.claims = '{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}';
select is(auth.uid(),'10000000-0000-4000-8000-000000000001'::uuid,'13 A');
select is((select array_agg(title) from search_notes(q)), array['Nghị luận xã hội'], '01 '||q)
from (values ('nghi luan'),('nghị'),('NGHỊ LUẬN'),('nghi hoai'),
             (E'  luan\tnghi\nnghi '),('100%'),('a_b')) terms(q);
select is((select count(*) from search_notes(q)),2::bigint,'02 '||q)
from (values ('duong di'),('ĐƯỜNG ĐI')) terms(q);
-- The answer remains in the owner's row but is absent from both matching and output.
select is_empty($$select * from search_notes('biet thuc')$$, '03a hidden answer only');
select is_empty($$select * from search_notes('nghị biệt')$$, '03a one hidden term');
select is((select id from search_notes('nghi luan')),
          (select id from notes where title='Nghị luận xã hội'), '03b original ID');
select is((select content from search_notes('nghi luan')),
          'Chung 100% a_b', '03b visible content');
select is((select answer from search_notes('nghi luan')), null::text, '03b legacy column masked');
select is((select answer from notes where title='Nghị luận xã hội'),
          'biệt thức', '03b original answer preserved');
select is((select books->>'title' from search_notes(q)), 'Dế Mèn','04 title '||q)
from (values ('de men'),('to hoai')) terms(q);
select is((select books->>'author' from search_notes('to hoai')), 'Tô Hoài','04 author');
select is_empty($$select * from search_notes('nghi hoai zzz')$$,'05 all terms');
select is((select count(*) from search_notes(q)),1::bigint,'07 literal '||q)
from (values (chr(92)),(chr(39))) terms(q);
select is((select content from search_notes('1000') where books is null), 'Đường đi 1000 axb','08 missing book');
select is((select count(*) from search_notes(q)),3::bigint,'09 '||quote_nullable(q))
from (values (null::text),(''),(E' \t ')) terms(q);
select is_empty($$select * from search_notes('zzz')$$,'10 no results');
select is((select array_agg(content) from search_notes('chung')),array['Chung 100% a_b'],'12 A shared');
select is_empty($$select * from search_notes('rieng b')$$,'12 A cannot read B');
select is_empty($$select * from search_notes('sach rieng')$$,'12 A cannot read B book');

insert into notes(id,type,content,created_at)
select lpad(i::text,32,'0')::uuid,'note','paging', '2026-01-01'::date + (i % 2)
from generate_series(1,31) i;
select is(array(select id from search_notes('paging') limit 30),
          array(select lpad(i::text,32,'0')::uuid from generate_series(1,31) i
                order by i % 2 desc, i limit 30),'11 first page');
select is(array(select id from search_notes('paging') offset 30 limit 30),
          array[lpad('30',32,'0')::uuid],'11 last page');
reset role;

set local request.jwt.claims = '{"sub":"10000000-0000-4000-8000-000000000002","role":"authenticated"}';
set local role authenticated;
select is(auth.uid(),'10000000-0000-4000-8000-000000000002'::uuid,'13 B');
select is((select array_agg(content) from search_notes('chung')),array['Riêng B'],'12 B shared');
select is_empty($$select * from search_notes('duong')$$,'12 B cannot read A');
select is_empty($$select * from search_notes('to hoai')$$,'12 B cannot read A book');
reset role;
select * from finish();
rollback;
