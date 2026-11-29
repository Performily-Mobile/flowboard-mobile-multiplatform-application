import 'package:flowboard/core/di/injection.dart';
import 'package:flowboard/core/navigation/feature_route_registry.dart';
import 'package:flowboard/core/network/api_client.dart';
import 'package:flowboard/features/wellbeing/application/usecase/create_office_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/define_threshold_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_inventory_devices_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_office_status_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_offices_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_reading_history_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/get_thresholds_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/link_device_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/unlink_device_use_case.dart';
import 'package:flowboard/features/wellbeing/application/usecase/validate_threshold_ranges_use_case.dart';
import 'package:flowboard/features/wellbeing/domain/repository/device_repository.dart';
import 'package:flowboard/features/wellbeing/domain/repository/office_repository.dart';
import 'package:flowboard/features/wellbeing/domain/repository/reading_repository.dart';
import 'package:flowboard/features/wellbeing/domain/repository/threshold_repository.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/device_service.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/office_service.dart';
import 'package:flowboard/features/wellbeing/infrastructure/repository/device_repository_impl.dart';
import 'package:flowboard/features/wellbeing/infrastructure/repository/office_repository_impl.dart';
import 'package:flowboard/features/wellbeing/infrastructure/repository/reading_repository_impl.dart';
import 'package:flowboard/features/wellbeing/infrastructure/repository/threshold_repository_impl.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/navigation/wellbeing_navigation.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/new_office_view_model.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/office_detail_view_model.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/offices_view_model.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/reading_history_view_model.dart';
import 'package:flowboard/features/wellbeing/presentation/viewmodel/thresholds_view_model.dart';

/// Registers the dependencies of the Wellbeing bounded context and its routes.
///
/// Services, repositories and use cases are singletons; view models are created for each screen.
void setupWellbeingDependencies() {
  getIt
    ..registerLazySingleton<OfficeService>(() => OfficeService(client: getIt<ApiClient>()))
    ..registerLazySingleton<DeviceService>(() => DeviceService(client: getIt<ApiClient>()))
    ..registerLazySingleton<OfficeRepository>(() => OfficeRepositoryImpl(service: getIt<OfficeService>()))
    ..registerLazySingleton<DeviceRepository>(() => DeviceRepositoryImpl(
          deviceService: getIt<DeviceService>(),
          officeService: getIt<OfficeService>(),
        ))
    ..registerLazySingleton<ThresholdRepository>(() => ThresholdRepositoryImpl(service: getIt<OfficeService>()))
    ..registerLazySingleton<ReadingRepository>(() => ReadingRepositoryImpl(service: getIt<OfficeService>()))
    ..registerLazySingleton<GetOfficesUseCase>(() => GetOfficesUseCase(repository: getIt<OfficeRepository>()))
    ..registerLazySingleton<GetOfficeStatusUseCase>(
        () => GetOfficeStatusUseCase(repository: getIt<OfficeRepository>()))
    ..registerLazySingleton<CreateOfficeUseCase>(() => CreateOfficeUseCase(repository: getIt<OfficeRepository>()))
    ..registerLazySingleton<GetInventoryDevicesUseCase>(
        () => GetInventoryDevicesUseCase(repository: getIt<DeviceRepository>()))
    ..registerLazySingleton<LinkDeviceUseCase>(() => LinkDeviceUseCase(repository: getIt<DeviceRepository>()))
    ..registerLazySingleton<UnlinkDeviceUseCase>(() => UnlinkDeviceUseCase(repository: getIt<DeviceRepository>()))
    ..registerLazySingleton<GetThresholdsUseCase>(
        () => GetThresholdsUseCase(repository: getIt<ThresholdRepository>()))
    ..registerLazySingleton<ValidateThresholdRangesUseCase>(() => const ValidateThresholdRangesUseCase())
    ..registerLazySingleton<DefineThresholdUseCase>(() => DefineThresholdUseCase(
          repository: getIt<ThresholdRepository>(),
          validateRanges: getIt<ValidateThresholdRangesUseCase>(),
        ))
    ..registerLazySingleton<GetReadingHistoryUseCase>(
        () => GetReadingHistoryUseCase(repository: getIt<ReadingRepository>()))
    ..registerFactory<OfficesViewModel>(() => OfficesViewModel(getOffices: getIt<GetOfficesUseCase>()))
    ..registerFactory<NewOfficeViewModel>(() => NewOfficeViewModel(createOffice: getIt<CreateOfficeUseCase>()))
    ..registerFactory<OfficeDetailViewModel>(() => OfficeDetailViewModel(
          getOfficeStatus: getIt<GetOfficeStatusUseCase>(),
          getInventoryDevices: getIt<GetInventoryDevicesUseCase>(),
          linkDevice: getIt<LinkDeviceUseCase>(),
          unlinkDevice: getIt<UnlinkDeviceUseCase>(),
        ))
    ..registerFactory<ThresholdsViewModel>(() => ThresholdsViewModel(
          getThresholds: getIt<GetThresholdsUseCase>(),
          defineThreshold: getIt<DefineThresholdUseCase>(),
          validateRanges: getIt<ValidateThresholdRangesUseCase>(),
        ))
    ..registerFactory<ReadingHistoryViewModel>(
        () => ReadingHistoryViewModel(getReadingHistory: getIt<GetReadingHistoryUseCase>()));

  getIt<FeatureRouteRegistry>().register(WellbeingNavigation.pageFor);
}
