-- 쿠팡이 내주는 「놓친 매출」을 담을 칸을 만든다.
--
-- 재고가 멀쩡한데도 돈이 새는 경우가 있다. 판매중지나 아이템위너 이탈로 노출이 막힌 건데,
-- 재고·발주만 봐서는 안 보인다. 패딩 2중 압축 세탁망 V2 는 창고에 3,566개가 있고
-- 발주도 멀쩡한데 30일에 786만원이 찍혀 있었다(2026-12-02).
--
-- 값은 쿠팡이 직접 계산해 준다(inventoryDetails.activeLostGmvLast30Days). 추정이 아니다.
--
-- Supabase 대시보드 → SQL Editor 에 붙여넣고 Run. 한 번만 하면 된다.
-- 다시 돌려도 안전하다(add column if not exists).

alter table public.coupang_inventory
  add column if not exists lost_gmv_30d numeric,
  add column if not exists buybox       text;

comment on column public.coupang_inventory.lost_gmv_30d is
  '쿠팡이 계산한 최근 30일 놓친 매출(원). activeLostGmvLast30Days';
comment on column public.coupang_inventory.buybox is
  '아이템위너 상태. WINNER=정상, FILTERED_OUT=제재·판매중지로 빠짐, LOSER=품절 등으로 뺏김';

-- 확인용. 아직 수집 전이라 전부 비어 있는 게 정상이다.
select count(*) as 리스팅, count(lost_gmv_30d) as 값있음
from public.coupang_inventory;
