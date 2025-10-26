import 'package:flutter/material.dart';

/// Виджет для управления подключением к серверу
class ServerConnectionWidget extends StatelessWidget {
  final TextEditingController serverController;
  final bool isConnected;
  final String connectionStatus;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  const ServerConnectionWidget({
    super.key,
    required this.serverController,
    required this.isConnected,
    required this.connectionStatus,
    required this.onConnect,
    required this.onDisconnect,
  });

  /// Показывает диалог с информацией о формате адреса
  void _showAddressInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Server Address Format'),
        content: const Text(
          'Enter server address in format:\n\n'
          'IP:PORT\n\n'
          'Examples:\n'
          '• 192.168.1.100:8765\n'
          '• 10.0.2.2:8765 (Android Emulator)\n'
          '• localhost:8765 (iOS Simulator)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.blue[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок секции
          Text(
            'Server Connection',  
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 12),
          
          // Поле ввода и кнопка подключения
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: serverController,
                  decoration: InputDecoration(
                    labelText: 'Server Address',
                    hintText: '192.168.1.100:8765',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.computer),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.info),
                      onPressed: () => _showAddressInfoDialog(context),
                    ),
                  ),
                  enabled: !isConnected, // Блокируем поле при подключении
                ),
              ),
              const SizedBox(width: 10),
              
              // Кнопка подключения/отключения
              _buildConnectionButton(),
            ],
          ),
          const SizedBox(height: 8),
          
          // Статус подключения
          _buildConnectionStatus(),
        ],
      ),
    );
  }

  /// Строит кнопку подключения/отключения
  Widget _buildConnectionButton() {
    if (!isConnected) {
      return ElevatedButton.icon(
        onPressed: onConnect,
        icon: const Icon(Icons.link),
        label: const Text('Connect'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      );
    } else {
      return ElevatedButton.icon(
        onPressed: onDisconnect,
        icon: const Icon(Icons.link_off),
        label: const Text('Disconnect'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
        ),
      );
    }
  }

  /// Строит виджет статуса подключения
  Widget _buildConnectionStatus() {
    return Row(
      children: [
        Icon(
          isConnected ? Icons.wifi : Icons.wifi_off,
          size: 16,
          color: isConnected ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            connectionStatus,
            style: TextStyle(
              color: isConnected ? Colors.green : Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}