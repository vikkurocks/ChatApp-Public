-- ChatApp schema for Supabase PostgreSQL.
-- Safe to run on an existing project: creates missing tables and adds
-- compatible columns without dropping existing data.

CREATE TABLE IF NOT EXISTS public.rooms (
  id TEXT PRIMARY KEY,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_active_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.users (
  id UUID PRIMARY KEY,
  room_id TEXT NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  name VARCHAR(24) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT users_room_id_name_key UNIQUE (room_id, name)
);

CREATE TABLE IF NOT EXISTS public.messages (
  id UUID PRIMARY KEY,
  room_id TEXT NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  name VARCHAR(24) NOT NULL,
  text TEXT NOT NULL,
  message_type VARCHAR(16) NOT NULL DEFAULT 'text',
  reply_to_id UUID NULL,
  reply_to_name VARCHAR(24) NULL,
  reply_to_text TEXT NULL,
  deleted BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS message_type VARCHAR(16) NOT NULL DEFAULT 'text';
ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS reply_to_id UUID NULL;
ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS reply_to_name VARCHAR(24) NULL;
ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS reply_to_text TEXT NULL;
ALTER TABLE public.messages
  ADD COLUMN IF NOT EXISTS deleted BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.messages
  ALTER COLUMN user_id DROP NOT NULL;

CREATE INDEX IF NOT EXISTS idx_messages_room_created
  ON public.messages(room_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_users_room
  ON public.users(room_id);

-- Kept for compatibility with the existing backend's watch:stop and
-- /api/watch/video/:id routes. New MP4 uploads remain disabled in server.js.
CREATE TABLE IF NOT EXISTS public.shared_videos (
  id UUID PRIMARY KEY,
  room_id TEXT NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  mime_type VARCHAR(80) NOT NULL,
  data BYTEA NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.watch_states (
  room_id TEXT PRIMARY KEY REFERENCES public.rooms(id) ON DELETE CASCADE,
  video_type VARCHAR(16) NOT NULL,
  youtube_id VARCHAR(32),
  video_id UUID,
  embed_url TEXT,
  media_url TEXT,
  title TEXT NOT NULL DEFAULT '',
  playback_time DOUBLE PRECISION NOT NULL DEFAULT 0,
  is_playing BOOLEAN NOT NULL DEFAULT FALSE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.watch_states ADD COLUMN IF NOT EXISTS embed_url TEXT;
ALTER TABLE public.watch_states ADD COLUMN IF NOT EXISTS media_url TEXT;

-- The Node backend connects directly using DATABASE_URL and is the trusted
-- gateway. Do not expose service-role/database credentials in browser code.
-- RLS is enabled to prevent direct anon/authenticated access through the Data API.
ALTER TABLE public.rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shared_videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.watch_states ENABLE ROW LEVEL SECURITY;
