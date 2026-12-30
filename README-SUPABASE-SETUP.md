# ChatApp Public — Supabase database + persistent backend

## Architecture

- `client/` is the static frontend deployed on Vercel.
- `server/` is the existing Node.js + Express + Socket.IO backend.
- Supabase provides PostgreSQL only.
- Deploy `server/` to a persistent Node host such as Railway. Supabase Edge Functions do not replace this Socket.IO/WebRTC signalling server.

## Important: do not deploy the temporary `chat-auth` Edge Function

The existing frontend calls `/api/join` and connects to Socket.IO. The existing backend already implements these routes and features. The temporary Edge Function created during setup is not wired into the app and is not needed for this architecture.

## 1. Prepare Supabase

1. Open Supabase SQL Editor.
2. Run `supabase-chatapp-schema.sql`.
3. In Supabase, open **Connect** and choose the **Session pooler** connection string.
4. Use that PostgreSQL URI as the backend's `DATABASE_URL`.
5. Do not paste the URI, database password, service-role key, or JWT secret into frontend files or public GitHub.

The backend runs `initDb()` on startup and can create/adjust its own tables too. The SQL file ensures the full schema, including `shared_videos`, exists in Supabase.

## 2. Deploy the backend

Deploy the `server/` directory to Railway (or another persistent Node.js host).

Set these environment variables in the backend host:

- `NODE_ENV=production`
- `DATABASE_URL` = Supabase Session pooler URI
- `JWT_SECRET` = a random secret of at least 32 characters
- `CLIENT_ORIGIN` = exact Vercel frontend URL, without trailing slash

`PORT` is normally supplied by the host. Do not add `SUPABASE_SERVICE_ROLE_KEY`; this backend uses PostgreSQL directly through `pg`.

The start command is `npm start`.

After deployment, open `https://YOUR-BACKEND-DOMAIN/health`. Expected response:
`{"ok":true,"service":"chatapp-server"}`

## 3. Connect Vercel frontend

Open `client/config.js` and replace:

`https://REPLACE-WITH-YOUR-BACKEND.up.railway.app`

with the actual HTTPS public URL of your deployed backend. Commit/push the change so Vercel redeploys.

Do not put a Supabase API key in `config.js`. The browser talks to the Node backend; the Node backend talks to Supabase PostgreSQL.

## 4. Test in this order

1. Backend `/health` returns `ok: true`.
2. Open the Vercel site and join a room.
3. Open the same room in a second browser/device with a different username.
4. Test text messages and online users.
5. Test reply/delete.
6. Test Watch Together using supported external links.
7. Test voice/video calling.

## Existing behavior preserved

- Room login via username, room name and room password.
- Socket.IO chat and WebRTC signalling.
- Existing external-link Watch Together support.
- MP4 upload endpoint remains disabled (HTTP 410), as in the supplied source.
- No frontend Supabase secret or database password is added.
