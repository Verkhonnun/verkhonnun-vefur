-- CHECK-skorður á public.submissions (vörn í gagnagrunni, óháð vafranum).
--
-- Staðan fyrir þetta migration (skoðuð í Supabase 2026-12-30):
--   * RLS-regla "anyone insert submissions" hafði þegar lengdarskilyrði og einfalt netfangssnið.
--   * BEFORE INSERT trigger trg_limit_submission_rate (limit_submission_rate()) takmarkar við
--     3 innsendingar á netfang og 15 alls á klukkustund. Það er strangara en ~20 á 10 mín,
--     svo engum nýjum trigger er bætt við.
--   * Tilkynningatrigger trg_notify_submission er AFTER INSERT: hafnaðar færslur (RLS, CHECK eða
--     rate-limit) komast aldrei svo langt og senda því engan póst.
--   * Engar CHECK-skorður voru til staðar og lang var óvarið. Það er lagað hér.

do $$
begin
  if not exists (select 1 from pg_constraint where conname = 'submissions_name_len'
                 and conrelid = 'public.submissions'::regclass) then
    alter table public.submissions
      add constraint submissions_name_len check (char_length(name) between 1 and 200);
  end if;

  if not exists (select 1 from pg_constraint where conname = 'submissions_email_valid'
                 and conrelid = 'public.submissions'::regclass) then
    alter table public.submissions
      add constraint submissions_email_valid check (
        char_length(email) between 3 and 200
        and email ~* '^[^@\s]+@[^@\s]+\.[^@\s]{2,}$'
      );
  end if;

  if not exists (select 1 from pg_constraint where conname = 'submissions_message_len'
                 and conrelid = 'public.submissions'::regclass) then
    alter table public.submissions
      add constraint submissions_message_len check (char_length(message) between 1 and 5000);
  end if;

  if not exists (select 1 from pg_constraint where conname = 'submissions_lang_valid'
                 and conrelid = 'public.submissions'::regclass) then
    alter table public.submissions
      add constraint submissions_lang_valid check (lang in ('is', 'en'));
  end if;
end $$;
