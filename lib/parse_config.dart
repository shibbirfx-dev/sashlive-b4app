// Parse Server configuration for Back4App
//
// To migrate from Firebase to Back4App:
// 1. Sign up for Back4App at https://www.back4app.com
// 2. Create a new Parse Server app
// 3. Go to "App Settings" and copy your Application ID and REST API Key
// 4. Replace the placeholder values below
// 5. The serverUrl for Back4App is always: https://parseapi.back4app.com
//
// For development, you can also self-host Parse Server:
// https://docs.parseplatform.org/parse-server/guide/

class ParseConfig {
  // Get these from https://dashboard.back4app.com
  static const String applicationId = String.fromEnvironment(
    'PARSE_APP_ID',
    defaultValue: 'YOUR_BACK4APP_APP_ID',
  );

  // REST API Key from Back4App dashboard (or use Master Key for development only)
  static const String clientKey = String.fromEnvironment(
    'PARSE_CLIENT_KEY',
    defaultValue: 'YOUR_BACK4APP_CLIENT_KEY',
  );

  // Back4App Parse Server endpoint
  static const String serverUrl = 'https://parseapi.back4app.com';

  // Live Query WebSocket URL for real-time subscriptions
  // Format: wss://<your-app-subdomain>.b4a.io
  static const String liveQueryUrl = String.fromEnvironment(
    'PARSE_LIVE_QUERY_URL',
    defaultValue: 'wss://sashlive.b4a.io',
  );

  // Optional: Master Key (for administrative operations - keep secure!)
  // Set via --dart-define=PARSE_MASTER_KEY=...
  static const String masterKey = String.fromEnvironment(
    'PARSE_MASTER_KEY',
    defaultValue: '',
  );

  // Check if we're using placeholder credentials (dev/debug mode)
  static bool get isUsingPlaceholders =>
      applicationId == 'YOUR_BACK4APP_APP_ID' ||
      clientKey == 'YOUR_BACK4APP_CLIENT_KEY';

  // Validate configuration — throws StateError if placeholders were not replaced.
  static void validate() {
    if (applicationId == 'YOUR_BACK4APP_APP_ID') {
      throw StateError(
        'PARSE_APP_ID is not set. '
        'Run with: --dart-define=PARSE_APP_ID=<your_app_id>',
      );
    }
    if (clientKey == 'YOUR_BACK4APP_CLIENT_KEY') {
      throw StateError(
        'PARSE_CLIENT_KEY is not set. '
        'Run with: --dart-define=PARSE_CLIENT_KEY=<your_client_key>',
      );
    }
  }
}
