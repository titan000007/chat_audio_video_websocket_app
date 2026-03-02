/// Server Configuration for Multi-Device Chat
///
/// Update SERVER_IP to your machine's IP address for devices on the same network
/// to communicate with each other

class ServerConfig {
  /// 🔧 UPDATE THIS IP ADDRESS
  ///
  /// To find your machine's IP:
  /// macOS/Linux: Open Terminal and run: ifconfig
  /// Windows: Open Command Prompt and run: ipconfig
  ///
  /// Look for inet/IPv4 address like: 192.168.x.x or 10.0.x.x
  /// Device 1: 192.168.1.13
  /// Device 2: 192.168.1.8
  /// Device 3: 192.168.1.2
  /// Server: 192.168.1.20
  static const String SERVER_IP = '192.168.1.24';

  static const int SERVER_PORT = 3000;

  static String get socketUrl => 'http://$SERVER_IP:$SERVER_PORT';

  /// Get server URL for display
  static String get displayUrl {
    return 'Socket Server: $socketUrl';
  }
}
