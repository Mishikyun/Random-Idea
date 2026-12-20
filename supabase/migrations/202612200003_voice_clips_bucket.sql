-- Shared Dailies App (v1) — Private Voice-Clips Storage Bucket & RLS

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'voice-clips',
  'voice-clips',
  false,
  1572864,
  ARRAY['audio/mp4', 'audio/x-m4a', 'audio/ogg', 'audio/opus']
)
ON CONFLICT (id) DO UPDATE SET
  public = EXCLUDED.public,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

CREATE POLICY voice_clips_select_scoped ON storage.objects FOR SELECT USING (
  bucket_id = 'voice-clips'
  AND (
    ((storage.foldername(name))[1] = 'personal' AND (storage.foldername(name))[2] = auth.uid()::text)
    OR ((storage.foldername(name))[1] <> 'personal' AND public.is_group_member((storage.foldername(name))[1]::uuid))
  )
);

CREATE POLICY voice_clips_insert_scoped ON storage.objects FOR INSERT WITH CHECK (
  bucket_id = 'voice-clips'
  AND owner = auth.uid()
  AND (
    ((storage.foldername(name))[1] = 'personal' AND (storage.foldername(name))[2] = auth.uid()::text)
    OR ((storage.foldername(name))[1] <> 'personal' AND public.is_group_member((storage.foldername(name))[1]::uuid))
  )
);

CREATE POLICY voice_clips_delete_owner ON storage.objects FOR DELETE USING (
  bucket_id = 'voice-clips'
  AND owner = auth.uid()
);
