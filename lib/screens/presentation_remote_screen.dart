import 'package:flutter/material.dart';
import 'dart:convert';

import '../models/presentation_state.dart';
import '../services/websocket_service.dart';
import '../widgets/server_connection_widget.dart';
import '../widgets/slide_navigator_widget.dart';
import '../widgets/presentation_controls_widget.dart';

/// Главный экран управления презентацией
class PresentationRemoteScreen extends StatefulWidget {
  const PresentationRemoteScreen({super.key});

  @override
  State<PresentationRemoteScreen> createState() => _PresentationRemoteScreenState();
}

class _PresentationRemoteScreenState extends State<PresentationRemoteScreen> {
  final WebSocketService _webSocketService = WebSocketService();
  final TextEditingController _serverController = TextEditingController();
  final TextEditingController _slidesController = TextEditingController();
  
  PresentationState _state = const PresentationState();

  @override
  void initState() {
    super.initState();
    _serverController.text = '192.168.31.102:8765'; // Значение по умолчанию
  }

  /// Подключается к серверу
  void _connectToServer() {
    final serverAddress = _serverController.text.trim();
    if (serverAddress.isEmpty) {
      _updateState(_state.copyWith(
        connectionStatus: 'Error: Please enter server address'
      ));
      return;
    }

    try {
      _updateState(_state.copyWith(
        isConnected: false,
        connectionStatus: 'Connecting...',
      ));

      final channel = _webSocketService.connect(serverAddress);
      
      channel.stream.listen(
        _handleServerMessage,
        onDone: _onConnectionDone,
        onError: _onConnectionError,
      );
      
      _updateState(_state.copyWith(
        isConnected: true,
        connectionStatus: 'Connected',
      ));
    } catch (e) {
      _updateState(_state.copyWith(
        connectionStatus: 'Connection failed: $e',
      ));
    }
  }

  /// Обрабатывает отключение от сервера
  void _onConnectionDone() {
    _updateState(_state.copyWith(
      isConnected: false,
      connectionStatus: 'Disconnected',
      hasPresentation: false,
    ));
  }

  /// Обрабатывает ошибки соединения
  void _onConnectionError(error) {
    _updateState(_state.copyWith(
      isConnected: false,
      connectionStatus: 'Error: $error',
    ));
  }

  /// Отключается от сервера
  void _disconnectFromServer() {
    _webSocketService.disconnect();
    _updateState(const PresentationState());
  }

  /// Обрабатывает сообщения от сервера
  void _handleServerMessage(dynamic message) {
    try {
      final data = json.decode(message);
      print('Parsed JSON: $data');
      
      if (data is Map) {
        if (data['type'] == 'presentation_info') {
          _handlePresentationInfo(data['data']);
        } else if (data['type'] == 'command_response') {
          _updateState(_state.copyWith(
            lastResponse: data['result']?.toString() ?? 'Command executed',
          ));
        } else if (data['type'] == 'welcome') {
          _handlePresentationInfo(data['presentation_info']);
          _updateState(_state.copyWith(
            lastResponse: data['message'] ?? 'Connected',
          ));
        }
      }
    } catch (e) {
      print('Not JSON, handling as text: $e');
      _updateState(_state.copyWith(
        lastResponse: message.toString(),
      ));
    }
  }

  /// Обрабатывает информацию о презентации
  void _handlePresentationInfo(Map<String, dynamic> info) {
    print('Presentation info: $info');
    
    final newState = _state.copyWith(
      currentSlide: (info['current_slide'] ?? 1).toInt(),
      totalSlides: (info['total_slides'] ?? 1).toInt(),
      hasPresentation: info['has_presentation'] ?? false,
      inSlideshow: info['in_slideshow'] ?? false,
    );
    
    _updateState(newState);
    _slidesController.text = newState.totalSlides.toString();
  }

