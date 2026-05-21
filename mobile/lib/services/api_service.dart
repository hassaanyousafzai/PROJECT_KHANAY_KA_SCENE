/// PROJECT KHANAY KA SCENE - API Service
/// HTTP client for all backend API calls.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _client = http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
      };

  // ============================================
  // HEALTH CHECK
  // ============================================
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await _client.get(
      Uri.parse(AppConfig.health),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // CHEF REGISTRATION
  // ============================================
  Future<Map<String, dynamic>> registerChef({
    required String phone,
    required String message,
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.chefRegister),
      headers: _headers,
      body: jsonEncode({
        'phone': phone,
        'message': message,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // CUSTOMER REQUEST
  // ============================================
  Future<Map<String, dynamic>> createCustomerRequest({
    required String customerName,
    required String customerPhone,
    required String message,
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.customerRequest),
      headers: _headers,
      body: jsonEncode({
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'message': message,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // SELECT CHEFS
  // ============================================
  Future<Map<String, dynamic>> selectChefs({
    required String requestId,
    required String message,
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.customerSelect),
      headers: _headers,
      body: jsonEncode({
        'request_id': requestId,
        'message': message,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // CREATE BOOKINGS
  // ============================================
  Future<Map<String, dynamic>> createBookings({
    required String requestId,
    required List<String> chefIds,
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.bookingCreateBookings),
      headers: _headers,
      body: jsonEncode({
        'request_id': requestId,
        'chef_ids': chefIds,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // BOOKING STATUS
  // ============================================
  Future<Map<String, dynamic>> getBookingStatus(String requestId) async {
    final response = await _client.get(
      Uri.parse(AppConfig.bookingStatus(requestId)),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // FOLLOW-UP
  // ============================================
  Future<Map<String, dynamic>> getFollowUp(String bookingId) async {
    final response = await _client.post(
      Uri.parse(AppConfig.bookingFollowUp),
      headers: _headers,
      body: jsonEncode({
        'booking_id': bookingId,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // COMPLETE BOOKING
  // ============================================
  Future<Map<String, dynamic>> completeBooking(String bookingId) async {
    final response = await _client.post(
      Uri.parse(AppConfig.bookingComplete),
      headers: _headers,
      body: jsonEncode({
        'booking_id': bookingId,
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // RATING
  // ============================================
  Future<Map<String, dynamic>> submitRating({
    required String bookingId,
    required int ratingScore,
    String? reviewText,
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.ratings),
      headers: _headers,
      body: jsonEncode({
        'booking_id': bookingId,
        'rating_score': ratingScore,
        'review_text': reviewText ?? '',
      }),
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // AGENT LOGS
  // ============================================
  Future<Map<String, dynamic>> getAgentLogs(String requestId) async {
    final response = await _client.get(
      Uri.parse(AppConfig.logs(requestId)),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  // ============================================
  // PROVIDER INBOX & RESPOND
  // ============================================
  Future<Map<String, dynamic>> getProviderInbox(String phone) async {
    final response = await _client.get(
      Uri.parse('${AppConfig.providerInbox}?phone=${Uri.encodeComponent(phone)}'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> providerRespond({
    required String bookingId,
    required String responseText, // "HAAN" or "NAHI"
  }) async {
    final response = await _client.post(
      Uri.parse(AppConfig.providerRespond),
      headers: _headers,
      body: jsonEncode({
        'booking_id': bookingId,
        'response': responseText,
      }),
    );
    return jsonDecode(response.body);
  }
}
