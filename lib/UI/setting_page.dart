import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/weather/weather_cubit.dart';
import '../cubit/weather/weather_state.dart';



class SettingsPage extends StatelessWidget {
  const SettingsPage._();

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (_) => const SettingsPage._(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings',),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: BlocBuilder<WeatherCubit, WeatherState>(
        buildWhen: (previous, current) =>
        previous.temperatureUnits != current.temperatureUnits,
        builder: (context, state) {
          return ListView(
            children: [
              ListTile(
                title: const Text('Temperature Units'),
                isThreeLine: true,
                subtitle: const Text(
                  'Use metric measurements for temperature units.',
                ),
                trailing: Switch(
                  value: state.temperatureUnits.isCelsius,
                  onChanged: (_) {
                    print('Switch toggled. Current state: ${state.temperatureUnits}');
                    context.read<WeatherCubit>().toggleUnits();
          }
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}