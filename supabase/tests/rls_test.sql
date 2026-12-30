-- KL-02. Only run against a disposable local Supabase database.
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

-- Keep assertions under the test runner. Execute the supplied statement as
-- the actual client role and return the SQLSTATE, row count or scalar result.
create function pg_temp.check_as(actor text, uid uuid, stmt text, expected text,
                                label text, scalar boolean default false)
returns text language plpgsql security invoker as $$
declare
    actual text;
    affected bigint;
    previous_claims text := current_setting('request.jwt.claims', true);
    previous_sub text := current_setting('request.jwt.claim.sub', true);
begin
    perform set_config('request.jwt.claim.sub',coalesce(uid::text,''),true);
    perform set_config('request.jwt.claims',
        jsonb_strip_nulls(jsonb_build_object('sub',uid,'role',actor))::text,true);
    execute format('set local role %I',actor);
    if current_user <> actor or auth.uid() is distinct from uid then
        raise exception 'Invalid test context % %', actor, uid;
    end if;
    begin
        if scalar then
            execute stmt into actual;
        else
            execute stmt;
            get diagnostics affected = row_count;
            actual := affected::text;
        end if;
    exception when others then
        actual := sqlstate;
        if actual is distinct from expected then
            raise warning '%: % %',label,sqlstate,sqlerrm;
        end if;
    end;
    reset role;
    perform set_config('request.jwt.claims',coalesce(previous_claims,''),true);
    perform set_config('request.jwt.claim.sub',coalesce(previous_sub,''),true);
    return is(actual,expected,concat_ws(' ',label,actor,uid));
end;
$$;

-- Short deterministic keys keep paired owner tests readable.
create function pg_temp.k(i int) returns uuid language sql immutable as $$
    select ('c0000000-0000-4000-8000-' || lpad(i::text,12,'0'))::uuid
$$;

-- M01-M08, G01-G04, G08. Compare every application table with its contract.
create temp table expected_schema(name text, columns text, pk text, foreign_keys int);
insert into expected_schema values
 ('profiles','id plan plan_expires_at','id',2),
 ('plan_limits','plan daily_ai storage_bytes','plan',0),
 ('books','id user_id title author isbn cover_url','id',1),
 ('notes','id user_id type title content answer book_id page image_path created_at updated_at','id',2),
 ('tags','id user_id name','id',1),
 ('note_tags','note_id tag_id user_id','note_id, tag_id',2),
 ('messages','id note_id user_id role content created_at','id',2);

select has_table('public'::name,name::name,'M01 '||name) from expected_schema;
select is((select string_agg(column_name,' ' order by ordinal_position)
           from information_schema.columns where table_schema='public' and table_name=s.name),
          columns,'M01 columns '||name) from expected_schema s;
select is(data_type::text,case
    when column_name in ('id','user_id','tag_id','note_id','book_id') then 'uuid'
    when column_name in ('created_at','updated_at','plan_expires_at') then 'timestamp with time zone'
    when column_name='storage_bytes' then 'bigint'
    when column_name='daily_ai' then 'integer' else 'text' end,
    'M02 type '||table_name||'.'||column_name)
from information_schema.columns join expected_schema on name=table_name where table_schema='public';
select is(is_nullable::text,case when column_name in
 ('author','isbn','cover_url','plan_expires_at','answer','book_id','page','image_path')
 or (table_name='notes' and column_name='title') then 'YES' else 'NO' end,
 'M01 nullable '||table_name||'.'||column_name)
from information_schema.columns join expected_schema on name=table_name where table_schema='public';
select is(column_default is not null,
    column_name in ('user_id','created_at','updated_at') or
    (column_name='id' and table_name<>'profiles') or
    (table_name='profiles' and column_name='plan'),
    'M01 default '||table_name||'.'||column_name)
from information_schema.columns join expected_schema on name=table_name where table_schema='public';

select is((select pg_get_constraintdef(oid) from pg_constraint where conrelid=('public.'||name)::regclass
    and contype='p'),'PRIMARY KEY ('||pk||')','M03 PK '||name) from expected_schema;
select is((select count(*)::int from pg_constraint where conrelid=('public.'||name)::regclass
    and contype='f'),foreign_keys,'M03 FK count '||name) from expected_schema;
select ok(exists(select from pg_constraint where conrelid=('public.'||name)::regclass
    and pg_get_constraintdef(oid)='UNIQUE (id, user_id)'), 'M03 unique '||name)
from unnest(array['notes','books','tags']) name;
select ok(exists(select from pg_constraint where conrelid=('public.'||tbl)::regclass
    and contype='f' and confrelid=target::regclass
    and pg_get_constraintdef(oid) like 'FOREIGN KEY ('||cols||') REFERENCES %('||refs||')%'
    and confdeltype::text=action and not condeferrable),'M03/M04 '||tbl||' '||cols)
