CEA 2026 — Supabase community poll

FILES
- index.html: front-end voting website
- supabase-setup.sql: database schema and secure voting functions

SETUP
1. Create a Supabase project.
2. In Authentication > Providers, enable Email.
3. Configure email confirmation / SMTP in Supabase. For a public launch, configure a reliable custom SMTP provider and your allowed redirect URLs.
4. Open SQL Editor and run all of supabase-setup.sql.
5. In Project Settings > API, copy the Project URL and anon/public key.
6. Open index.html and replace:
   YOUR_SUPABASE_PROJECT_URL
   YOUR_SUPABASE_ANON_KEY
   with those values.
   The anon/public key is intended for browser use. NEVER put a service_role or secret key in this file.
7. Deploy index.html as the site's index.html using GitHub Pages or another static host.
8. In Supabase Authentication > URL Configuration, set the deployed site as the Site URL and add its exact URL to Redirect URLs.
9. Test using two different email accounts. Confirm each can vote once and the live totals update.

VOTE COUNTING
The supplied opening figures (2,000,000; 1,300,000; 700,000; 1,500,000; 1,100,000) are display-only organiser-supplied figures. They are not inserted into cea_votes and are not represented as verified votes.
Genuine votes are stored in cea_votes, one per authenticated Supabase account. The database unique constraint prevents repeat votes by the same account. Public clients can read aggregate counts only through a database function; voter identities are not exposed.

IMPORTANT LIMITATIONS
- Email sign-in verifies control of an email address, not a unique human identity. Someone could create multiple email accounts. Stronger controls (CAPTCHA, rate limits, moderation, or identity checks) may be needed for a high-stakes public poll.
- Configure SMTP and production redirect URLs before launch.
- Keep Supabase service_role keys private.
- The front-end is a static site; the Supabase project is required for real shared voting.