  /// Отправляет команду на сервер
  void _sendCommand(String command) {
    if (_state.isConnected) {
      _webSocketService.sendCommand(command);
    } else {
      _updateState(_state.copyWith(
        lastResponse: 'Not connected to server',
      ));
    }
  }

  /// Переходит к указанному слайду
  void _goToSlide(int slideNumber) {
    if (_state.isConnected && slideNumber >= 1 && slideNumber <= _state.totalSlides) {
      _sendCommand('SLIDE:$slideNumber');
      _updateState(_state.copyWith(currentSlide: slideNumber));
    }
  }

  /// Устанавливает общее количество слайдов
  void _setTotalSlides(int count) {
    if (_state.isConnected && count >= 1) {
      _sendCommand('SET_SLIDES:$count');
      _updateState(_state.copyWith(
        totalSlides: count,
        currentSlide: _state.currentSlide.clamp(1, count),
      ));
    }
  }

  /// Обновляет информацию о презентации
  void _refreshPresentationInfo() {
    _sendCommand('GET_INFO');
  }

  /// Обновляет состояние и перерисовывает виджет
  void _updateState(PresentationState newState) {
    setState(() {
      _state = newState;
    });
  }

  @override
  void dispose() {
    _webSocketService.disconnect();
    _serverController.dispose();
    _slidesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Presentation Remote - ${_state.statusText}'),
        backgroundColor: _state.statusColor,
        actions: _buildAppBarActions(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 20),
          child: Column(
            children: [
              // Виджет подключения к серверу
              ServerConnectionWidget(
                serverController: _serverController,
                isConnected: _state.isConnected,
                connectionStatus: _state.connectionStatus,
                onConnect: _connectToServer,
                onDisconnect: _disconnectFromServer,
              ),

              // Основной контент
              _state.isConnected 
                  ? _buildConnectedContent()
                  : _buildDisconnectedContent(),
            ],
          ),
        ),
      ),
    );
  }

  /// Строит действия в AppBar
  List<Widget> _buildAppBarActions() {
    if (!_state.isConnected) return [];
    
    return [
      IconButton(
        icon: const Icon(Icons.refresh),
        onPressed: _refreshPresentationInfo,
        tooltip: 'Refresh presentation info',
      ),
    ];
  }

  /// Строит контент для подключенного состояния
  Widget _buildConnectedContent() {
    return Column(
      children: [
        // Статус презентации
        _buildPresentationStatus(),
        
        // Навигатор слайдов
        if (_state.hasPresentation && _state.totalSlides > 1) ...[
          SlideNavigatorWidget(
            currentSlide: _state.currentSlide,
            totalSlides: _state.totalSlides,
            onSlideChanged: _goToSlide,
            onTotalSlidesChanged: _setTotalSlides,
          ),
          const Divider(),
        ],

        // Управление презентацией
        PresentationControlsWidget(
          hasPresentation: _state.hasPresentation,
          inSlideshow: _state.inSlideshow,
          currentSlide: _state.currentSlide,
          onCommandSent: _sendCommand,
        ),
      ],
    );
  }

  /// Строит виджет статуса презентации
  Widget _buildPresentationStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        children: [
          Text(
            _state.hasPresentation 
                ? 'Slide ${_state.currentSlide} of ${_state.totalSlides}'
                : 'No presentation detected',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _state.hasPresentation ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _state.lastResponse.isNotEmpty ? _state.lastResponse : 'Ready to control',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          if (!_state.hasPresentation) 
            const Text(
              'Please open a PowerPoint presentation on your computer',
              style: TextStyle(
                fontSize: 12,
                color: Colors.orange,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }

  /// Строит контент для отключенного состояния
  Widget _buildDisconnectedContent() {
    return Container(
      padding: const EdgeInsets.all(40),
      child: const Column(
        children: [
          Icon(
            Icons.wifi_off,
            size: 80,
            color: Colors.grey,
          ),
          SizedBox(height: 20),
          Text(
            'Not connected to server',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Enter server address and press Connect',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}