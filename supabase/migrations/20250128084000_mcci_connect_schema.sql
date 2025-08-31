-- Location: supabase/migrations/20250128084000_mcci_connect_schema.sql
-- MCCI Connect Church Management System Database Schema
-- Schema Analysis: No existing schema - creating complete church management system
-- Integration Type: Complete schema creation with authentication
-- Dependencies: None - fresh implementation

-- 1. Types
CREATE TYPE public.user_role AS ENUM ('admin', 'pastor', 'leader', 'member');
CREATE TYPE public.stream_status AS ENUM ('live', 'scheduled', 'offline');
CREATE TYPE public.content_type AS ENUM ('sermon', 'devotional', 'magazine', 'announcement');
CREATE TYPE public.content_status AS ENUM ('draft', 'published', 'archived');
CREATE TYPE public.prayer_status AS ENUM ('active', 'answered', 'archived');

-- 2. Core user profiles table (intermediary for auth)
CREATE TABLE public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    phone TEXT,
    role public.user_role DEFAULT 'member'::public.user_role,
    is_active BOOLEAN DEFAULT true,
    avatar_url TEXT,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Content tables
CREATE TABLE public.content (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    content TEXT NOT NULL,
    content_type public.content_type NOT NULL,
    status public.content_status DEFAULT 'draft'::public.content_status,
    author_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    featured_image_url TEXT,
    publish_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. Livestream management
CREATE TABLE public.livestreams (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    description TEXT,
    stream_url TEXT,
    stream_status public.stream_status DEFAULT 'offline'::public.stream_status,
    scheduled_start TIMESTAMPTZ,
    actual_start TIMESTAMPTZ,
    actual_end TIMESTAMPTZ,
    viewer_count INTEGER DEFAULT 0,
    created_by UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 5. Chat messages for livestreams
CREATE TABLE public.chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    livestream_id UUID REFERENCES public.livestreams(id) ON DELETE CASCADE,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Prayer requests
CREATE TABLE public.prayer_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    status public.prayer_status DEFAULT 'active'::public.prayer_status,
    prayer_count INTEGER DEFAULT 0,
    is_anonymous BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 7. Donations and financial tracking
CREATE TABLE public.donations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    donor_id UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency TEXT DEFAULT 'KES',
    donation_type TEXT NOT NULL,
    payment_method TEXT,
    transaction_id TEXT UNIQUE,
    notes TEXT,
    is_anonymous BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 8. User engagement tracking
CREATE TABLE public.user_activities (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE CASCADE,
    activity_type TEXT NOT NULL,
    resource_type TEXT,
    resource_id UUID,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 9. Essential indexes
CREATE INDEX idx_user_profiles_email ON public.user_profiles(email);
CREATE INDEX idx_user_profiles_role ON public.user_profiles(role);
CREATE INDEX idx_content_type ON public.content(content_type);
CREATE INDEX idx_content_status ON public.content(status);
CREATE INDEX idx_content_author_id ON public.content(author_id);
CREATE INDEX idx_livestreams_status ON public.livestreams(stream_status);
CREATE INDEX idx_chat_messages_livestream_id ON public.chat_messages(livestream_id);
CREATE INDEX idx_chat_messages_created_at ON public.chat_messages(created_at);
CREATE INDEX idx_prayer_requests_user_id ON public.prayer_requests(user_id);
CREATE INDEX idx_prayer_requests_status ON public.prayer_requests(status);
CREATE INDEX idx_donations_donor_id ON public.donations(donor_id);
CREATE INDEX idx_donations_created_at ON public.donations(created_at);
CREATE INDEX idx_user_activities_user_id ON public.user_activities(user_id);

-- 10. Enable RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.content ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.livestreams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prayer_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.donations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_activities ENABLE ROW LEVEL SECURITY;

-- 11. Helper functions (must be created before policies)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
AS $$
SELECT EXISTS (
    SELECT 1 FROM public.user_profiles up
    WHERE up.id = auth.uid() 
    AND up.role = 'admin'
)
$$;

-- Function to increment prayer count
CREATE OR REPLACE FUNCTION public.increment_prayer_count(request_id UUID)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
    UPDATE public.prayer_requests 
    SET prayer_count = prayer_count + 1
    WHERE id = request_id;
END;
$$;

-- 12. RLS Policies - Pattern 1 for user_profiles (core user table)
CREATE POLICY "users_manage_own_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (id = auth.uid())
WITH CHECK (id = auth.uid());

-- Admin access to all profiles
CREATE POLICY "admin_full_access_profiles"
ON public.user_profiles
FOR ALL
TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- Pattern 4: Public read, admin write for content
CREATE POLICY "public_read_content"
ON public.content
FOR SELECT
TO public
USING (status = 'published'::public.content_status);

CREATE POLICY "admin_manage_content"
ON public.content
FOR ALL
TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- Authors can manage their own content
CREATE POLICY "authors_manage_own_content"
ON public.content
FOR ALL
TO authenticated
USING (author_id = auth.uid())
WITH CHECK (author_id = auth.uid());

-- Pattern 4: Public read for livestreams
CREATE POLICY "public_read_livestreams"
ON public.livestreams
FOR SELECT
TO public
USING (true);

CREATE POLICY "admin_manage_livestreams"
ON public.livestreams
FOR ALL
TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- Chat messages policies
CREATE POLICY "public_read_chat_messages"
ON public.chat_messages
FOR SELECT
TO public
USING (true);

CREATE POLICY "authenticated_insert_chat_messages"
ON public.chat_messages
FOR INSERT
TO authenticated
WITH CHECK (user_id = auth.uid());

-- Prayer requests policies
CREATE POLICY "users_manage_own_prayer_requests"
ON public.prayer_requests
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "admin_view_all_prayer_requests"
ON public.prayer_requests
FOR SELECT
TO authenticated
USING (public.is_admin());

-- Pattern 2: Simple user ownership for donations
CREATE POLICY "users_manage_own_donations"
ON public.donations
FOR ALL
TO authenticated
USING (donor_id = auth.uid())
WITH CHECK (donor_id = auth.uid());

CREATE POLICY "admin_view_all_donations"
ON public.donations
FOR SELECT
TO authenticated
USING (public.is_admin());

-- Pattern 2: Simple user ownership for activities
CREATE POLICY "users_manage_own_activities"
ON public.user_activities
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "admin_view_all_activities"
ON public.user_activities
FOR SELECT
TO authenticated
USING (public.is_admin());

-- 13. Function for automatic profile creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO public.user_profiles (id, email, full_name, phone, role)
  VALUES (
    NEW.id, 
    NEW.email, 
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    NEW.raw_user_meta_data->>'phone',
    COALESCE(NEW.raw_user_meta_data->>'role', 'member')::public.user_role
  );
  RETURN NEW;
END;
$$;

-- Trigger for new user creation
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 14. Sample data for development/testing
DO $$
DECLARE
    admin_uuid UUID;
    pastor_uuid UUID;
    member_uuid UUID;
    content_id UUID;
    livestream_id UUID;
BEGIN
    -- Create sample user profiles first
    INSERT INTO public.user_profiles (id, email, full_name, phone, role) VALUES
        (gen_random_uuid(), 'admin@mcci.org', 'Admin User', '+254712345678', 'admin'),
        (gen_random_uuid(), 'pastor@mcci.org', 'Pastor John', '+254723456789', 'pastor'),
        (gen_random_uuid(), 'member@mcci.org', 'Regular Member', '+254734567890', 'member')
    RETURNING id INTO admin_uuid;

    -- Get the other UUIDs
    SELECT id INTO pastor_uuid FROM public.user_profiles WHERE email = 'pastor@mcci.org';
    SELECT id INTO member_uuid FROM public.user_profiles WHERE email = 'member@mcci.org';

    -- Create sample content
    INSERT INTO public.content (id, title, content, content_type, status, author_id, publish_date) VALUES
        (gen_random_uuid(), 'Welcome to MCCI Connect', 'Join us in our digital fellowship and spiritual growth journey. Our church community is stronger when we are connected.', 'announcement'::public.content_type, 'published'::public.content_status, admin_uuid, now()),
        (gen_random_uuid(), 'Daily Devotional - Faith in Action', 'Today we reflect on the power of faith demonstrated through our actions. Let us be the light in the world through our deeds.', 'devotional'::public.content_type, 'published'::public.content_status, pastor_uuid, now()),
        (gen_random_uuid(), 'Sunday Service - Love Thy Neighbor', 'A powerful message about community love and supporting one another in times of need. Christ calls us to be our brothers keeper.', 'sermon'::public.content_type, 'published'::public.content_status, pastor_uuid, now()),
        (gen_random_uuid(), 'Church Magazine - January Edition', 'Our monthly magazine featuring testimonies, upcoming events, and spiritual insights from our church family.', 'magazine'::public.content_type, 'published'::public.content_status, admin_uuid, now());

    -- Create sample livestream
    INSERT INTO public.livestreams (id, title, description, stream_url, stream_status, scheduled_start, created_by) VALUES
        (gen_random_uuid(), 'Sunday Morning Service', 'Join us for worship, praise, and the Word of God every Sunday morning at 9:00 AM.', 'https://facebook.com/live/mcci-chapel', 'scheduled'::public.stream_status, now() + interval '1 day', admin_uuid)
    RETURNING id INTO livestream_id;

    -- Create sample chat messages
    INSERT INTO public.chat_messages (livestream_id, user_id, content) VALUES
        (livestream_id, member_uuid, 'Praise the Lord! So blessed to join this service online 🙏'),
        (livestream_id, pastor_uuid, 'Amen! The word is so powerful today'),
        (livestream_id, member_uuid, 'God bless Pastor for this message 🔥');

    -- Create sample prayer requests
    INSERT INTO public.prayer_requests (user_id, title, description, status, prayer_count) VALUES
        (member_uuid, 'Healing for my mother', 'Please pray for my mother''s recovery from illness. She''s been in the hospital for two weeks.', 'active'::public.prayer_status, 45),
        (member_uuid, 'Job opportunity', 'Seeking God''s guidance for a new job opportunity that aligns with His will.', 'answered'::public.prayer_status, 23);

    -- Create sample donations
    INSERT INTO public.donations (donor_id, amount, donation_type, payment_method, transaction_id, notes) VALUES
        (member_uuid, 1000.00, 'Tithe', 'M-Pesa', 'TXN123456789', 'Monthly tithe offering'),
        (admin_uuid, 5000.00, 'Offering', 'Bank Transfer', 'TXN987654321', 'Special offering for church building fund'),
        (pastor_uuid, 2500.00, 'Development', 'Cash', 'TXN456789123', 'Development fund contribution');

    -- Create sample activities
    INSERT INTO public.user_activities (user_id, activity_type, resource_type, resource_id, metadata) VALUES
        (member_uuid, 'content_view', 'sermon', gen_random_uuid(), '{"duration": 45, "completed": true}'::jsonb),
        (admin_uuid, 'livestream_start', 'livestream', livestream_id, '{"viewer_count": 127}'::jsonb),
        (pastor_uuid, 'content_create', 'devotional', gen_random_uuid(), '{"title": "Daily Devotional - Faith in Action"}'::jsonb);

EXCEPTION
    WHEN foreign_key_violation THEN
        RAISE NOTICE 'Foreign key error: %', SQLERRM;
    WHEN unique_violation THEN
        RAISE NOTICE 'Unique constraint error: %', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE 'Unexpected error: %', SQLERRM;
END $$;