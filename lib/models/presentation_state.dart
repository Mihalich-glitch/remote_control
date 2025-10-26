import 'package:flutter/material.dart';

/// Модель состояния презентации
class PresentationState {
  final bool isConnected;
  final String connectionStatus;
  final String lastResponse;
  final int currentSlide;
  final int totalSlides;
  final bool hasPresentation;
  final bool inSlideshow;

  const PresentationState({
    this.isConnected = false,
    this.connectionStatus = 'Disconnected',
    this.lastResponse = '',
    this.currentSlide = 1,
    this.totalSlides = 1,
    this.hasPresentation = false,
    this.inSlideshow = false,
  });

  /// Создает копию с обновленными полями
  PresentationState copyWith({
    bool? isConnected,
    String? connectionStatus,
    String? lastResponse,
    int? currentSlide,
    int? totalSlides,
    bool? hasPresentation,
    bool? inSlideshow,
  }) {
    return PresentationState(
      isConnected: isConnected ?? this.isConnected,
      connectionStatus: connectionStatus ?? this.connectionStatus,
      lastResponse: lastResponse ?? this.lastResponse,
      currentSlide: currentSlide ?? this.currentSlide,
      totalSlides: totalSlides ?? this.totalSlides,
      hasPresentation: hasPresentation ?? this.hasPresentation,
      inSlideshow: inSlideshow ?? this.inSlideshow,
    );
  }

  /// Проверяет валидность текущего слайда
  //int get safeCurrentSlide => currentSlide.clamp(1, totalSlides);

  /// Получает цвет статуса для отображения
  Color get statusColor {
    if (!isConnected) return Colors.red;
    if (!hasPresentation) return Colors.orange; 
    if (inSlideshow) return Colors.green;
    return Colors.blue;
  }

  /// Получает текстовое описание статуса
  String get statusText {
    if (!isConnected) return 'Disconnected';
    if (!hasPresentation) return 'No PowerPoint';
    if (inSlideshow) return 'Presentation Running';
    return 'PowerPoint Ready';
  }
}