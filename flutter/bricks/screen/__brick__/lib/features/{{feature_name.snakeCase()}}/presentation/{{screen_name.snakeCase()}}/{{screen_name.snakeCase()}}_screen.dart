import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:{{package_name.snakeCase()}}/core/di/bloc_factory.dart';
import 'package:{{package_name.snakeCase()}}/core/presentation/extensions/app_exception_extensions.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/{{screen_name.snakeCase()}}/{{screen_name.snakeCase()}}_cubit.dart';

class {{screen_name.pascalCase()}}Screen extends StatelessWidget {
  const {{screen_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<{{screen_name.pascalCase()}}Cubit>(
        create: (_) => context.read<BlocFactory>().get<{{screen_name.pascalCase()}}Cubit>(),
        child: const _{{screen_name.pascalCase()}}Screen(),
      );
}

class _{{screen_name.pascalCase()}}Screen extends StatelessWidget {
  const _{{screen_name.pascalCase()}}Screen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<{{screen_name.pascalCase()}}Cubit, {{screen_name.pascalCase()}}Event>(
      listener: _handleEvent,
      child: BlocBuilder<{{screen_name.pascalCase()}}Cubit, {{screen_name.pascalCase()}}State>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('{{screen_name.pascalCase()}}'),
            ),
            body: Center(
              child: state.isLoading
                ? const CircularProgressIndicator()
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (state.{{feature_name.camelCase()}} != null)
                        Text('{{feature_name.pascalCase()}} loaded: ${state.{{feature_name.camelCase()}}}'),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => context.read<{{screen_name.pascalCase()}}Cubit>().handle{{screen_name.pascalCase()}}Tap(),
                        child: const Text('Load {{feature_name.pascalCase()}}'),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'TODO: Implement your {{screen_name.pascalCase()}} screen UI',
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

  void _handleEvent(BuildContext context, {{screen_name.pascalCase()}}Event event) {
    switch (event) {
      case {{screen_name.pascalCase()}}ErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
      case {{screen_name.pascalCase()}}SavedSuccessfully():
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved successfully')),
        );
    }
  }
}