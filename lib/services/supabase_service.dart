import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  static const String supabaseUrl = 'https://phfernvhkbmoztfyxdhs.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBoZmVybnZoa2Jtb3p0Znl4ZGhzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzYyMzgyOTcsImV4cCI6MjA5MTgxNDI5N30.7HJtRQ2DMC0SGRyhSvppfLjf4w3nOTxuEWshUNKYDiU';

  static Future<void> init() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  final SupabaseClient client = Supabase.instance.client;

  // PRODUCT QUERIES
  Future<List<Map<String, dynamic>>> fetchProducts({
    String? collegeId,
    String? city,
  }) async {
    // Select products joined with colleges and seller profiles
    var query = client.from('products').select('*, colleges!inner(*), seller:profiles(full_name)');

    if (collegeId != null) {
      query = query.eq('college_id', collegeId);
    } else if (city != null) {
      query = query.eq('colleges.city', city);
    }

    return await query.order('created_at', ascending: false);
  }

  Future<void> createProduct(Map<String, dynamic> product) async {
    // Ensure we are inserting into the correct table with the correct fields
    await client.from('products').insert(product);
  }

  Future<void> updateProductStatus(String productId, String status) async {
    await client.from('products').update({'is_sold': status == 'sold'}).eq('id', productId);
  }

  Future<String> uploadImage(XFile imageFile) async {
    final fileName = 'prod_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = 'listings/$fileName';
    
    final bytes = await imageFile.readAsBytes();
    await client.storage.from('product_images').uploadBinary(
      path, 
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    
    return client.storage.from('product_images').getPublicUrl(path);
  }

  Future<String> uploadAvatar(XFile imageFile) async {
    final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = 'avatars/$fileName';
    
    final bytes = await imageFile.readAsBytes();
    await client.storage.from('avatars').uploadBinary(
      path, 
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    
    return client.storage.from('avatars').getPublicUrl(path);
  }

  Future<String> uploadVerificationId(XFile imageFile) async {
    final fileName = 'id_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = 'ids/$fileName';
    
    final bytes = await imageFile.readAsBytes();
    await client.storage.from('verification_ids').uploadBinary(
      path, 
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    
    return client.storage.from('verification_ids').getPublicUrl(path);
  }

  // PROFILE QUERIES
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    return await client.from('profiles').select().eq('id', userId).maybeSingle();
  }

  Future<List<String>> fetchLocations() async {
    final res = await client.from('colleges').select('city');
    final cities = (res as List).map((e) => e['city'] as String).toSet().toList();
    cities.sort();
    return cities;
  }

  Future<List<Map<String, dynamic>>> fetchCollegesByCity(String city) async {
    return await client.from('colleges').select().eq('city', city).order('name');
  }

  Future<void> finalizeProfile({
    required String userId,
    required String fullName,
    required String collegeId,
    required String? avatarUrl,
  }) async {
    try {
      await client.from('profiles').upsert({
        'id': userId,
        'full_name': fullName,
        'college_id': collegeId,
        'avatar_url': avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });
      debugPrint('✅ Profile saved successfully for $userId');
    } catch (e) {
      debugPrint('❌ Profile save failed: $e');
    }
  }

  // MESSAGING QUERIES
  Future<List<Map<String, dynamic>>> fetchConversations(String userId) async {
    return await client.from('conversations')
      .select('*, products(title), buyer_profile:profiles!conversations_buyer_id_fkey(full_name, avatar_url), seller_profile:profiles!conversations_seller_id_fkey(full_name, avatar_url)')
      .or('buyer_id.eq.$userId,seller_id.eq.$userId')
      .order('updated_at', ascending: false);
  }

  Stream<List<Map<String, dynamic>>> getMessagesStream(String conversationId) {
    return client.from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      .order('created_at', ascending: true);
  }

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
  }) async {
    await client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
    });
    
    await client.from('conversations').update({
      'last_message': content,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', conversationId);
  }

  Future<String> getOrCreateConversation({
    required String productId,
    required String buyerId,
    required String sellerId,
  }) async {
    final existing = await client.from('conversations')
      .select()
      .eq('product_id', productId)
      .eq('buyer_id', buyerId)
      .maybeSingle();

    if (existing != null) return existing['id'];

    final res = await client.from('conversations').insert({
      'product_id': productId,
      'buyer_id': buyerId,
      'seller_id': sellerId,
    }).select().single();

    return res['id'];
  }
}
