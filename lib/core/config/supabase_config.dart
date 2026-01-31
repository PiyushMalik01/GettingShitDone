/// Supabase Configuration
/// 
/// To set up your Supabase project:
/// 1. Go to https://supabase.com and create a new project
/// 2. Copy your project URL and anon key from Project Settings > API
/// 3. Create a .env file in the root directory (add to .gitignore)
/// 4. Add your credentials:
///    SUPABASE_URL=your_project_url
///    SUPABASE_ANON_KEY=your_anon_key
/// 
/// For development, we're storing them here temporarily.
/// IMPORTANT: Never commit real credentials to version control!

import 'package:flutter_dotenv/flutter_dotenv.dart';

class SupabaseConfig {
  // TODO: Replace these with your Supabase project credentials
  // Get them from: https://app.supabase.com/project/_/settings/api
  
  static final String supabaseUrl = dotenv.env['SUPABASE_URL'] ?? 'YOUR_SUPABASE_URL_HERE';
  static final String supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? 'YOUR_SUPABASE_ANON_KEY_HERE';
  
  // Deep link configuration for authentication redirects
  static const String deepLinkScheme = 'com.wolf.tradetracker';
  
  // Table names
  static const String usersTable = 'users';
  static const String tradesTable = 'trades';
  static const String tradingRulesTable = 'trading_rules';
  
  // Storage buckets
  static const String tradeImagesBucket = 'trade-images';
  static const String profileImagesBucket = 'profile-images';
}
