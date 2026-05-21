/// PROJECT KHANAY KA SCENE - Configuration
/// API URLs and app constants.

class AppConfig {
  // Live Google Cloud Run Backend URL
  static const String backendBaseUrl = 'https://khanay-ka-scene-backend-691960178051.us-central1.run.app';

  // API Endpoints
  static const String chefRegister = '$backendBaseUrl/api/chef/register';
  static const String chefRegisterVoice =
      '$backendBaseUrl/api/chef/register-voice';
  static const String customerRequest = '$backendBaseUrl/api/customer/request';
  static const String customerRequestVoice =
      '$backendBaseUrl/api/customer/request-voice';
  static const String customerSelect = '$backendBaseUrl/api/customer/select';
  static const String bookingCreateBookings =
      '$backendBaseUrl/api/booking/create-bookings';
  static const String bookingFollowUp = '$backendBaseUrl/api/booking/follow-up';
  static String bookingStatus(String requestId) =>
      '$backendBaseUrl/api/booking/status/$requestId';
  static const String bookingComplete = '$backendBaseUrl/api/booking/complete';
  static const String ratings = '$backendBaseUrl/api/ratings';
  static String logs(String requestId) =>
      '$backendBaseUrl/api/logs/$requestId';
  static const String health = '$backendBaseUrl/api/health';
  
  // Provider endpoints (in-app chef confirmation)
  static const String providerInbox = '$backendBaseUrl/api/provider/inbox';
  static const String providerRespond = '$backendBaseUrl/api/provider/respond';
}
