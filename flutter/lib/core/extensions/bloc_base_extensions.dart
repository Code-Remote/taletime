import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Extension methods for BlocBase to provide safe state emission capabilities.
///
/// This extension adds the `safeEmit` method to all Bloc and Cubit instances,
/// which prevents state emissions after the bloc/cubit has been closed/disposed.
/// This is a critical safety feature to prevent common runtime errors that occur
/// when async operations try to emit states after the UI has been disposed.
///
/// Key features:
/// - Provides a drop-in replacement for the standard `emit()` method
/// - Automatically checks if the bloc/cubit is closed before emitting
/// - Prevents `StateError: Cannot emit new states after calling close` exceptions
/// - Essential for async operations that might complete after widget disposal
///
/// Usage:
/// ```dart
/// class MyCubit extends Cubit<MyState>/ {
///   void loadData() async {
///     final data = await repository.fetchData();
///     safeEmit(MyState.loaded(data)); // Safe to call even if cubit is closed
///   }
/// }
/// ```
///
/// This is part of the infrastructure layer's state management safety measures
/// and should be used throughout the application instead of direct `emit()` calls.
extension BlocBaseExtensions<T> on BlocBase<T> {
  void safeEmit(T state) {
    if (!isClosed) {
      // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member, ban-name, this extension is the replacement of emit, so it has to use it.
      emit(state);
    }
  }
}

extension BlocPresentationExtensions<S, P> on BlocPresentationMixin<S, P> {
  void safeEmitPresentation(P event) {
    if (!isClosed) {
      // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member, ban-name, this extension is the replacement of emit, so it has to use it.
      emitPresentation(event);
    }
  }
}
