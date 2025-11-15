import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:{{package_name.snakeCase()}}/core/di/bloc_factory.dart';
import 'package:{{package_name.snakeCase()}}/core/presentation/extensions/app_exception_extensions.dart';
import 'package:{{package_name.snakeCase()}}/features/{{feature_name.snakeCase()}}/presentation/{{feature_name.snakeCase()}}_cubit.dart';

class {{feature_name.pascalCase()}}Screen extends StatelessWidget {
  const {{feature_name.pascalCase()}}Screen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<{{feature_name.pascalCase()}}Cubit>(
        create: (_) => context.read<BlocFactory>().get<{{feature_name.pascalCase()}}Cubit>(),
        child: const _{{feature_name.pascalCase()}}Screen(),
      );
}

class _{{feature_name.pascalCase()}}Screen extends StatelessWidget {
  const _{{feature_name.pascalCase()}}Screen();

  @override
  Widget build(BuildContext context) {
    return BlocPresentationListener<{{feature_name.pascalCase()}}Cubit, {{feature_name.pascalCase()}}Event>(
      listener: _handleEvent,
      child: BlocBuilder<{{feature_name.pascalCase()}}Cubit, {{feature_name.pascalCase()}}State>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('{{feature_name.pascalCase()}}'),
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
                        onPressed: () => context.read<{{feature_name.pascalCase()}}Cubit>().handle{{feature_name.pascalCase()}}Tap(),
                        child: const Text('Load {{feature_name.pascalCase()}}'),
                      ),
                      const SizedBox(height: 40),
                      const Text(
                        'TODO: Implement your {{feature_name.pascalCase()}} screen UI',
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

  void _handleEvent(BuildContext context, {{feature_name.pascalCase()}}Event event) {
    switch (event) {
      case {{feature_name.pascalCase()}}ErrorEvent(:final exception):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(exception.getErrorMessage())),
        );
    }
  }
}
