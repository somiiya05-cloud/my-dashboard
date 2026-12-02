-- 전 채널 최근 30일 판매를 상품명으로 묶는다.
--
-- 물류 대시보드 「재고 흐름」이 본사재고가 며칠 갈지 셀 때 쓴다.
-- 본사재고는 쿠팡 전용이 아니라 자사몰·네이버·B2B 로도 같이 나가므로,
-- 쿠팡 판매로만 나누면 실제보다 훨씬 오래 가는 것처럼 보인다.
--
-- 원본을 통째로 받을 수는 없다 — sales_transactions 는 11월 한 달만 80,753줄이다.
-- 이 뷰는 163줄쯤 된다.
--
-- Supabase 대시보드 → SQL Editor 에 붙여넣고 Run. 한 번만 하면 된다.
-- 다시 돌려도 안전하다(create or replace).

create or replace view public.sales_30d_by_product as
with span as (
  -- 오늘이 아니라 자료의 마지막 날을 기준 삼는다.
  -- 매출은 하루 늦게 들어와서(전일자 마감) 오늘로 자르면 창이 하루 빈다.
  select max(sale_date) as last_day from public.sales_transactions
)
select
  s.product_name,
  sum(s.quantity)::bigint as qty,
  min(s.sale_date)        as from_date,
  max(s.sale_date)        as to_date
from public.sales_transactions s
cross join span
where s.sale_date > span.last_day - 30
  -- 2026-02~05 구간에 판매처별 일별 합계만 적던 행이 섞여 있다. 상품 행이 아니다.
  and s.product_name not like '%일별 합계%'
  and s.product_name is not null
  and s.quantity is not null
group by s.product_name;

grant select on public.sales_30d_by_product to anon, authenticated;

-- 확인용. 줄 수와 기간이 찍히면 된 것이다.
select count(*) as 상품종, min(from_date) as 시작, max(to_date) as 끝,
       sum(qty) as 총수량
from public.sales_30d_by_product;