from (values
 ('profiles','id','auth.users','id','c'),('profiles','plan','plan_limits','plan','a'),
 ('books','user_id','auth.users','id','c'),('notes','user_id','auth.users','id','c'),
 ('tags','user_id','auth.users','id','c'),('messages','user_id','auth.users','id','c'),
 ('notes','book_id, user_id','books','id, user_id','a'),
 ('note_tags','tag_id, user_id','tags','id, user_id','c'),
 ('note_tags','note_id, user_id','notes','id, user_id','c'),
 ('messages','note_id, user_id','notes','id, user_id','c')
) fk(tbl,cols,target,refs,action);

select ok((select relrowsecurity from pg_class where oid=('public.'||name)::regclass),
          'M05 RLS '||name) from expected_schema;
select is((select string_agg(cmd,',' order by cmd) from pg_policies
           where schemaname='public' and tablename=name),
          case when name in ('profiles','plan_limits') then 'SELECT'
               else 'DELETE,INSERT,SELECT,UPDATE' end,'M06 commands '||name)
from expected_schema;
select ok(roles = array['authenticated']::name[] and permissive='PERMISSIVE'
          and (cmd='INSERT' or qual like '%auth.uid()%')
          and (cmd not in ('UPDATE','INSERT') or with_check like '%auth.uid()%'),
          'M06 '||policyname)
from pg_policies join expected_schema on tablename=name where schemaname='public';

select ok(exists(select from pg_trigger t join pg_proc p on p.oid=t.tgfoid
          where t.tgrelid=src::regclass and t.tgtype=kind and p.oid=fn::regprocedure
          and t.tgenabled='O' and p.prosecdef=privileged and p.proconfig @> array['search_path=""']),
          'M07 '||fn)
from (values ('auth.users',5,'public.handle_new_user()',true),
             ('public.notes',19,'public.set_notes_updated_at()',false)) f(src,kind,fn,privileged);
select ok(exists(select from pg_indexes where schemaname='public' and tablename=tbl
                 and indexdef like '%('||cols||')%'),'M08 '||tbl||' '||cols)
from (values ('books','user_id'),('notes','user_id, created_at DESC, id'),
 ('notes','book_id, user_id'),('tags','user_id'),('note_tags','user_id'),
 ('note_tags','tag_id, user_id'),('messages','user_id'),('messages','note_id, user_id, created_at, id')
) idx(tbl,cols);

select is(has_table_privilege(actor,'public.'||name,priv),
          actor <> 'anon' and (priv='SELECT' or
          (priv in ('INSERT','UPDATE','DELETE') and
          (actor='service_role' or name not in ('profiles','plan_limits')))),
          'G01-G03/G08 '||actor||' '||name||' '||priv)
