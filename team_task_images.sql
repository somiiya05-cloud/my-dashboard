-- 업무 상세에 이미지를 첨부할 수 있게 이미지 보관함(스토리지 버킷)을 만듭니다.
-- Supabase 프로젝트 대시보드 > SQL Editor 에 전체를 붙여넣고 Run 하세요. 한 번만 하면 됩니다.
--
-- 올린 이미지는 'task-images' 보관함 안에 업무 번호 폴더로 들어갑니다. (예: 1842/17...-ab12.jpg)
-- 따로 표를 두지 않고 폴더 안을 그대로 읽어 화면에 보여줍니다.

-- ① 보관함 만들기 — 10MB까지, 이미지 파일만
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('task-images', 'task-images', true, 10485760,
        array['image/png','image/jpeg','image/gif','image/webp'])
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- ② 대시보드에서 읽기·올리기·지우기 허용
--    (대시보드는 로그인 없이 쓰는 내부 화면이라 team_tasks 등 다른 표와 같은 방식입니다)
drop policy if exists "task-images 읽기" on storage.objects;
create policy "task-images 읽기" on storage.objects
  for select using (bucket_id = 'task-images');

drop policy if exists "task-images 올리기" on storage.objects;
create policy "task-images 올리기" on storage.objects
  for insert with check (bucket_id = 'task-images');

drop policy if exists "task-images 지우기" on storage.objects;
create policy "task-images 지우기" on storage.objects
  for delete using (bucket_id = 'task-images');

-- 확인 — task-images 한 줄이 나오면 성공입니다.
select id as "보관함", public as "공개", file_size_limit as "최대용량(byte)"
from storage.buckets where id = 'task-images';
