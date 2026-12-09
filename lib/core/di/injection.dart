import 'package:bug_box/featues/auth/data/firebase_auth_repository.dart';
import 'package:bug_box/featues/auth/domain/auth_repository.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_bloc.dart';
import 'package:bug_box/featues/export/data/biometric_service.dart';
import 'package:bug_box/featues/export/data/download_service.dart';
import 'package:bug_box/featues/export/data/export_services.dart';
import 'package:bug_box/featues/export/presentation/bloc/export_bloc.dart';
import 'package:bug_box/featues/feedback/data/database_service.dart';
import 'package:bug_box/featues/feedback/data/feedback_device_info.dart';
import 'package:bug_box/featues/feedback/data/feedback_imp_repository.dart';
import 'package:bug_box/featues/feedback/data/local/app_database.dart';
import 'package:bug_box/featues/feedback/data/media_storage_service.dart';
import 'package:bug_box/featues/feedback/domain/feedback_repository.dart';
import 'package:bug_box/featues/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;
void setupDependencies() {
  // auth
  sl.registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository());
  sl.registerFactory(() => AuthBloc(sl<AuthRepository>()));

  // database
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton(() => DatabaseService(sl<AppDatabase>()));
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(sl<DatabaseService>()),
  );

  // helpers
  sl.registerLazySingleton(() => DeviceInfoService());
  sl.registerLazySingleton(() => MediaStorageService());

  // feedback bloc
  sl.registerFactory(
    () => FeedbackBloc(
      sl<FeedbackRepository>(),
      sl<AuthRepository>(),
      sl<DeviceInfoService>(),
      sl<MediaStorageService>(),
    ),
  );
  //export
  sl.registerLazySingleton(() => BiometricService());
  sl.registerLazySingleton(() => DownloadsService());
  sl.registerLazySingleton(
    () => ExportService(sl<FeedbackRepository>(), sl<DownloadsService>()),
  );
  sl.registerFactory(
    () => ExportBloc(sl<BiometricService>(), sl<ExportService>()),
  );
}
