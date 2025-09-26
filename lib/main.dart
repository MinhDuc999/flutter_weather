import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:weather/cubit/weather/weather_cubit.dart';
import 'package:weather/repositories/weather_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'UI/weather_page.dart';
import 'cubit/theme/theme_cubit.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: await getTemporaryDirectory(),
  );
  await HydratedBloc.storage.clear();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(
          create: (_) => WeatherRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => ThemeCubit()),
          BlocProvider(create: (context) => WeatherCubit(context.read<WeatherRepository>()))
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, state) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                appBarTheme: const AppBarTheme(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                ),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: state.color,
                ),
              ),
              home: const WeatherPage(),
            );
          },
        ),
      ),
    );
  }
}