part of 'registration_cubit.dart';

/// Represents the different business events that can occur in the registration feature.
///
/// This sealed class defines business-focused events that trigger navigation
/// or other cross-cutting concerns. These events are emitted as presentation
/// events and handled by the UI layer to trigger appropriate actions.
sealed class RegistrationEvent {}

class RegistrationEventSuccess extends RegistrationEvent {}

class RegistrationEventFailed extends RegistrationEvent {
  RegistrationEventFailed(this.exception);

  final AppException exception;
}
