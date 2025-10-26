import 'package:flutter/material.dart';

/// Виджет с основными кнопками управления презентацией
class PresentationControlsWidget extends StatelessWidget {
  final bool hasPresentation;
  final bool inSlideshow;
  final int currentSlide;
  final ValueChanged<String> onCommandSent;

  const PresentationControlsWidget({
    super.key,
    required this.hasPresentation,
    required this.inSlideshow,
    required this.currentSlide,
    required this.onCommandSent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Кнопка START презентации
          if (hasPresentation && !inSlideshow) _buildStartButton(),
          
          // Управление во время показа
          if (inSlideshow) _buildSlideshowControls(),
          
          const SizedBox(height: 30),
          
          // Дополнительные кнопки управления
          _buildAdditionalControls(),
        ],
      ),
    );
  }

  /// Строит кнопку запуска презентации
  Widget _buildStartButton() {
    return Column(
      children: [
        IconButton(
          onPressed: () => onCommandSent('start'),
          icon: const Icon(Icons.play_arrow, size: 60),
          style: IconButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(20),
          ),
        ),
        const Text('Start Presentation'),
        const SizedBox(height: 20),
      ],
    );
  }

  /// Строит элементы управления во время показа
  Widget _buildSlideshowControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Кнопка "Назад"
        _buildNavigationButton(
          icon: Icons.arrow_back_ios,
          label: 'Previous',
          command: 'left',
        ),
        
        const SizedBox(width: 40),
        
        // Индикатор текущего слайда
        _buildSlideIndicator(),
        
        const SizedBox(width: 40),
        
        // Кнопка "Вперед"
        _buildNavigationButton(
          icon: Icons.arrow_forward_ios,
          label: 'Next',
          command: 'right',
        ),
      ],
    );
  }

  /// Строит кнопку навигации
  Widget _buildNavigationButton({
    required IconData icon,
    required String label,
    required String command,
  }) {
    return Column(
      children: [
        IconButton(
          onPressed: () => onCommandSent(command),
          icon: Icon(icon, size: 50),
          style: IconButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(20),
          ),
        ),
        Text(label),
      ],
    );
  }

  /// Строит индикатор текущего слайда
  Widget _buildSlideIndicator() {
    return Container(
      width: 80,
      height: 80,
      decoration: const BoxDecoration(
        color: Colors.blue,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$currentSlide',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// Строит дополнительные кнопки управления
  Widget _buildAdditionalControls() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        // Кнопки, доступные только во время показа
        if (inSlideshow) ...[
          _buildControlButton(
            icon: Icon(Icons.square, color: Colors.black),
            label: 'Black',
            command: 'black',
            backgroundColor: Colors.grey[300]!,
          ),
          _buildControlButton(
            icon: const Icon(Icons.stop),
            label: 'Stop',
            command: 'stop',
            backgroundColor: Colors.red,
            textColor: Colors.white,
          ),
          _buildControlButton(
            icon: Icon(Icons.square, color: Colors.white),
            label: 'White',
            command: 'white',
            backgroundColor: Colors.grey[600]!,
            textColor: Colors.white,
          ),
        ],
      ],
    );
  }

  /// Строит стандартную кнопку управления
  Widget _buildControlButton({
    required Widget icon,
    required String label,
    required String command,
    Color backgroundColor = Colors.blue,
    Color textColor = Colors.white,
  }) {
    return ElevatedButton.icon(
      onPressed: () => onCommandSent(command),
      icon: icon,
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
      ),
    );
  }
}