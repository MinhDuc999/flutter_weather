import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather/UI/search_page.dart';
import 'package:weather/UI/setting_page.dart';
import '../../repositories/weather_repository.dart';
import '../cubit/theme/theme_cubit.dart';
import '../cubit/weather/weather_cubit.dart';
import '../cubit/weather/weather_state.dart';
import '../widgets/weather_empty.dart';
import '../widgets/weather_error.dart';
import '../widgets/weather_loading.dart';
import '../widgets/weather_populated.dart';


class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return  const WeatherView();
  }
}

class WeatherView extends StatefulWidget {
  const WeatherView({super.key});

  @override
  State<WeatherView> createState() => _WeatherViewState();
}

class _WeatherViewState extends State<WeatherView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather', style: TextStyle(fontSize: 28),),
        centerTitle: true,
        backgroundColor: Colors.blue,
        actions: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () => Navigator.of(context).push(
                  SettingsPage.route(),
                ),
              ),
              IconButton(
                  icon: const Icon(Icons.search),
                onPressed: () async {
                  final city = await Navigator.of(context).push(SearchPage.route());
                  if (!context.mounted) return;
                  await context.read<WeatherCubit>().fetchWeather(city);
                },
                  )
            ],
          ),
        ],
      ),
      body: Center(
        child: BlocListener<WeatherCubit, WeatherState>(
          listener: (context, state) {
            if (state.status.isSuccess) {
              context.read<ThemeCubit>().updateTheme(state.weather);
            }
          },
          child: BlocBuilder<WeatherCubit, WeatherState>(
            buildWhen: (previous, current) =>
            previous.status != current.status ||
                previous.weather != current.weather ||
                previous.temperatureUnits != current.temperatureUnits,
            builder: (context, state) {
              return switch (state.status) {
                WeatherStatus.initial => const WeatherEmpty(),
                WeatherStatus.loading => const WeatherLoading(),
                WeatherStatus.success => WeatherPopulated(
                  weather: state.weather!,
                  units: state.temperatureUnits,
                  onRefresh: () {
                    return context.read<WeatherCubit>().refreshWeather();
                  },
                ),
                WeatherStatus.failure => const WeatherError(),
              };
            },
          ),
        ),
      ),
    );
  }
}