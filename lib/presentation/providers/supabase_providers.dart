import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wolf/data/services/supabase_auth_service.dart';
import 'package:wolf/data/repositories/supabase_trades_repository.dart';
import 'package:wolf/data/services/image_upload_service.dart';

/// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Supabase auth service provider
final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseAuthService(client);
});

/// Supabase trades repository provider
final supabaseTradesRepositoryProvider = Provider<SupabaseTradesRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseTradesRepository(client);
});

/// Image upload service provider
final imageUploadServiceProvider = Provider<ImageUploadService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return ImageUploadService(client);
});
