class ApiConstants {
  static const String baseUrl = 'https://jsteam.site/api/v1';

  static const String signIn = '/auth/sign-in';
  static const String signUp = '/auth/sign-up';
  static const String checkLoginId = '/auth/check/login-id';
  static const String checkNickname = '/auth/check/nickname';
  static const String checkEmail = '/auth/check/email';
  static const String tokenRefresh = '/auth/token/refresh';
  static const String emailSend = '/auth/email/send';
  static const String emailVerify = '/auth/email/verify';
  static const String signOut = '/auth/sign-out';
  static const String withdraw = '/auth/withdraw';

  static const String myProfile = '/users/me';
  static const String changePassword = '/users/me/password';
  static const String profileImage = '/users/me/profile-image';

  static const String myStories = '/stories/me';
  static const String stories = '/stories';

  static String story(int id) => '/stories/$id';
  static String storyCharacter(int id) => '/stories/$id/character';
  static String storyThumbnail(int id) => '/stories/$id/thumbnail';
  static String chapters(int storyId) => '/stories/$storyId/chapters';
  static String chapter(int storyId, int chapterId) =>
      '/stories/$storyId/chapters/$chapterId';
  static String generateChapter(int storyId) =>
      '/stories/$storyId/chapters/generate';
  static String finishStory(int storyId) =>
      '/stories/$storyId/chapters/finish';
}
