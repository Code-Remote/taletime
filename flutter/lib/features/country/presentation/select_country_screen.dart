import 'package:bloc_presentation/bloc_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:taletime/core/di/di.dart';
import 'package:taletime/core/presentation/extensions/app_exception_extensions.dart';
import 'package:taletime/core/presentation/theme/theme.dart';
import 'package:taletime/features/country/presentation/select_country_cubit.dart';
import 'package:taletime/features/country/presentation/select_country_item.dart';
import 'package:taletime/routing/app_routes.dart';

class SelectCountryScreen extends StatelessWidget {
  const SelectCountryScreen({super.key, this.isInitial = false});

  final bool isInitial;

  @override
  Widget build(BuildContext context) => BlocProvider<SelectCountryCubit>(
    create: (_) => context.read<BlocFactory>().get<SelectCountryCubit>(),
    child: _SelectCountryScreen(isInitial: isInitial),
  );
}

class _SelectCountryScreen extends StatelessWidget {
  _SelectCountryScreen({required this.isInitial});

  final bool isInitial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocPresentationListener<SelectCountryCubit, SelectCountryEvent>(
        listener: _handleEvent,
        child: BlocBuilder<SelectCountryCubit, SelectCountryState>(
          builder: (context, state) {
            if (state.isLoading && state.availableCountries.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.hasError && state.availableCountries.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(_getErrorMessage(state), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      child: Text('country.retry'),
                      onPressed: () => context.read<SelectCountryCubit>().reloadCountries(),
                    ),
                  ],
                ),
              );
            }

            return Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('country.description'),
                const SizedBox(height: 16),
                _buildCountryList(context, state),
                const SizedBox(height: 16),
                Text('country.change'),
              ],
            );
          },
        ),
      ),
      bottomSheet: BlocBuilder<SelectCountryCubit, SelectCountryState>(
        builder: (context, state) {
          return Container(
            color: Colors.white,
            padding: EdgeInsets.only(left: 32, right: 32, bottom: 32 + MediaQuery.of(context).padding.bottom),
            child: ElevatedButton(
              onPressed: state.selectedCountry != null && !state.isLoading
                  ? context.read<SelectCountryCubit>().handleNextTap
                  : null,
              child: Text(isInitial ? 'country.next' : 'country.save'),
            ),
          );
        },
      ),
    );
  }

  void _handleEvent(BuildContext context, SelectCountryEvent event) {
    if (event is CountrySavedSuccessfully) {
      if (isInitial) {
        context.pushNamed(AppRoutes.onboarding);
      } else {
        context.pop();
      }
    }
  }

  Widget _buildCountryList(BuildContext context, SelectCountryState state) {
    if (state.availableCountries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: state.availableCountries
          .map(
            (country) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CountryRowItem(
                country: country,
                isSelected: country == state.selectedCountry,
                onTap: context.read<SelectCountryCubit>().selectCountry,
              ),
            ),
          )
          .toList(),
    );
  }

  String _getErrorMessage(SelectCountryState state) {
    if (state.exception != null) {
      return state.exception!.getErrorMessage();
    }
    return 'country.error.generic';
  }
}
