# NaurioAI — Netlify + Supabase

This project is adapted for Netlify Functions and Supabase. The existing NaurioAI interface and Cloudflare/Tavily integrations are retained.

## 1. Supabase setup

1. In `public/config.js`, replace `PASTE_YOUR_SUPABASE_PUBLISHABLE_KEY_HERE` with your Supabase **publishable** key. The publishable key is intended to be visible in browser code.
2. The Supabase URL is already set to this project: `https://knuorxeqylvepfdvopjd.supabase.co`.
3. In the Supabase SQL Editor, run `supabase-usage.sql`. This adds the secure, atomic daily usage counter and a metadata column for image/chat message details.
4. Confirm the two private Storage buckets exist: `naurio-gallery` and `naurio-knowledge`.
5. In Authentication → URL Configuration, set the Site URL to your Netlify site URL after the first deployment. Add that URL to Redirect URLs as well.
6. For production, enable email confirmation if you want verified accounts. Configure Supabase SMTP before relying on production email delivery.

The original database schema and storage RLS policies are expected to have been created already. The `gallery` and `knowledge_files` tables should remain private to the backend/user as configured.

## 2. Netlify environment variables

Add these in Netlify → Site configuration → Environment variables. Set them for Functions (and all deploy contexts):

- `SUPABASE_URL` = `https://knuorxeqylvepfdvopjd.supabase.co`
- `SUPABASE_SECRET_KEY` = your Supabase **secret** key (`sb_secret_...`); server-side only
- `CF_ACCOUNT_ID` = your Cloudflare account ID
- `CF_API_TOKEN` = your Cloudflare API token with permission to run Workers AI
- `TAVILY_API_KEY` = your Tavily API key

Never put the Supabase secret key, Cloudflare token, or Tavily key in `public/`, frontend JavaScript, Git, or a public repository. Do not share them in chat.

## 3. Deploy to Netlify

1. Extract this ZIP.
2. Push the contents of the `naurioai` folder to a private GitHub repository, or use Netlify's manual deploy after building as appropriate.
3. Import the repository in Netlify.
4. Build command: leave blank (or `npm install`). Publish directory: `public`.
5. Netlify detects `netlify/functions` from `netlify.toml`.
6. Add all environment variables above, then trigger a fresh deploy.

For local testing: install Node.js 20+, run `npm install`, then `npx netlify dev`.

## 4. Current features

- Supabase email/password authentication from the browser SDK.
- Chat history and messages saved in Supabase with per-user RLS.
- Cloudflare Workers AI chat and Flux image generation.
- Generated images saved in the private `naurio-gallery` bucket and listed with temporary signed URLs.
- Tavily web search (requires `TAVILY_API_KEY`).
- Daily usage enforcement through a Supabase SQL function called only by the server-side secret key.
- Existing file-to-chat handling for supported image, PDF, DOCX, XLSX and text files.

## 5. Important limitations / next improvements

- `naurio-knowledge` bucket and `knowledge_files` table are provisioned, but a persistent searchable, cross-session document knowledge base (embeddings/RAG) is not implemented yet. Current attachments are processed for the current chat request only.
- Existing chat UI persists conversations and generated image references. Generated image URLs are signed for one hour and are refreshed when chat history is opened.
- Configure Supabase Auth email templates/SMTP and the correct Netlify production URL before inviting users.
- Test signup, login, chat, web search, image generation, chat deletion and account isolation before public launch.
