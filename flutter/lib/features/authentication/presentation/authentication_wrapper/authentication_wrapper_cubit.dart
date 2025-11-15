import 'dart:async';
import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/features/authentication/domain/entities/authentication_status.dart';
import 'package:taletime/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper_event.dart';
import 'package:taletime/features/authentication/presentation/authentication_wrapper/authentication_wrapper_state.dart';

class AuthenticationWrapperCubit extends Cubit<AuthenticationWrapperState>
    with BlocPresentationMixin<AuthenticationWrapperState, AuthenticationWrapperEvent> {
  AuthenticationWrapperCubit({
    required AuthenticationRepository authenticationRepository,
  })  : _authenticationRepository = authenticationRepository,
        super(const AuthenticationWrapperState()) {
    _initialize();
  }

  final AuthenticationRepository _authenticationRepository;


  Future<void> _initialize() async {
    log('Initializing AuthenticationWrapperCubit');

  }
}