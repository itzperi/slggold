import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthService {
  final SupabaseClient _client;
  AuthService(this._client);

  SupabaseClient get client => _client;

  Future<bool> isUsernameAvailable(String username) async {
    final result = await _client
        .from('profiles')
        .select('username')
        .eq('username', username.trim().toLowerCase())
        .maybeSingle();
    return result == null;
  }

  String hashPin(String pin) {
    final saltedPin = 'SLG_GOLDS_SECURE_$pin';
    final bytes = utf8.encode(saltedPin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool verifyPin(String enteredPin, String storedPinHash) {
    final hashedInput = hashPin(enteredPin);
    return hashedInput == storedPinHash;
  }

  Future<void> setupPin(String userId, String pin) async {
    final pinHash = hashPin(pin);
    await _client
        .from('profiles')
        .update({'pin_hash': pinHash})
        .eq('id', userId);
  }

  Future<Map<String, dynamic>> registerDirect({
    required String fullName,
    required DateTime dob,
    required int age,
    required String placeOfBirth,
    required String fatherName,
    required String gender,
    required String username,
    required String password,
    required String pin,
    required int pinLength,
    required String pinTypeLabel,
    required String address,
    required String aadhaarNumber,
    required String mobileNumber,
    String nomineeName = '',
    String nomineeRelationship = '',
  }) => registerCustomer(
    fullName: fullName,
    dob: dob,
    age: age,
    placeOfBirth: placeOfBirth,
    fatherName: fatherName,
    gender: gender,
    username: username,
    password: password,
    pin: pin,
    pinLength: pinLength,
    pinTypeLabel: pinTypeLabel,
    address: address,
    aadhaarNumber: aadhaarNumber,
    mobileNumber: mobileNumber,
    nomineeName: nomineeName,
    nomineeRelationship: nomineeRelationship,
  );

  Future<Map<String, dynamic>> registerCustomer({
    required String fullName,
    required DateTime dob,
    required int age,
    required String placeOfBirth,
    required String fatherName,
    required String gender,
    required String username,
    required String password,
    required String pin,
    required int pinLength,
    required String pinTypeLabel,
    required String address,
    required String aadhaarNumber,
    required String mobileNumber,
    String nomineeName = '',
    String nomineeRelationship = '',
  }) async {
    final cleanAadhaar = aadhaarNumber.replaceAll(' ', '');
    final maskedAadhaar =
        'XXXX XXXX ${cleanAadhaar.length >= 4 ? cleanAadhaar.substring(cleanAadhaar.length - 4) : cleanAadhaar}';
    final formattedMobile = mobileNumber.startsWith('+91')
        ? mobileNumber
        : '+91$mobileNumber';
    final pinHash = hashPin(pin);

    final authEmail = '${username.trim().toLowerCase()}@slggolds.app';

    String? authUserId;
    try {
      final authResponse = await _client.auth.signUp(
        email: authEmail,
        password: password,
      );
      authUserId = authResponse.user?.id;
      if (authUserId == null) {
        throw Exception('Account creation failed. Please try again.');
      }
    } on AuthApiException catch (e) {
      if (e.code != 'user_already_exists') {
        throw Exception('Account creation failed. Please try again.');
      }

      // Recovery path: auth user exists but profile may not.
      final signInResponse = await _client.auth.signInWithPassword(
        email: authEmail,
        password: password,
      );
      authUserId = signInResponse.user?.id;
      if (authUserId == null) {
        throw Exception(
          'This username is already taken. Please choose a different one.',
        );
      }

      final existingProfile = await _client
          .from('profiles')
          .select()
          .eq('id', authUserId)
          .maybeSingle();
      if (existingProfile != null) {
        return Map<String, dynamic>.from(existingProfile);
      }
    }

    final profileInsertMap = {
      'id': authUserId,
      'full_name': fullName.trim(),
      'dob':
          '${dob.year}-${dob.month.toString().padLeft(2, '0')}-${dob.day.toString().padLeft(2, '0')}',
      'age': age,
      'place_of_birth': placeOfBirth.trim(),
      'father_name': fatherName.trim(),
      'gender': gender.toLowerCase(),
      'username': username.trim().toLowerCase(),
      'pin_hash': pinHash,
      'pin_length': pinLength,
      'pin_type_label': pinTypeLabel,
      'address': address.trim(),
      'aadhaar_number': cleanAadhaar,
      'aadhaar_masked': maskedAadhaar,
      'mobile_number': formattedMobile,
      'nominee_name': nomineeName.trim(),
      'nominee_relationship': nomineeRelationship.trim(),
      'role': 'customer',
      'is_suspended': false,
      'kyc_verified': false,
      'biometric_enabled': false,
      'notification_enabled': true,
      'member_since': DateTime.now().toIso8601String(),
    };

    try {
      final response = await _client
          .from('profiles')
          .insert(profileInsertMap)
          .select()
          .single();
      return Map<String, dynamic>.from(response);
    } on PostgrestException catch (e) {
      if (e.code == '23505') {
        await _client.auth.signOut();
        throw Exception(
          'Username already taken. Please choose a different one.',
        );
      }
      if (e.code == '428C9') {
        await _client.auth.signOut();
        throw Exception('Failed to save your profile. Please try again.');
      }
      await _client.auth.signOut();
      throw Exception(
        'Failed to save your profile. Your account was created. Please contact support with your username.',
      );
    }
  }

  Future<Map<String, dynamic>> loginExistingCustomer(
    String username,
    String password,
  ) async {
    final authEmail = '${username.trim().toLowerCase()}@slggolds.app';

    try {
      final authResponse = await _client.auth.signInWithPassword(
        email: authEmail,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Invalid username or password.');
      }

      final profile = await _client
          .from('profiles')
          .select()
          .eq('id', authResponse.user!.id)
          .maybeSingle();

      if (profile == null) {
        await _client.auth.signOut();
        throw Exception(
          'Account setup is incomplete. Please register again or contact support.',
        );
      }

      if (profile['is_suspended'] == true) {
        await _client.auth.signOut();
        throw Exception(
          'Your account has been suspended. Please contact SLG Golds support.',
        );
      }

      if (profile['role'] == 'admin') {
        await _client.auth.signOut();
        throw Exception('Please use the admin login portal.');
      }

      return Map<String, dynamic>.from(profile);
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception(
          'Invalid username or password. Please check your credentials.',
        );
      }
      if (e.message.contains('Email not confirmed')) {
        throw Exception(
          'Email not confirmed. Please check your Supabase settings.',
        );
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    return await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
  }

  Future<Map<String, dynamic>> loginAdmin(String email, String password) async {
    const adminEmail = 'admin@slggolds.com';
    const adminPassword = 'Admin@123';

    if (email.trim().toLowerCase() != adminEmail || password != adminPassword) {
      throw Exception('Invalid admin credentials.');
    }

    final authResponse = await _client.auth.signInWithPassword(
      email: adminEmail,
      password: adminPassword,
    );

    if (authResponse.user == null) throw Exception('Admin login failed.');

    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', authResponse.user!.id)
        .single();

    if (profile['role'] != 'admin') {
      await _client.auth.signOut();
      throw Exception('Access denied.');
    }

    return Map<String, dynamic>.from(profile);
  }

  Future<void> signOut() async => await _client.auth.signOut();
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(Supabase.instance.client),
);
