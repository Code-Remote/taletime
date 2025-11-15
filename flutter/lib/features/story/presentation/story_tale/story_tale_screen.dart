import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:taletime/core/di/bloc_factory.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/features/story/presentation/story_tale/story_tale_cubit.dart';

class StoryTaleScreen extends StatelessWidget {
  const StoryTaleScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<StoryTaleCubit>(
        create: (_) => context.read<BlocFactory>().get<StoryTaleCubit>(),
        child: const _StoryTaleScreen(),
      );
}

class _StoryTaleScreen extends StatelessWidget {
  const _StoryTaleScreen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<StoryTaleCubit, StoryTaleEvent>(
      listener: _handleEvent,
      child: BlocBuilder<StoryTaleCubit, StoryTaleState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('StoryTale'),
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
                        onPressed: () => context.read<StoryTaleCubit>().handleLoadStory('demo-story-id'),
                        child: const Text('Load Story'),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'TODO: Implement your StoryTale screen UI',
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

  void _handleEvent(BuildContext context, StoryTaleEvent event) {
    switch (event) {
      case StoryTaleErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
      case StoryTaleSavedSuccessfully():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved successfully')),
        );
    }
  }
}