begin;

create or replace function public.is_project_member(p_project_id uuid)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.projects p
    where p.id = p_project_id and p.owner_id = auth.uid()
  ) or exists (
    select 1 from public.project_members m
    where m.project_id = p_project_id and m.user_id = auth.uid()
  );
$$;

revoke execute on function public.is_project_member(uuid) from public, anon;
grant  execute on function public.is_project_member(uuid) to authenticated;

alter table public.profiles        enable row level security;
alter table public.friendships     enable row level security;
alter table public.projects        enable row level security;
alter table public.project_members enable row level security;
alter table public.tasks           enable row level security;
alter table public.states          enable row level security;

do $$
declare r record;
begin
  for r in
    select policyname, tablename from pg_policies
    where schemaname = 'public'
      and tablename in ('profiles','friendships','projects','project_members','tasks','states')
  loop
    execute format('drop policy %I on public.%I', r.policyname, r.tablename);
  end loop;
end $$;

create policy "profiles_select" on public.profiles
  for select to authenticated using (true);

create policy "friendships_select" on public.friendships
  for select to authenticated
  using (sender_id = (select auth.uid()) or receiver_id = (select auth.uid()));

create policy "friendships_insert" on public.friendships
  for insert to authenticated
  with check (sender_id = (select auth.uid()) and status = 'pending');

create policy "friendships_update" on public.friendships
  for update to authenticated
  using (receiver_id = (select auth.uid()))
  with check (receiver_id = (select auth.uid()) and status in ('accepted','rejected'));

create policy "friendships_delete" on public.friendships
  for delete to authenticated
  using (sender_id = (select auth.uid()) or receiver_id = (select auth.uid()));

create policy "projects_select" on public.projects
  for select to authenticated
  using (owner_id = (select auth.uid()) or public.is_project_member(id));

create policy "projects_insert" on public.projects
  for insert to authenticated with check (owner_id = (select auth.uid()));

create policy "projects_delete" on public.projects
  for delete to authenticated using (owner_id = (select auth.uid()));

create policy "members_select" on public.project_members
  for select to authenticated using (public.is_project_member(project_id));

create policy "members_insert" on public.project_members
  for insert to authenticated with check (public.is_project_member(project_id));

create policy "tasks_all" on public.tasks
  for all to authenticated
  using (public.is_project_member(project_id))
  with check (public.is_project_member(project_id));

create policy "states_all" on public.states
  for all to authenticated
  using (public.is_project_member(project_id))
  with check (public.is_project_member(project_id));

commit;