import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/services/auth_service.dart';
import '../../data/services/chapter_service.dart';
import '../../data/services/story_service.dart';
import '../../data/services/user_service.dart';
import '../network/api_client.dart';
import '../storage/token_storage.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies({
  required void Function() onForceLogout,
}) async {
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);

  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  getIt.registerSingleton<TokenStorage>(TokenStorage(secureStorage));

  getIt.registerSingleton<ApiClient>(
    ApiClient.create(
      tokenStorage: getIt<TokenStorage>(),
      onForceLogout: onForceLogout,
    ),
  );

  getIt.registerSingleton<AuthService>(AuthService(getIt<ApiClient>()));
  getIt.registerSingleton<UserService>(UserService(getIt<ApiClient>()));
  getIt.registerSingleton<StoryService>(StoryService(getIt<ApiClient>()));
  getIt.registerSingleton<ChapterService>(ChapterService(getIt<ApiClient>()));
}
