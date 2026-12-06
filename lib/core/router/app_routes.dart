abstract final class AppRoutes {
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/';
  static const materialDetail = '/materials/:id';
  static const aiSummary = '/materials/:id/summary';
  static const upload = '/upload';
  static const myUploads = '/my-uploads';
  static const downloads = '/downloads';
  static const account = '/account';

  static String materialDetailPath(String id) => '/materials/$id';
  static String aiSummaryPath(String id) => '/materials/$id/summary';
}