/// Where the backend runs. Default = your laptop.
///   flutter build web --dart-define=API_URL=https://api.yoursite.com
const String apiBaseUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');
