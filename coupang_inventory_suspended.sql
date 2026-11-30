-- 쿠팡 로켓그로스 리스팅 중에는 "판매중지" 상태인 것이 섞여 있습니다.
-- (같은 상품을 여러 번 등록했다가 하나만 남기고 내린 것들)
--
-- 이것들은 판매가 멈췄는데도 창고에 재고가 조금씩 남아 있어서,
-- 재고 현황 표 위쪽을 차지하며 "진짜 재고"를 가려 버립니다.
-- 예) 하수구 악취 세정 서버 → 판매중 5,407개 / 중지된 리스팅 13·11·2·1개
--
-- 그래서 판매중지 여부를 같이 저장해 두고, 화면에서는 「전체」에서만 보여줍니다.
-- 재고가 남아 있으면 보관비가 계속 나가므로 지우지 않고 표시만 구분합니다.

alter table coupang_inventory
  add column if not exists is_suspended boolean default false;

alter table coupang_inventory
  add column if not exists sale_price numeric;

comment on column coupang_inventory.is_suspended is '쿠팡에서 판매중지된 리스팅 (중복 등록 잔재)';
comment on column coupang_inventory.sale_price is '쿠팡 판매가';
