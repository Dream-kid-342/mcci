-- Location: supabase/migrations/20250128084001_add_foreign_key_constraints.sql
-- Add missing foreign key constraints for better data integrity

-- Add foreign key constraint names for better management
ALTER TABLE public.content 
ADD CONSTRAINT content_author_id_fkey 
FOREIGN KEY (author_id) REFERENCES public.user_profiles(id) ON DELETE CASCADE;

ALTER TABLE public.livestreams 
ADD CONSTRAINT livestreams_created_by_fkey 
FOREIGN KEY (created_by) REFERENCES public.user_profiles(id) ON DELETE CASCADE;

ALTER TABLE public.chat_messages 
ADD CONSTRAINT chat_messages_user_id_fkey 
FOREIGN KEY (user_id) REFERENCES public.user_profiles(id) ON DELETE CASCADE;

ALTER TABLE public.chat_messages 
ADD CONSTRAINT chat_messages_livestream_id_fkey 
FOREIGN KEY (livestream_id) REFERENCES public.livestreams(id) ON DELETE CASCADE;

ALTER TABLE public.prayer_requests 
ADD CONSTRAINT prayer_requests_user_id_fkey 
FOREIGN KEY (user_id) REFERENCES public.user_profiles(id) ON DELETE CASCADE;

ALTER TABLE public.donations 
ADD CONSTRAINT donations_donor_id_fkey 
FOREIGN KEY (donor_id) REFERENCES public.user_profiles(id) ON DELETE SET NULL;

ALTER TABLE public.user_activities 
ADD CONSTRAINT user_activities_user_id_fkey 
FOREIGN KEY (user_id) REFERENCES public.user_profiles(id) ON DELETE CASCADE;

-- Add updated_at trigger function
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Add updated_at triggers
CREATE TRIGGER update_user_profiles_updated_at 
    BEFORE UPDATE ON public.user_profiles 
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_content_updated_at 
    BEFORE UPDATE ON public.content 
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_livestreams_updated_at 
    BEFORE UPDATE ON public.livestreams 
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_prayer_requests_updated_at 
    BEFORE UPDATE ON public.prayer_requests 
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
