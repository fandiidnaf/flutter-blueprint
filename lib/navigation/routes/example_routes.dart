import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/di/service_locator.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:flutter_blueprint/features/example/presentation/pages/example_page.dart';
import 'package:flutter_blueprint/navigation/config/app_page_transitions.dart';
import 'package:flutter_blueprint/navigation/config/app_route.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class ExampleRoutes {
  static const AppRoute example = AppRoute(
    name: 'example',
    path: '/example',
  );

  static void goExample(BuildContext context) => context.goRoute(example);

  static Future<void> pushExample(BuildContext context) =>
      context.pushRoute<void>(example);
}

final List<RouteBase> exampleRoutes = <RouteBase>[
  GoRoute(
    name: ExampleRoutes.example.name,
    path: ExampleRoutes.example.path,
    pageBuilder: (context, state) => AppPageTransitions.fadeThrough(
      key: state.pageKey,
      name: state.name,
      child: BlocProvider<ExampleCubit>(
        create: (_) => sl<ExampleCubit>(),
        child: const ExamplePage(),
      ),
    ),
  ),
];
