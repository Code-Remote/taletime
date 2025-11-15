import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/features/story/presentation/story_cubit.dart';

class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<StoryCubit>(
        create: (_) => context.read<BlocFactory>().get<StoryCubit>(),
        child: const _StoryScreen(),
      );
}

class _StoryScreen extends StatelessWidget {
  const _StoryScreen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<StoryCubit, StoryEvent>(
      listener: _handleEvent,
      child: BlocBuilder<StoryCubit, StoryState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Story'),
            ),
            body: Center(
              child: state.isLoading
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (state.story != null)
                        Text('Story loaded: ${state.story}'),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => context.read<StoryCubit>().handleStoryTap(),
                        child: const Text('Load Story'),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'TODO: Implement your Story screen UI',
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

  void _handleEvent(BuildContext context, StoryEvent event) {
    switch (event) {
      case StoryErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
    }
  }
}
