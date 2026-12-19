-- LEGACY "customer value report". It works, but nobody wants to touch it. Your job: refactor it.
select x.customer_id, x.email, x.cn as country_name, count(distinct x.order_id) as orders_count,
  sum(x.paid)/100.0 as lifetime_value, min(x.ordered_at) as first_order_at, max(x.ordered_at) as last_order_at,
  case when sum(x.paid)/100.0 >= 300 then 'gold' when sum(x.paid)/100.0 >= 150 then 'silver' else 'bronze' end as tier
from (
  select c.customer_id, lower(trim(c.email)) as email, k.country_name as cn, o.order_id, o.ordered_at,
    coalesce((select sum(p.amount_cents) from CAFETAL.RAW.PAYMENTS p where p.order_id = o.order_id and p.status = 'success'),0) as paid
  from (select * from (select a.*, row_number() over (partition by customer_id order by updated_at desc) as rn from CAFETAL.RAW.CUSTOMERS a) z where rn = 1) c,
       CAFETAL.RAW.ORDERS o, CAFETAL.DEV.COUNTRIES k
  where c.customer_id = o.customer_id and upper(c.country_code) = k.country_code
    and o.status not in ('cancelled','returned') and lower(trim(c.email)) not like '%@cafetal.test'
) x
group by x.customer_id, x.email, x.cn
