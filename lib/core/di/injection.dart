import 'package:bug_box/featues/auth/data/firebase_auth_repository.dart';
import 'package:bug_box/featues/auth/domain/auth_repository.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_bloc.dart';
import 'package:bug_box/featues/feedback/data/database_service.dart';
import 'package:bug_box/featues/feedback/data/feedback_device_info.dart';
import 'package:bug_box/featues/feedback/data/feedback_imp_repository.dart';
import 'package:bug_box/featues/feedback/data/local/app_database.dart';
import 'package:bug_box/featues/feedback/domain/feedback_repository.dart';
import 'package:bug_box/featues/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton<AuthRepository>(() => FirebaseAuthRepository());
  sl.registerFactory(() => AuthBloc(sl<AuthRepository>()));
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
  sl.registerLazySingleton(() => DatabaseService(sl<AppDatabase>()));
  sl.registerLazySingleton<FeedbackRepository>(
    () => FeedbackRepositoryImpl(sl<DatabaseService>()),
  );
  sl.registerLazySingleton(() => DeviceInfoService());
  sl.registerFactory(
    () => FeedbackBloc(
      sl<FeedbackRepository>(),
      sl<AuthRepository>(),
      sl<DeviceInfoService>(),
    ),
  );
}
