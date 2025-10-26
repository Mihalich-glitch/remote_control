import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';

/// Сервис для работы с WebSocket соединением
class WebSocketService {
  WebSocketChannel? _channel;
  
  /// Подключается к серверу
  WebSocketChannel connect(String serverAddress) {
    _channel = IOWebSocketChannel.connect(Uri.parse('ws://$serverAddress'));
    return _channel!;
  }
  
  /// Отправляет команду на сервер
  void sendCommand(String command) {
    _channel?.sink.add(command);
    print('Sent: $command');
  }
  
  /// Закрывает соединение
  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
  
  /// Проверяет активность соединения
  bool get isConnected => _channel != null;
}