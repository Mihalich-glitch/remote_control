import 'package:flutter/material.dart';

/// Виджет для навигации по слайдам презентации
class SlideNavigatorWidget extends StatelessWidget {
  final int currentSlide;
  final int totalSlides;
  final ValueChanged<int> onSlideChanged;
  final ValueChanged<int> onTotalSlidesChanged;

  const SlideNavigatorWidget( {
    super.key,
    required this.currentSlide,
    required this.totalSlides,
    required this.onSlideChanged,
    required this.onTotalSlidesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          // Заголовок навигатора
          Text(
            'Slide Navigator',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          
          // Слайдер для выбора слайда
          _buildSlideSlider(),
          const SizedBox(height: 10),
          
          // Настройка общего количества слайдов
          _buildTotalSlidesControl(),
          const SizedBox(height: 10),
          
          // Быстрые кнопки навигации
          _buildQuickNavigationButtons(),
        ],
      ),
    );
  }

  /// Строит слайдер для выбора слайда
  Widget _buildSlideSlider() {
    final safeValue = currentSlide.clamp(1, totalSlides).toDouble();
    
    return Row(
      children: [
        Text('1'),
        Expanded(
          child: Slider(
            value: safeValue,
            min: 1,
            max: totalSlides.toDouble(),
            divisions: totalSlides - 1,
            label: 'Slide $currentSlide',
            onChanged: (value) {
              onSlideChanged(value.round());
            },
            onChangeEnd: (value) {
              onSlideChanged(value.round());
            },
          ),
        ),
        Text('$totalSlides'),
      ],
    );
  }

  /// Строит контрол для настройки общего количества слайдов
  Widget _buildTotalSlidesControl() {
    final controller = TextEditingController(text: totalSlides.toString());
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Total slides:'),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                isDense: true,
              ),
              onSubmitted: (value) {
                final count = int.tryParse(value);
                if (count != null && count > 0) {
                  onTotalSlidesChanged(count);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Строит кнопки быстрой навигации
  Widget _buildQuickNavigationButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Первый слайд
        ElevatedButton.icon(
          onPressed: () => onSlideChanged(1),
          icon: const Icon(Icons.first_page),
          label: const Text('First'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[50],
            foregroundColor: Colors.blue,
          ),
        ),
        
        // Средний слайд
        ElevatedButton.icon(
          onPressed: () => onSlideChanged((totalSlides / 2).round()),
          icon: const Icon(Icons.center_focus_strong),
          label: const Text('Middle'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[50],
            foregroundColor: Colors.blue,
          ),
        ),
        
        // Последний слайд
        ElevatedButton.icon(
          onPressed: () => onSlideChanged(totalSlides),
          icon: const Icon(Icons.last_page),
          label: const Text('Last'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[50],
            foregroundColor: Colors.blue,
          ),
        ),
      ],
    );
  }
}