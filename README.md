# StoryNest — founding waitlist landing page

A responsive landing page for StoryNest, a warm place for everyday stories.

It describes a five-minute daily reflection ritual, optional sharing of selected moments, and a proposed human-written physical letter exchange.

## Included
- `index.html` — landing page and waitlist form
- `api/register.js` — server-side registration endpoint
- `api/stats.js` — private-backed waitlist count endpoint
- `supabase-setup.sql` — database table and RPC functions

## Important scope
This is a **waitlist landing page**, not the functioning journaling application. It does not implement daily journal accounts, AI reflection, matching, letter writing, moderation, printing, postage, or fulfilment. The page collects a name, email, and country; it intentionally does not collect journal entries or home addresses.

## Deploy
1. Create a Supabase project.
2. In Supabase SQL Editor, run all of `supabase-setup.sql`.
   - The script migrates existing US-state-only waitlist rows to `United States` and keeps the old state column nullable.
3. Create a private GitHub repository and upload the project, preserving the `api/` directory.
4. Import the repository into Vercel.
5. Add these Vercel environment variables for Production (and Preview/Development if needed):
   - `SUPABASE_URL` — Supabase Project URL
   - `SUPABASE_SERVICE_ROLE_KEY` — Supabase service-role key
6. Redeploy after adding the environment variables.

Vercel should detect the Node.js serverless functions in `/api`. No frontend build command is needed.

## Before public launch
- Add a contact email you control to the footer in `index.html` before launch.
- Publish accurate Privacy Policy and Terms pages and link them from the footer.
- Add email verification and anti-bot protection/rate limiting.
- Test duplicate registration, the 100-person cap, and error handling.
- Confirm pilot eligibility, costs, fulfilment capacity, and what the founding-member offer actually includes.
- Do not promise a physical letter until the pilot capacity and delivery process are confirmed.

## Security
The Supabase service-role key bypasses Row Level Security. Store it only in Vercel server-side environment variables. Never put it in browser JavaScript, `index.html`, or a public Git repository. Do not expose the raw waitlist table to the browser.

## Local preview
Open `index.html` directly to preview the static landing page. The registration API will not work locally without running the Vercel functions and configuring the environment variables.
