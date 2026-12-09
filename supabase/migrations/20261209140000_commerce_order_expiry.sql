-- S10: expire uncollected reservations and give their stock back.
-- Runs every 10 minutes. With commerce.orders off there are no open orders,
-- so each run is a no-op. Rollback: select cron.unschedule('commerce-expire-orders');
create extension if not exists pg_cron with schema pg_catalog;

select cron.schedule(
  'commerce-expire-orders',
  '*/10 * * * *',
  $$select public.expire_orders(500)$$
);
