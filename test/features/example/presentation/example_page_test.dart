import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blueprint/core/widgets/feedback/app_toast.dart';
import 'package:flutter_blueprint/features/example/data/datasource/example_remote_datasource.dart';
import 'package:flutter_blueprint/features/example/data/repository/example_repository_impl.dart';
import 'package:flutter_blueprint/features/example/presentation/cubit/example_cubit.dart';
import 'package:flutter_blueprint/features/example/presentation/pages/example_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets(
    'ExamplePage handles schema drift (DATA_FORMAT), retry, SnackBar, and passes a11y',
    (tester) async {
      final cubit = ExampleCubit(
        repository: const ExampleRepositoryImpl(
          remoteDataSource: ExampleRemoteDataSourceImpl(),
        ),
      );
      addTearDown(cubit.close);

      await pumpTestApp(
        tester,
        BlocProvider<ExampleCubit>.value(
          value: cubit,
          child: const ExamplePage(),
        ),
      );

      expect(find.text('Architecture Demo'), findsOneWidget);

      await tester.tap(find.text('Simulate Schema Drift'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Server data format could not be read'),
        findsOneWidget,
      );
      expect(find.text('Code: DATA_FORMAT'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Starter Workspace Kit'), findsOneWidget);

      await tester.tap(find.text('Test Error SnackBar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('server is currently busy'), findsOneWidget);

      await expectAccessibilityGuidelines(tester, checkContrast: true);
      AppToast.dismissAll(delayForAnimation: false);
      await tester.pumpAndSettle();
    },
  );
}
