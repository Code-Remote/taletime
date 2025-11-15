import 'package:taletime/core/exceptions/app_exception.dart';
import 'package:taletime/core/utils/result.dart';
import 'package:taletime/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:taletime/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Implementation of OnboardingRepository.
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl({required this.localDataSource});

  final OnboardingLocalDataSource localDataSource;

  @override
  Future<Result<void, AppException>> saveHasSeenOnboarding() async => localDataSource.saveHasSeenOnboarding();

  @override
  Future<Result<void, AppException>> resetOnboarding() async => localDataSource.clearOnboardingData();

  @override
  Future<Result<bool, AppException>> hasSeenOnboarding() => localDataSource.getHasSeenOnboarding();
}