from expected_schema cross join unnest(array['anon','authenticated','service_role']) actor
cross join unnest(array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER']) priv;
select ok(not exists(select from pg_class c, lateral aclexplode(c.relacl) a
    where c.oid=('public.'||s.name)::regclass and a.grantee=0),'G03 PUBLIC '||name)
from expected_schema s;
select ok(not has_function_privilege(actor,fn,'execute'),'G04 '||actor||' '||fn)
from unnest(array['anon','authenticated']) actor,
     unnest(array['public.handle_new_user()','public.set_notes_updated_at()']) fn;
select ok(not exists(select from pg_proc p, lateral aclexplode(p.proacl) a
    where p.oid=fn::regprocedure and a.grantee=0),'G04 PUBLIC '||fn)
from unnest(array['public.handle_new_user()','public.set_notes_updated_at()']) fn;
select ok(not pg_has_role(actor,relowner,'usage'),'G04 owner '||actor||' '||name)
from expected_schema join pg_class on oid=('public.'||name)::regclass,
     unnest(array['anon','authenticated']) actor;
select diag('Client inherits CREATE on public: '||actor)
from unnest(array['anon','authenticated']) actor where has_schema_privilege(actor,'public','CREATE');

-- T01-T05: all profiles and the default tags must come from the real trigger.
select results_eq('select * from plan_limits order by plan',
    $$values ('free'::text,5,500000000::bigint), ('pro',10,5000000000::bigint)$$,'T01 seed');
insert into auth.users(id) values (pg_temp.k(1)),(pg_temp.k(2));
select lives_ok('insert into auth.users(id) values(pg_temp.k(3))','T04 signup C');
select is((select count(*) from profiles where id=pg_temp.k(i) and plan='free'
          and plan_expires_at is null),1::bigint,'T02/T04 profile '||i) from generate_series(1,3) i;
select is((select array_agg(name order by name) from tags where user_id=pg_temp.k(i)),
          array(select x from unnest(array['động lực','tình yêu','nghị luận','toán','hoá']) x order by x),
          'T03/T04 tags '||i) from generate_series(1,3) i;
alter table tags add constraint qs_reject_d check (user_id <> pg_temp.k(4));
select throws_ok('insert into auth.users(id) values(pg_temp.k(4))','23514',null,'T05 reject tags');
alter table tags drop constraint qs_reject_d;
select is_empty('select id from auth.users where id=pg_temp.k(4)','T05 users rollback');
select is_empty('select id from profiles where id=pg_temp.k(4)','T05 profile rollback');
select is_empty('select id from tags where user_id=pg_temp.k(4)','T05 tags rollback');
select is((select count(*) from tags where user_id in (pg_temp.k(1),pg_temp.k(2),pg_temp.k(3))),
          15::bigint,'T05 other tags intact');

-- Each owner has two independent rows for the ownership and FK checks.
insert into books(id,user_id,title)
select pg_temp.k(i*10+1),pg_temp.k(i),'book '||i from generate_series(1,2) i;
insert into notes(id,user_id,type,content,book_id)
select pg_temp.k(i*10+j),pg_temp.k(i),'note','note '||i||j,
       case when j=2 then pg_temp.k(i*10+1) end
from generate_series(1,2) i,generate_series(2,3) j;
insert into tags(id,user_id,name)
select pg_temp.k(i*10+j),pg_temp.k(i),'tag '||i||j
from generate_series(1,2) i,generate_series(4,5) j;
insert into note_tags(note_id,tag_id,user_id)
select pg_temp.k(i*10+2),pg_temp.k(i*10+4),pg_temp.k(i) from generate_series(1,2) i;
insert into messages(id,user_id,note_id,role,content)
select pg_temp.k(i*10+6),pg_temp.k(i),pg_temp.k(i*10+2),'user','msg '||i
from generate_series(1,2) i;

-- SQL for each table is executable on a valid fixture, even for negative cases.
create function pg_temp.ops(i int)
returns table(tbl text, predicate text, ins text, amendment text, transfer text)
language sql as $$
    select * from (values
     ('books','id=pg_temp.k(@1)','insert into books(user_id,title) values(pg_temp.k(@0),''new'')','title=''changed''','user_id=pg_temp.k(@0)'),
     ('notes','id=pg_temp.k(@2)','insert into notes(user_id,type,content) values(pg_temp.k(@0),''note'',''new'')','content=''changed''','user_id=pg_temp.k(@0)'),
     ('tags','id=pg_temp.k(@4)','insert into tags(user_id,name) values(pg_temp.k(@0),''new'')','name=''changed''','user_id=pg_temp.k(@0)'),
     ('note_tags','note_id=pg_temp.k(@2) and tag_id=pg_temp.k(@4)',
      'insert into note_tags(user_id,note_id,tag_id) values(pg_temp.k(@0),pg_temp.k(@3),pg_temp.k(@5))',
      'tag_id=pg_temp.k(@5)','user_id=pg_temp.k(@0),note_id=pg_temp.k(@3),tag_id=pg_temp.k(@5)'),
     ('messages','id=pg_temp.k(@6)',
      'insert into messages(user_id,note_id,role,content) values(pg_temp.k(@0),pg_temp.k(@2),''user'',''new'')',
      'content=''changed''','user_id=pg_temp.k(@0),note_id=pg_temp.k(@2)'),
     ('profiles','id=pg_temp.k(@0)','insert into profiles(id,plan) values(pg_temp.k(@0),''pro'')',
      'plan=''pro'',plan_expires_at=now()',null),
     ('plan_limits','plan=''free''','insert into plan_limits values(''free'',1,1)','daily_ai=1',null)
    ) as ops
$$;

-- Replace fixture references with literal UUIDs before running as a client.
create function pg_temp.fixture(stmt text, i int) returns text language plpgsql as $$
begin
    stmt := replace(stmt,'pg_temp.k(@0)',quote_literal(pg_temp.k(i)));
    for j in 1..9 loop
        stmt := replace(stmt,'pg_temp.k(@'||j||')',quote_literal(pg_temp.k(i*10+j)));
    end loop;
    return stmt;
end;
$$;

-- Snapshot complete rows to verify every failed write from the admin side.
create function pg_temp.snapshot(owner uuid) returns jsonb language sql as $$
    select jsonb_object_agg(name, rows) from (
      select 'books' name,jsonb_agg(b order by id) as rows from books b where user_id=owner
      union all select 'notes',jsonb_agg(n order by id) from notes n where user_id=owner
      union all select 'tags',jsonb_agg(t order by id) from tags t where user_id=owner
      union all select 'links',jsonb_agg(l order by note_id,tag_id) from note_tags l where user_id=owner
      union all select 'messages',jsonb_agg(m order by id) from messages m where user_id=owner
      union all select 'profiles',jsonb_agg(p) from profiles p where id=owner
      union all select 'limits',jsonb_agg(l order by plan) from plan_limits l
    ) data
$$;

create function pg_temp.isolation(i int) returns setof text language plpgsql as $$
declare
    other int := 3-i;
    uid uuid := pg_temp.k(i);
    a jsonb := pg_temp.snapshot(uid);
    b jsonb := pg_temp.snapshot(pg_temp.k(other));
    r record;
    sql text;
    own text;
    theirs text;
    cmd text;
    before_count int;
    actor text := 'authenticated';
begin
    return next pg_temp.check_as(actor,uid,'select * from profiles where id=auth.uid()','1','G05 own');
    return next pg_temp.check_as(actor,uid,format('select * from profiles where id=%L',pg_temp.k(other)),'0','G05 other');
    return next pg_temp.check_as(actor,uid,'select * from plan_limits','2','G07 plans');
    for r in select * from pg_temp.ops(i) loop
        own := pg_temp.fixture(r.predicate,i);
        theirs := pg_temp.fixture(r.predicate,other);
        if r.transfer is null then
            foreach cmd in array array[r.ins,'update '||r.tbl||' set '||r.amendment||' where '||own,
                                       'delete from '||r.tbl||' where '||own] loop
                return next pg_temp.check_as(actor,uid,pg_temp.fixture(cmd,i),'42501',
                    case when r.tbl='profiles' then 'G06 ' else 'G07 ' end||r.tbl||' '||split_part(cmd,' ',1));
                return next is(pg_temp.snapshot(uid),a,'G06/G07 unchanged '||r.tbl);
            end loop;
            continue;
        end if;
        sql := 'select bool_and(user_id=auth.uid()) and bool_or('||own||') from '||r.tbl;
        return next pg_temp.check_as(actor,uid,sql,'true','I01 '||r.tbl,true);
        return next pg_temp.check_as(actor,uid,'select * from '||r.tbl||' where '||theirs,'0','I02 '||r.tbl);
        return next pg_temp.check_as(actor,uid,pg_temp.fixture('update '||r.tbl||' set '||r.amendment||' where '||theirs,other),'0','I03 '||r.tbl);
        return next is(pg_temp.snapshot(pg_temp.k(other)),b,'I03 unchanged '||r.tbl);
        return next pg_temp.check_as(actor,uid,'delete from '||r.tbl||' where '||theirs,'0','I04 '||r.tbl);
        return next is(pg_temp.snapshot(pg_temp.k(other)),b,'I04 unchanged '||r.tbl);
        return next pg_temp.check_as(actor,uid,pg_temp.fixture(r.ins,other),'42501','I05 '||r.tbl);
        return next is(pg_temp.snapshot(pg_temp.k(other)),b,'I05 unchanged '||r.tbl);

        -- Move an unreferenced entity, or change both endpoints to valid foreign ones.
        if r.tbl='books' then
            insert into books(id,user_id,title) values (pg_temp.k(i*10+7),uid,'temporary');
            own := pg_temp.fixture('id=pg_temp.k(@7)',i);
        elsif r.tbl='notes' then
            own := pg_temp.fixture('id=pg_temp.k(@3)',i);
        elsif r.tbl='tags' then
            own := pg_temp.fixture('id=pg_temp.k(@5)',i);
        end if;
        return next pg_temp.check_as(actor,uid,'update '||r.tbl||' set '||
            pg_temp.fixture(r.transfer,other)||' where '||own,'42501','I06 '||r.tbl);
        if r.tbl='books' then delete from books where id=pg_temp.k(i*10+7); end if;
        return next is(pg_temp.snapshot(uid),a,'I06 unchanged '||r.tbl);
        return next is(pg_temp.snapshot(pg_temp.k(other)),b,'I06 other unchanged '||r.tbl);

        execute format('select count(*) from %I where user_id=$1',r.tbl) into before_count using uid;
        return next pg_temp.check_as(actor,uid,'update '||r.tbl||' set user_id=auth.uid()',before_count::text,'I07 '||r.tbl);
        return next is(pg_temp.snapshot(pg_temp.k(other)),b,'I07 other unchanged '||r.tbl);
    end loop;
end;
$$;
select * from pg_temp.isolation(1);
select * from pg_temp.isolation(2);

-- G08 trusted server operations.
select pg_temp.check_as('service_role',null,'select * from profiles where id in (pg_temp.k(1),pg_temp.k(2))','2','G08 read');
select pg_temp.check_as('service_role',null,'update profiles set plan=''pro'' where id=pg_temp.k(3)','1','G08 pro');
select is((select plan from profiles where id=pg_temp.k(3)),'pro','G08 persisted');
select pg_temp.check_as('service_role',null,'update profiles set plan=''free'' where id=pg_temp.k(3)','1','G08 restore');
select pg_temp.check_as('service_role',null,'insert into books(id,user_id,title) values(pg_temp.k(39),pg_temp.k(3),''C'')','1','G08 add');
select pg_temp.check_as('service_role',null,'delete from books where id=pg_temp.k(39)','1','G08 delete');

-- N01-N03. Reset both JWT settings for a request without a subject.
create temp table baseline as select i,pg_temp.snapshot(pg_temp.k(i)) data from generate_series(1,2) i;
select pg_temp.check_as(actor,null,pg_temp.fixture(stmt,1),
    case when actor='anon' or (action<>'select' and transfer is null) or action='insert'
         then '42501' else '0' end,
    case when actor='anon' then 'N01 ' when action='select' then 'N02 ' else 'N03 ' end||tbl||' '||action)
from pg_temp.ops(1),unnest(array['anon','authenticated']) actor,
lateral (values ('select','select * from '||tbl),('insert',ins),
                ('update','update '||tbl||' set '||amendment||' where '||predicate),
                ('delete','delete from '||tbl||' where '||predicate)) v(action,stmt);
select is(pg_temp.snapshot(pg_temp.k(i)),data,'N01-N03 unchanged '||i) from baseline;

-- U01-U05 and T06. Save generated IDs in the test runner for later checks.
create function pg_temp.owner_crud(i int) returns setof text language plpgsql as $$
declare
    uid uuid := pg_temp.k(i);
    actor text := 'authenticated';
    b uuid; n uuid; t uuid; m uuid;
    r record;
    sample text := E'  Học tập\n$E=mc^2$  ';
    kind text;
    role_name text;
    bad text;
    fields text;
    insert_sql text;
    edit_sql text;
    key_sql text;
    code text;
    old_row text;
begin
    execute 'set local role authenticated';
    perform set_config('request.jwt.claims',json_build_object('sub',uid,'role',actor)::text,true);
    if auth.uid() is distinct from uid or current_user <> actor then raise exception 'bad context'; end if;
    insert into books(title) values('Sách') returning id into b;
    insert into notes(type,content,updated_at) values('quote','Nội dung','2000-01-01') returning id into n;
    insert into tags(name) values('Tag mới') returning id into t;
    insert into note_tags(note_id,tag_id) values(n,t);
    insert into messages(note_id,role,content) values(n,'user','Hỏi') returning id into m;
    reset role;
    for r in select * from (values
        ('U01','books',format('id=%L',b),'author is null and isbn is null and cover_url is null'),
        ('U02','notes',format('id=%L',n),'created_at=now() and book_id is null and title is null and answer is null and page is null and image_path is null'),
        ('U03','tags',format('id=%L',t),'name=''Tag mới'''),
        ('U04','note_tags',format('note_id=%L and tag_id=%L',n,t),'true'),
        ('U05','messages',format('id=%L',m),'created_at=now() and content=''Hỏi''')
    ) f(label,tbl,pk,condition) loop
        return next pg_temp.check_as(actor,uid,format('select * from %I where %s and user_id=auth.uid() and %s',
            r.tbl,r.pk,r.condition),'1',r.label||' defaults '||r.tbl);
    end loop;
    return next pg_temp.check_as(actor,uid,format('update books set title=''Đại số'', author=''Tác giả'',isbn=''0012X'' where id=%L',b),'1','U01 edit');
    return next pg_temp.check_as(actor,uid,format('select * from books where id=%L and title=''Đại số'' and author=''Tác giả'' and isbn=''0012X'' and cover_url is null',b),'1','V06/V07 ISBN');
    return next pg_temp.check_as(actor,uid,format('update notes set content=%L,book_id=%L,page=''12–13'',updated_at=''1999-01-01'' where id=%L',sample,b,n),'1','U02 edit');
    return next pg_temp.check_as(actor,uid,format('select * from notes where id=%L and content=%L and page=''12–13'' and book_id=%L and updated_at=now() and updated_at>''2000-01-01'' and created_at=now() and user_id=auth.uid()',n,sample,b),'1','T06/V06 timestamp and content');
    return next pg_temp.check_as(actor,uid,format('update notes set page=''iv'' where id=%L',n),'1','V06 roman page');
    return next pg_temp.check_as(actor,uid,format('select * from notes where id=%L and page=''iv''',n),'1','V06 read page');
    return next pg_temp.check_as(actor,uid,format('update tags set name=''Tác phẩm'' where id=%L',t),'1','U03 edit');
    return next pg_temp.check_as(actor,uid,format('select * from tags where id=%L and name=''Tác phẩm''',t),'1','U03 read');
    return next pg_temp.check_as(actor,uid,format('update note_tags set tag_id=%L where note_id=%L',pg_temp.k(i*10+5),n),'1','U04 edit');
    return next pg_temp.check_as(actor,uid,format('select * from note_tags where note_id=%L and tag_id=%L',n,t),'0','U04 old gone');
    return next pg_temp.check_as(actor,uid,format('select * from note_tags where note_id=%L and tag_id=%L',n,pg_temp.k(i*10+5)),'1','U04 new');
    return next pg_temp.check_as(actor,uid,format('update messages set role=''assistant'',content=%L where id=%L',sample,m),'1','U05 edit');
    return next pg_temp.check_as(actor,uid,format('select * from messages where id=%L and content=%L and role=''assistant''',m,sample),'1','U05 read');

    foreach kind in array array['quote','note','formula','problem'] loop
        return next pg_temp.check_as(actor,uid,format('insert into notes(type,content) values(%L,%L)',kind,kind),'1','V01 insert '||kind);
        return next pg_temp.check_as(actor,uid,format('select * from notes where type=%L and content=%L',kind,kind),'1','V01 read '||kind);
        return next pg_temp.check_as(actor,uid,format('delete from notes where type=%L and content=%L',kind,kind),'1','V01 delete '||kind);
    end loop;
    foreach role_name in array array['user','assistant'] loop
        return next pg_temp.check_as(actor,uid,format('insert into messages(note_id,role,content) values(%L,%L,%L)',n,role_name,role_name),'1','V03 insert '||role_name);
        return next pg_temp.check_as(actor,uid,format('select * from messages where note_id=%L and role=%L and content=%L',n,role_name,role_name),'1','V03 read '||role_name);
        return next pg_temp.check_as(actor,uid,format('delete from messages where note_id=%L and content=%L',n,role_name),'1','V03 delete '||role_name);
    end loop;

    for r in select * from (values
        ('V02','notes','type',n,'insert into notes(type,content) values(%L,''x'')',array['invalid','',null]),
        ('V04','messages','role',m,format('insert into messages(note_id,role,content) values(%L,%%L,''x'')',n),array['system','other','',null]),
        ('V05','books','title',b,'insert into books(title) values(%L)',array['',' ',E'\t\r\n']),
        ('V05','notes','content',n,'insert into notes(type,content) values(''note'',%L)',array['',' ',E'\t\r\n']),
        ('V05','tags','name',t,'insert into tags(name) values(%L)',array['',' ',E'\t\r\n']),
        ('V05','messages','content',m,format('insert into messages(note_id,role,content) values(%L,''user'',%%L)',n),array['',' ',E'\t\r\n'])
    ) f(label,tbl,col,id,ins,inputs) loop
        key_sql := format(' from %I where id=%L',r.tbl,r.id);
        execute 'select '||r.col||key_sql into old_row;
        foreach bad in array r.inputs loop
            code := case when bad is null then '23502' else '23514' end;
            insert_sql := format(r.ins,bad);
            edit_sql := format('update %I set %I=%L where id=%L',r.tbl,r.col,bad,r.id);
            fields := r.label||' '||r.tbl||'.'||r.col||' '||quote_nullable(encode(convert_to(bad,'UTF8'),'hex'));
            return next pg_temp.check_as(actor,uid,insert_sql,code,fields||' insert');
            return next pg_temp.check_as(actor,uid,edit_sql,code,fields||' update');
            return next pg_temp.check_as(actor,uid,'select '||r.col||key_sql,old_row,fields||' unchanged',true);
        end loop;
        if r.label='V05' then
            return next pg_temp.check_as(actor,uid,format('update %I set %I=%L where id=%L',r.tbl,r.col,sample,r.id),'1','V05 valid '||r.tbl);
            return next pg_temp.check_as(actor,uid,'select '||r.col||key_sql,sample,'V05 exact '||r.tbl,true);
        end if;
    end loop;
    for r in select * from (values ('U05','messages',format('id=%L',m)),
        ('U04','note_tags',format('note_id=%L',n)),('U03','tags',format('id=%L',t)),
        ('U02','notes',format('id=%L',n)),('U01','books',format('id=%L',b))) f(label,tbl,pred)
    loop
        return next pg_temp.check_as(actor,uid,'delete from '||r.tbl||' where '||r.pred,'1',r.label||' delete');
        return next pg_temp.check_as(actor,uid,'select * from '||r.tbl||' where '||r.pred,'0',r.label||' gone');
    end loop;
end;
$$;
select * from pg_temp.owner_crud(1);
select * from pg_temp.owner_crud(2);

-- F01-F09. Use valid foreign IDs to distinguish owner mismatch from missing IDs.
create function pg_temp.links(i int, actor text) returns setof text language plpgsql as $$
declare
    uid uuid := pg_temp.k(i);
    a jsonb := pg_temp.snapshot(uid);
    b jsonb := pg_temp.snapshot(pg_temp.k(3-i));
    target int;
    r record;
    stmt text;
begin
    foreach target in array array[3-i,9] loop
        if actor='service_role' and target=9 then continue; end if;
        for r in select * from (values
         ('F01','insert into notes(type,content,book_id,user_id) values(''note'',''x'',#1,@0)',
                'update notes set book_id=#1 where id=@3'),
         ('F02','insert into note_tags(note_id,tag_id,user_id) values(@2,#5,@0)',
                'update note_tags set tag_id=#5 where note_id=@2'),
         ('F03','insert into note_tags(note_id,tag_id,user_id) values(#3,@4,@0)',
                'update note_tags set note_id=#3 where note_id=@2'),
         ('F04','insert into messages(note_id,user_id,content,role) values(#2,@0,''x'',''user'')',
                'update messages set note_id=#2 where id=@6')
        ) f(label,ins,upd) loop
            foreach stmt in array array[r.ins,r.upd] loop
                stmt := regexp_replace(stmt,'([@#][0-9])','pg_temp.k(\1)','g');
                stmt := pg_temp.fixture(replace(pg_temp.fixture(stmt,i),'#','@'),target);
                return next pg_temp.check_as(actor,uid,stmt,'23503',
                    case when actor='service_role' then 'F09 ' when target=9 then 'F05 ' else '' end
                    ||r.label||' '||split_part(stmt,' ',1));
                return next is(pg_temp.snapshot(uid),a,r.label||' original intact');
                return next is(pg_temp.snapshot(pg_temp.k(3-i)),b,r.label||' peer intact');
            end loop;
        end loop;
    end loop;
end;
$$;
select * from pg_temp.links(1,'authenticated');
select * from pg_temp.links(2,'authenticated');
select * from pg_temp.links(1,'service_role');
select * from pg_temp.links(2,'service_role');
select throws_ok(pg_temp.fixture(ins,9),'23503',null,'F06 '||tbl)
from pg_temp.ops(9) where tbl<>'plan_limits';
select pg_temp.check_as('authenticated',pg_temp.k(1),'update notes set book_id=null where id=pg_temp.k(12)','1','F07 detach');
select pg_temp.check_as('authenticated',pg_temp.k(1),'select * from notes where id=pg_temp.k(12) and book_id is null','1','F07 null');
select pg_temp.check_as('authenticated',pg_temp.k(1),'update notes set book_id=pg_temp.k(11) where id=pg_temp.k(12)','1','F07 attach');
select pg_temp.check_as('authenticated',pg_temp.k(1),'select * from notes where id=pg_temp.k(12) and book_id=pg_temp.k(11)','1','F07 restored');
insert into note_tags(note_id,tag_id,user_id) values(pg_temp.k(12),pg_temp.k(15),pg_temp.k(1));
select pg_temp.check_as('authenticated',pg_temp.k(1),stmt,'23505','F08 '||split_part(stmt,' ',1))
from (values ('insert into note_tags(note_id,tag_id) values(pg_temp.k(12),pg_temp.k(14))'),
             ('update note_tags set tag_id=pg_temp.k(14) where note_id=pg_temp.k(12) and tag_id=pg_temp.k(15)')) f(stmt);
select is((select count(*) from note_tags where note_id=pg_temp.k(12)),2::bigint,'F08 preserved');

-- V08: use valid, otherwise unique records, varying only the explicit NULL.
create function pg_temp.null_checks() returns setof text language plpgsql as $$
declare
    r record;
    cols text;
    vals text;
    cmd text;
begin
    for r in select c.table_name tbl,c.column_name col
        from information_schema.columns c join expected_schema s on s.name=c.table_name
        where c.table_schema='public' and c.is_nullable='NO'
    loop
        if r.tbl in ('profiles','plan_limits') then
            cmd := format('update %I set %I=null where %s',r.tbl,r.col,
                case when r.tbl='profiles' then 'id=pg_temp.k(3)' else 'plan=''pro''' end);
        else
            select string_agg(quote_ident(column_name),',' order by ordinal_position),
                   string_agg(case
                       when column_name=r.col then 'null'
                       when column_name='id' then 'pg_temp.k(88)'
                       when column_name='user_id' then 'pg_temp.k(2)'
                       when column_name='tag_id' then 'pg_temp.k(25)'
                       when column_name='note_id' then 'pg_temp.k(23)'
                       when column_name='type' then '''note'''
                       when column_name='role' then '''user'''
                       when column_name in ('created_at','updated_at') then 'now()'
                       else '''valid''' end,',' order by ordinal_position)
            into cols,vals from information_schema.columns
            where table_schema='public' and table_name=r.tbl and is_nullable='NO';
            cmd := format('insert into %I(%s) values(%s)',r.tbl,cols,vals);
        end if;
        return next throws_ok(cmd,'23502',null,'V08 '||r.tbl||'.'||r.col);
    end loop;
end;
$$;
select * from pg_temp.null_checks();
select throws_ok(format('insert into %I select * from %I where %s',tbl,tbl,pg_temp.fixture(predicate,1)),
                 '23505',null,'V09 duplicate '||tbl)
from pg_temp.ops(1) where tbl<>'note_tags';
select throws_ok(stmt,'23514',null,'V10 '||stmt)
from (values ('insert into plan_limits values(''x'',1,1)'),
             ('update plan_limits set plan=''x'' where plan=''pro'''),
             ('insert into profiles(id,plan) values(pg_temp.k(99),''x'')'),
             ('update profiles set plan=''x'' where id=pg_temp.k(3)')) f(stmt);
select throws_ok(stmt,'23502',null,'V10 '||stmt)
from (values ('insert into plan_limits values(null,1,1)'),
             ('update plan_limits set plan=null where plan=''pro'''),
             ('insert into profiles(id,plan) values(pg_temp.k(99),null)'),
             ('update profiles set plan=null where id=pg_temp.k(3)')) f(stmt);
select throws_ok(format('update plan_limits set %I=-1 where plan=''pro''',col),
                 '23514',null,'V11 negative '||col) from unnest(array['daily_ai','storage_bytes']) col;
select lives_ok(format('update plan_limits set %I=0 where plan=''pro''',col),
                 'V11 zero '||col) from unnest(array['daily_ai','storage_bytes']) col;
update plan_limits set daily_ai=10,storage_bytes=5000000000 where plan='pro';
select throws_ok('delete from plan_limits where plan=''free''','23503',null,'V12 referenced');
select results_eq('select * from plan_limits order by plan',
    $$values ('free'::text,5,500000000::bigint), ('pro',10,5000000000::bigint)$$,'V12 seed intact');

-- C01-C05: exercise each action as owner and inspect both owners as admin.
create function pg_temp.cascades(i int) returns setof text language plpgsql as $$
declare
    uid uuid := pg_temp.k(i);
    peer uuid := pg_temp.k(3-i);
    before_peer jsonb := pg_temp.snapshot(peer);
    b uuid := pg_temp.k(i*10+1);
    n uuid := pg_temp.k(i*10+2);
    t uuid := pg_temp.k(i*10+4);
    actor text := 'authenticated';
begin
    return next pg_temp.check_as(actor,uid,format('delete from books where id=%L',b),'23503','C03 blocked');
    return next ok(exists(select from notes where id=n and book_id=b),'C03 ref kept');
    return next is(pg_temp.snapshot(peer),before_peer,'C05 C03 peer');
    return next pg_temp.check_as(actor,uid,format('delete from tags where id=%L',t),'1','C02 delete tag');
    return next is((select count(*) from note_tags where tag_id=t),0::bigint,'C02 links');
    return next ok(exists(select from notes where id=n),'C02 note kept');
    return next ok(exists(select from messages where note_id=n),'C02 message kept');
    return next is(pg_temp.snapshot(peer),before_peer,'C05 C02 peer');
    if i=2 then
        return next pg_temp.check_as(actor,uid,format('insert into note_tags(note_id,tag_id) values(%L,%L)',n,pg_temp.k(25)),'1','C01 prepare B');
    end if;
    return next ok(exists(select from note_tags where note_id=n),'C01 link present');
    return next pg_temp.check_as(actor,uid,format('delete from notes where id=%L',n),'1','C01 delete note');
    return next is((select count(*) from notes where id=n),0::bigint,'C01 note');
    return next is((select count(*) from note_tags where note_id=n),0::bigint,'C01 links');
    return next is((select count(*) from messages where note_id=n),0::bigint,'C01 messages');
    return next ok(exists(select from books where id=b),'C01 book kept');
    return next ok(exists(select from tags where id=pg_temp.k(i*10+5)),'C01 tag kept');
    return next is(pg_temp.snapshot(peer),before_peer,'C05 C01 peer');
    return next pg_temp.check_as(actor,uid,format('delete from books where id=%L',b),'1','C04 delete unlinked book');
    return next ok(exists(select from notes where id=pg_temp.k(i*10+3)),'C04 other note');
    return next is(pg_temp.snapshot(peer),before_peer,'C05 C04 peer');
end;
$$;
select * from pg_temp.cascades(1);
select * from pg_temp.cascades(2);
insert into notes(user_id,type,content) values(pg_temp.k(3),'note','C');
create temp table survivors as select i,pg_temp.snapshot(pg_temp.k(i)) data from generate_series(1,2) i;
delete from auth.users where id=pg_temp.k(3);
select is_empty('select * from profiles where id=pg_temp.k(3)','C06 profile');
select is_empty('select * from '||tbl||' where user_id=pg_temp.k(3)','C06 '||tbl)
from pg_temp.ops(3) where transfer is not null;
select is(pg_temp.snapshot(pg_temp.k(i)),data,'C06 other user '||i) from survivors;
select * from finish();
rollback;
