-- Real fish ID and gear scans (FR-05, S12-02).
-- The built-in stand-ins return made-up results. They were switched on, and
-- they also took over whenever a paid provider ran out of budget, so anglers
-- were shown invented fish and gear. They are now off: with no paid provider
-- in budget, begin_identification and begin_gear_scan raise 'budget' and the
-- app asks the angler to fill in the details. Local tests switch them on.
update public.ai_providers set enabled = false, updated_at = now() where key in ('mock', 'mock-gear');

-- Claude vision for fish ID. About 3 INR a scan (one photo and the species
-- list in, a short list out). Off and without budgets until the owner
-- approves the spend.
insert into public.ai_providers (key, capability, display_name, model, enabled, priority, cost_per_call_minor, timeout_ms)
values ('anthropic-fish', 'fish_id', 'Claude vision', 'claude-opus-5-6', false, 10, 300, 30000)
on conflict (key) do nothing;
