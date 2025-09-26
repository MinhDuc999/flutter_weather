import 'package:flutter/material.dart';

class WeatherLoading extends StatelessWidget {
  const WeatherLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('⛅', style: TextStyle(fontSize: 64)),
        const SizedBox(height: 16),
        Text(
          'Loading Weather',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        const CircularProgressIndicator(),
      ],
    );
  }
}