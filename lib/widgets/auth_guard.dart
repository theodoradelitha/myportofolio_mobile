import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_page.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// The login screen currently open on each navigator, if any. An Expando
/// attaches the value to the navigator itself, so it goes away with it.
final Expando<Future<bool>> _pendingLogins = Expando('pendingLogin');

/// Makes sure the user is logged in before a protected action.
///
/// Returns true right away when there is already a token. Otherwise opens
/// [LoginPage] and returns whether the user logged in there. If a login
/// screen is already open (for example after a double tap), the same result
/// is shared instead of stacking a second one.
///
/// Call it while [context] is still mounted, before any other `await`.
Future<bool> ensureLoggedIn(BuildContext context) {
  if (context.read<AuthState>().isLoggedIn) return Future.value(true);

  final navigator = Navigator.of(context);
  final pending = _pendingLogins[navigator];
  if (pending != null) return pending;

  final login = navigator
      .push<bool>(MaterialPageRoute(builder: (_) => const LoginPage()))
      .then((loggedIn) => loggedIn ?? false)
      .whenComplete(() => _pendingLogins[navigator] = null);
  _pendingLogins[navigator] = login;
  return login;
}

/// Runs an authenticated API call with the stored token, handling login and
/// auth errors the same way for every protected action.
///
/// - Asks the user to log in first when there is no token.
/// - On 401 the server no longer accepts the token (for example it was
///   deleted in Django Admin, or the user logged out on another device). The
///   session is cleared, the user is asked to log in again, and [action] is
///   retried once with the new token.
/// - On 403 [forbiddenMessage] is shown; other failures show the
///   [ApiException]'s user-facing message.
///
/// Returns the result of [action], or null when the user cancelled login or
/// the request failed (the error has already been shown in a SnackBar).
Future<T?> runAuthenticated<T>(
  BuildContext context,
  Future<T> Function(String token) action, {
  required String forbiddenMessage,
}) async {
  final auth = context.read<AuthState>();
  final messenger = ScaffoldMessenger.of(context);

  void showMessage(String message) {
    if (!messenger.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  for (var attempt = 1; attempt <= 2; attempt++) {
    if (!context.mounted || !await ensureLoggedIn(context)) return null;
    final token = auth.token;
    if (token == null) return null;

    try {
      return await action(token);
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        auth.clearSession();
        if (attempt == 1) {
          showMessage('Your session has expired. Please log in again.');
          continue;
        }
      }
      showMessage(error.statusCode == 403 ? forbiddenMessage : error.message);
      return null;
    }
  }
  return null;
}
