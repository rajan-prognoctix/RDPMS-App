import '../../injection_container.dart';
import 'data/datasources/alerts_remote_datasource.dart';
import 'data/datasources/maintenance_remote_datasource.dart';
import 'data/repositories/alerts_repository_impl.dart';
import 'data/repositories/maintenance_repository_impl.dart';
import 'domain/repositories/alerts_repository.dart';
import 'domain/repositories/maintenance_repository.dart';
import 'domain/usecases/alerts_usecases.dart';
import 'domain/usecases/maintenance_usecases.dart';
import 'presentation/bloc/alert_detail_bloc.dart';
import 'presentation/bloc/alert_history_bloc.dart';
import 'presentation/bloc/alert_live_bloc.dart';
import 'presentation/bloc/alert_review_bloc.dart';
import 'presentation/bloc/alert_summary_bloc.dart';
import 'presentation/bloc/maintenance_bloc.dart';
import 'presentation/bloc/repeat_alerts_bloc.dart';

/// Registers the Alerts feature (D01–D09, D11, F02) and Maintenance mode (E01–E03).
void initAlerts() {
  // Data sources
  sl.registerLazySingleton<AlertsRemoteDataSource>(() => AlertsRemoteDataSourceImpl(sl()));
  sl.registerLazySingleton<MaintenanceRemoteDataSource>(() => MaintenanceRemoteDataSourceImpl(sl()));

  // Repositories
  sl.registerLazySingleton<AlertsRepository>(() => AlertsRepositoryImpl(remote: sl()));
  sl.registerLazySingleton<MaintenanceRepository>(() => MaintenanceRepositoryImpl(remote: sl()));

  // Use cases
  sl.registerLazySingleton(() => GetLiveAlerts(sl()));
  sl.registerLazySingleton(() => GetAlertDetail(sl()));
  sl.registerLazySingleton(() => AcknowledgeAlert(sl()));
  sl.registerLazySingleton(() => GiveFeedback(sl()));
  sl.registerLazySingleton(() => GetAlertHistory(sl()));
  sl.registerLazySingleton(() => GetAlertSummary(sl()));
  sl.registerLazySingleton(() => GetReviews(sl()));
  sl.registerLazySingleton(() => GiveVendorRemark(sl()));
  sl.registerLazySingleton(() => GiveReview(sl()));
  sl.registerLazySingleton(() => ChangeFeedback(sl()));
  sl.registerLazySingleton(() => GetNewAlerts(sl()));
  sl.registerLazySingleton(() => GetRepeatAlerts(sl()));
  sl.registerLazySingleton(() => GetActiveMaintenance(sl()));
  sl.registerLazySingleton(() => ActivateMaintenance(sl()));
  sl.registerLazySingleton(() => ClearMaintenance(sl()));

  // Blocs (factory: new instance for each page)
  sl.registerFactory(() => AlertLiveBloc(getLiveAlerts: sl(), acknowledgeAlert: sl(), giveFeedback: sl(), getNewAlerts: sl()));
  sl.registerFactory(() => AlertDetailBloc(getAlertDetail: sl(), giveFeedback: sl(), changeFeedback: sl()));
  sl.registerFactory(() => AlertHistoryBloc(getAlertHistory: sl()));
  sl.registerFactory(() => AlertSummaryBloc(getAlertSummary: sl()));
  sl.registerFactory(() => AlertReviewBloc(getReviews: sl(), giveVendorRemark: sl(), giveReview: sl()));
  sl.registerFactory(() => RepeatAlertsBloc(getRepeatAlerts: sl()));
  sl.registerFactory(() => MaintenanceBloc(
        getActiveMaintenance: sl(),
        activateMaintenance: sl(),
        clearMaintenance: sl(),
      ));
}
