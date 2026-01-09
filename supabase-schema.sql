-- ACTV Fitness App - Supabase Schema
-- Run this in your Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends auth.users)
CREATE TABLE public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Groups table
CREATE TABLE public.groups (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    invite_code TEXT NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Group members table
CREATE TABLE public.group_members (
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (group_id, user_id)
);

-- Workouts table
CREATE TABLE public.workouts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('Strength', 'Cardio', 'Sport', 'Other')),
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    calories INTEGER CHECK (calories >= 0),
    steps INTEGER CHECK (steps >= 0),
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Achievement definitions table
CREATE TABLE public.achievement_definitions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    icon_name TEXT NOT NULL,
    tier TEXT NOT NULL CHECK (tier IN ('common', 'rare', 'legendary')),
    metric_type TEXT NOT NULL CHECK (metric_type IN ('workoutCount', 'totalSteps', 'cardioMinutes', 'strengthWorkouts', 'uniqueDays', 'totalMinutes')),
    threshold INTEGER NOT NULL CHECK (threshold > 0),
    is_weekly BOOLEAN NOT NULL DEFAULT false
);

-- User achievements table
CREATE TABLE public.user_achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
    achievement_id UUID NOT NULL REFERENCES public.achievement_definitions(id) ON DELETE CASCADE,
    earned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    week_start_date DATE,
    is_weekly BOOLEAN NOT NULL DEFAULT false,
    UNIQUE (user_id, group_id, achievement_id, week_start_date)
);

-- Form feedback videos table (for AI Coach)
CREATE TABLE public.form_feedback_videos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    storage_path TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
    feedback_text TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    processed_at TIMESTAMPTZ
);

-- Indexes for performance
CREATE INDEX idx_workouts_user_id ON public.workouts(user_id);
CREATE INDEX idx_workouts_group_id ON public.workouts(group_id);
CREATE INDEX idx_workouts_created_at ON public.workouts(created_at);
CREATE INDEX idx_user_achievements_user_id ON public.user_achievements(user_id);
CREATE INDEX idx_user_achievements_group_id ON public.user_achievements(group_id);
CREATE INDEX idx_user_achievements_week_start ON public.user_achievements(week_start_date);
CREATE INDEX idx_group_members_user_id ON public.group_members(user_id);

-- Row Level Security (RLS) Policies

-- Enable RLS
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.groups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.achievement_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_feedback_videos ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users can view their own profile" ON public.users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON public.users
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" ON public.users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Groups policies (users can see groups they're members of)
CREATE POLICY "Users can view groups they belong to" ON public.groups
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.group_members
            WHERE group_id = groups.id AND user_id = auth.uid()
        )
    );

CREATE POLICY "Users can create groups" ON public.groups
    FOR INSERT WITH CHECK (auth.uid() = created_by);

-- Group members policies
CREATE POLICY "Users can view members of their groups" ON public.group_members
    FOR SELECT USING (
        user_id = auth.uid() OR
        EXISTS (
            SELECT 1 FROM public.group_members gm
            WHERE gm.group_id = group_members.group_id AND gm.user_id = auth.uid()
        )
    );

CREATE POLICY "Users can join groups" ON public.group_members
    FOR INSERT WITH CHECK (user_id = auth.uid());

-- Workouts policies (within group)
CREATE POLICY "Users can view workouts in their groups" ON public.workouts
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.group_members
            WHERE group_id = workouts.group_id AND user_id = auth.uid()
        )
    );

CREATE POLICY "Users can create their own workouts" ON public.workouts
    FOR INSERT WITH CHECK (
        user_id = auth.uid() AND
        EXISTS (
            SELECT 1 FROM public.group_members
            WHERE group_id = workouts.group_id AND user_id = auth.uid()
        )
    );

-- Achievement definitions (public read)
CREATE POLICY "Everyone can view achievement definitions" ON public.achievement_definitions
    FOR SELECT USING (true);

-- User achievements policies
CREATE POLICY "Users can view achievements in their groups" ON public.user_achievements
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.group_members
            WHERE group_id = user_achievements.group_id AND user_id = auth.uid()
        )
    );

CREATE POLICY "System can create user achievements" ON public.user_achievements
    FOR INSERT WITH CHECK (true);

-- Form feedback videos policies
CREATE POLICY "Users can view their own videos" ON public.form_feedback_videos
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can upload their own videos" ON public.form_feedback_videos
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Seed achievement definitions
INSERT INTO public.achievement_definitions (title, description, icon_name, tier, metric_type, threshold, is_weekly) VALUES
    ('Weekly Champ', 'Complete 5 workouts this week', 'trophy.fill', 'rare', 'workoutCount', 5, true),
    ('Step Master', 'Reach 50,000 steps this week', 'figure.walk', 'rare', 'totalSteps', 50000, true),
    ('Cardio King', 'Log 150+ cardio minutes this week', 'heart.fill', 'rare', 'cardioMinutes', 150, true),
    ('Gym Hero', 'Complete 3 strength workouts this week', 'dumbbell.fill', 'rare', 'strengthWorkouts', 3, true),
    ('Consistency', 'Workout on 4 different days this week', 'calendar.badge.clock', 'rare', 'uniqueDays', 4, true),
    ('First Workout', 'Log your first workout', 'star.fill', 'common', 'workoutCount', 1, false),
    ('25 Workouts', 'Complete 25 total workouts', 'flame.fill', 'rare', 'workoutCount', 25, false),
    ('1000 Minutes', 'Log 1000 total minutes of activity', 'clock.badge.checkmark.fill', 'legendary', 'totalMinutes', 1000, false);

-- Storage bucket for form feedback videos
INSERT INTO storage.buckets (id, name, public) VALUES ('form-videos', 'form-videos', false);

-- Storage policies
CREATE POLICY "Users can upload their own videos" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'form-videos' AND auth.uid()::text = (storage.foldername(name))[1]);

CREATE POLICY "Users can view their own videos" ON storage.objects
    FOR SELECT USING (bucket_id = 'form-videos' AND auth.uid()::text = (storage.foldername(name))[1]);
