-- Run this once in Supabase SQL Editor after the original NaurioAI schema.
-- Atomically enforces daily quotas from trusted Netlify Functions.
CREATE OR REPLACE FUNCTION public.consume_usage(p_user_id uuid, p_kind text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  current_count integer;
  max_count integer;
  target_column text;
BEGIN
  IF p_kind NOT IN ('chat', 'image', 'web', 'file') THEN
    RAISE EXCEPTION 'Unsupported usage type';
  END IF;

  INSERT INTO public.usage (user_id, usage_date)
  VALUES (p_user_id, CURRENT_DATE)
  ON CONFLICT (user_id, usage_date) DO NOTHING;

  target_column := CASE p_kind
    WHEN 'chat' THEN 'chat_count'
    WHEN 'image' THEN 'image_count'
    WHEN 'web' THEN 'search_count'
    WHEN 'file' THEN 'file_count'
  END;
  max_count := CASE p_kind
    WHEN 'chat' THEN 100
    WHEN 'image' THEN 20
    WHEN 'web' THEN 30
    WHEN 'file' THEN 20
  END;

  SELECT CASE p_kind
    WHEN 'chat' THEN chat_count
    WHEN 'image' THEN image_count
    WHEN 'web' THEN search_count
    WHEN 'file' THEN file_count
  END
  INTO current_count
  FROM public.usage
  WHERE user_id = p_user_id AND usage_date = CURRENT_DATE
  FOR UPDATE;

  IF current_count >= max_count THEN
    RETURN false;
  END IF;

  EXECUTE format(
    'UPDATE public.usage SET %I = %I + 1 WHERE user_id = $1 AND usage_date = CURRENT_DATE',
    target_column, target_column
  ) USING p_user_id;
  RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.consume_usage(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.consume_usage(uuid, text) TO service_role;

-- Store structured message data such as image paths without changing existing text messages.
ALTER TABLE public.messages
ADD COLUMN IF NOT EXISTS metadata jsonb NOT NULL DEFAULT '{}'::jsonb;
