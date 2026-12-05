import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/city.dart';
import '../providers/selected_city_provider.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCity = ref.watch(selectedCityProvider);
    final weatherAsync = ref.watch(weatherProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weatherProvider),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final city in cities)
                  ChoiceChip(
                    label: Text(city.name),
                    selected: city.name == selectedCity.name,
                    onSelected: (_) => ref
                        .read(selectedCityProvider.notifier)
                        .selectCity(city),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              selectedCity.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: weatherAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stack) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _friendlyMessage(error),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(weatherProvider),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                  data: (weather) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_iconFor(weather.temperature), size: 72),
                      const SizedBox(height: 12),
                      Text(
                        '${weather.temperature.toStringAsFixed(1)} °C',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 8),
                      Text('Wind: ${weather.windSpeed.toStringAsFixed(1)} km/h'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(double temperature) {
  if (temperature >= 30) return Icons.wb_sunny;
  if (temperature >= 18) return Icons.wb_cloudy;
  return Icons.ac_unit;
}

String _friendlyMessage(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionError:
        return 'No internet connection. Check your network and try again.';
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The server is taking too long. Please try again.';
      default:
        return 'Could not load the weather. Please try again.';
    }
  }
  return 'Something went wrong. Please try again.';
}
