begin;
select plan(3);

select is(
  (select count(*)::int from cron.job where jobname = 'commerce-expire-orders'),
  1, 'order expiry is scheduled once');
select is(
  (select schedule from cron.job where jobname = 'commerce-expire-orders'),
  '*/10 * * * *', 'every 10 minutes');
select ok(
  not has_schema_privilege('anon', 'cron', 'usage')
  and not has_schema_privilege('authenticated', 'cron', 'usage'),
  'app users cannot see or change scheduled jobs');

select * from finish();
rollback;
