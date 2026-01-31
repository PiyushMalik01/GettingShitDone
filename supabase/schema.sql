-- ============================================
-- Wolf Trading Journal - Supabase Database Schema
-- ============================================
-- Run this SQL in your Supabase SQL Editor
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- USERS TABLE (extends Supabase auth.users)
-- ============================================
CREATE TABLE IF NOT EXISTS public.users (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  tagline TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Users can only read their own data
CREATE POLICY "Users can view own data"
  ON public.users
  FOR SELECT
  USING (auth.uid() = id);

-- Users can update their own data
CREATE POLICY "Users can update own data"
  ON public.users
  FOR UPDATE
  USING (auth.uid() = id);

-- Automatically create user profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, name, email)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'name', 'Trader'),
    NEW.email
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create profile on signup
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- TRADES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.trades (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Trade Details
  trade_date TIMESTAMPTZ NOT NULL,
  instrument TEXT NOT NULL,
  market TEXT NOT NULL CHECK (market IN ('stocks', 'forex', 'crypto', 'options', 'futures', 'commodities')),
  direction TEXT NOT NULL CHECK (direction IN ('long', 'short')),
  
  -- Prices
  entry_price DECIMAL(18, 8) NOT NULL,
  exit_price DECIMAL(18, 8),
  stop_loss DECIMAL(18, 8),
  target DECIMAL(18, 8),
  quantity DECIMAL(18, 8) NOT NULL,
  leverage DECIMAL(10, 2),
  
  -- P&L
  pnl DECIMAL(18, 2),
  is_open BOOLEAN NOT NULL DEFAULT false,
  
  -- Behavioral Data
  emotion_before INTEGER CHECK (emotion_before >= 2 AND emotion_before <= 10),
  emotion_after INTEGER CHECK (emotion_after >= 2 AND emotion_after <= 10),
  notes TEXT,
  mistakes TEXT,
  
  -- Images/Attachments
  chart_image_url TEXT,
  
  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  -- Indexes for performance
  CONSTRAINT positive_quantity CHECK (quantity > 0)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_trades_user_id ON public.trades(user_id);
CREATE INDEX IF NOT EXISTS idx_trades_trade_date ON public.trades(trade_date DESC);
CREATE INDEX IF NOT EXISTS idx_trades_is_open ON public.trades(is_open);
CREATE INDEX IF NOT EXISTS idx_trades_market ON public.trades(market);

-- Enable Row Level Security
ALTER TABLE public.trades ENABLE ROW LEVEL SECURITY;

-- Users can only see their own trades
CREATE POLICY "Users can view own trades"
  ON public.trades
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own trades
CREATE POLICY "Users can insert own trades"
  ON public.trades
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own trades
CREATE POLICY "Users can update own trades"
  ON public.trades
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own trades
CREATE POLICY "Users can delete own trades"
  ON public.trades
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- TRADING RULES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.trading_rules (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Rules
  max_trades_per_day INTEGER,
  risk_per_trade_percent DECIMAL(5, 2),
  preferred_sessions TEXT[], -- e.g., ['morning', 'afternoon', 'evening']
  preferred_markets TEXT[], -- e.g., ['stocks', 'forex']
  max_daily_loss DECIMAL(18, 2),
  max_position_size DECIMAL(18, 2),
  
  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  
  UNIQUE(user_id)
);

-- Enable Row Level Security
ALTER TABLE public.trading_rules ENABLE ROW LEVEL SECURITY;

-- Users can only see their own rules
CREATE POLICY "Users can view own trading rules"
  ON public.trading_rules
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own rules
CREATE POLICY "Users can insert own trading rules"
  ON public.trading_rules
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own rules
CREATE POLICY "Users can update own trading rules"
  ON public.trading_rules
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own rules
CREATE POLICY "Users can delete own trading rules"
  ON public.trading_rules
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- UPDATED_AT TRIGGER FUNCTION
-- ============================================
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to all tables
CREATE TRIGGER set_users_updated_at
  BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_trades_updated_at
  BEFORE UPDATE ON public.trades
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_trading_rules_updated_at
  BEFORE UPDATE ON public.trading_rules
  FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- ============================================
-- STORAGE BUCKETS
-- ============================================
-- Run these in Supabase Storage section or via SQL

-- Trade images bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('trade-images', 'trade-images', false)
ON CONFLICT DO NOTHING;

-- Profile images bucket
INSERT INTO storage.buckets (id, name, public)
VALUES ('profile-images', 'profile-images', false)
ON CONFLICT DO NOTHING;

-- Storage policies for trade images
CREATE POLICY "Users can upload trade images"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'trade-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can view own trade images"
  ON storage.objects
  FOR SELECT
  USING (
    bucket_id = 'trade-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete own trade images"
  ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'trade-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- Storage policies for profile images
CREATE POLICY "Users can upload profile images"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'profile-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can view own profile images"
  ON storage.objects
  FOR SELECT
  USING (
    bucket_id = 'profile-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can update own profile images"
  ON storage.objects
  FOR UPDATE
  USING (
    bucket_id = 'profile-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

CREATE POLICY "Users can delete own profile images"
  ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'profile-images' AND
    auth.uid()::text = (storage.foldername(name))[1]
  );

-- ============================================
-- ANALYTICS VIEWS (Read-Only)
-- ============================================

-- User trading statistics view
CREATE OR REPLACE VIEW public.user_trading_stats AS
SELECT
  t.user_id,
  COUNT(*) as total_trades,
  COUNT(*) FILTER (WHERE NOT t.is_open) as closed_trades,
  COUNT(*) FILTER (WHERE NOT t.is_open AND t.pnl > 0) as winning_trades,
  COUNT(*) FILTER (WHERE NOT t.is_open AND t.pnl < 0) as losing_trades,
  ROUND(
    (COUNT(*) FILTER (WHERE NOT t.is_open AND t.pnl > 0)::DECIMAL / 
     NULLIF(COUNT(*) FILTER (WHERE NOT t.is_open), 0) * 100), 2
  ) as win_rate,
  SUM(t.pnl) FILTER (WHERE NOT t.is_open) as total_pnl,
  AVG(t.pnl) FILTER (WHERE NOT t.is_open AND t.pnl > 0) as avg_win,
  AVG(t.pnl) FILTER (WHERE NOT t.is_open AND t.pnl < 0) as avg_loss,
  AVG(t.emotion_before) as avg_emotion_before,
  COUNT(*) FILTER (WHERE t.mistakes IS NOT NULL) as trades_with_mistakes
FROM public.trades t
GROUP BY t.user_id;

-- Grant access to the view
GRANT SELECT ON public.user_trading_stats TO authenticated;

-- ============================================
-- SETUP COMPLETE!
-- ============================================
-- Next steps:
-- 1. Copy your Supabase URL and anon key to supabase_config.dart
-- 2. Enable Email authentication in Supabase Dashboard
-- 3. (Optional) Configure Google/Apple Sign-In providers
-- 4. Test the connection in your Flutter app
-- ============================================
