part of 'select_country_cubit.dart';

sealed class SelectCountryEvent {
  const SelectCountryEvent();
}

class CountrySavedSuccessfully extends SelectCountryEvent {}
