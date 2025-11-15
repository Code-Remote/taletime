import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/features/character/presentation/character_cubit.dart';

class CharacterScreen extends StatelessWidget {
  const CharacterScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<CharacterCubit>(
        create: (_) => context.read<BlocFactory>().get<CharacterCubit>(),
        child: const _CharacterScreen(),
      );
}

class _CharacterScreen extends StatelessWidget {
  const _CharacterScreen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<CharacterCubit, CharacterEvent>(
      listener: _handleEvent,
      child: BlocBuilder<CharacterCubit, CharacterState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Character'),
            ),
            body: Center(
              child: state.isLoading
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (state.character != null)
                        Text('Character loaded: ${state.character}'),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => context.read<CharacterCubit>().handleCharacterTap(),
                        child: const Text('Load Character'),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'TODO: Implement your Character screen UI',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
            ),
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, CharacterEvent event) {
    switch (event) {
      case CharacterErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
    }
  }
}
