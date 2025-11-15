import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taletime/core/di/di_interface.dart';

/// Factory class that provides controlled access to Bloc/Cubit instances through dependency injection.
///
/// BlocFactory serves as a bridge between the dependency injection system and the Flutter widget
/// tree, ensuring that widgets can only access state management objects (Blocs/Cubits) and not
/// arbitrary dependencies. This maintains proper architectural boundaries and prevents widgets
/// from directly accessing services or repositories.
///
/// Key architectural principles:
/// - Encapsulates the DI container, preventing direct access from widgets
/// - Enforces type safety by only allowing BlocBase types to be retrieved
/// - Supports parameterized factory creation for Blocs/Cubits that need initialization data
/// - Integrates seamlessly with Flutter's BlocProvider pattern
///
/// Usage in widgets:
/// ```dart
/// BlocProvider(
///   create: (context) => context.read<BlocFactory>().get<MyCubit>(),
///   child: MyWidget(),
/// )
/// ```
///
/// With parameters:
/// ```dart
/// BlocProvider(
///   create: (context) => context.read<BlocFactory>().getWithParam<DetailCubit, String>(itemId),
///   child: DetailWidget(),
/// )
/// ```
///
/// This class is a crucial part of the clean architecture implementation, ensuring that:
/// - UI layer only depends on state management layer
/// - Widgets cannot directly access repositories or services
/// - All Bloc/Cubit instances are created through the DI container
/// - Proper scoping and lifecycle management is maintained
/// We scope what our widgets have access to, so the [DI] instance is not directly accessible from
/// a [BuildContext], but this class is instead. It makes sure that only [BlocBase] types can be
/// obtained by our widgets.
class BlocFactory {
  BlocFactory({required DI di}) : _di = di;

  final DI _di;

  // ignore: strict_raw_type, to allow cubits / blocs with no (void) state
  T get<T extends BlocBase>() => _di.get<T>();

  // ignore: strict_raw_type, to allow cubits / blocs with no (void) state
  T getWithParam<T extends BlocBase, P>(P param) => _di.getWithParam<T, P>(param);
}
