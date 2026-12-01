import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rise_core_ui/rise_core_ui.dart';
import 'package:rise_l10n/rise_l10n.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth_state.dart';
import 'screens/code_screen.dart';
import 'screens/other_screens.dart';
import 'screens/sign_in_options.dart';
import 'screens/target_screen.dart';

abstract final class RiseRoutes {
  static const loading = '/loading';
  static const signIn = TargetScreen.path;
  static const code = CodeRoute.path;
  static const name = '/name';
  static const noAccess = '/no-access';
  static const update = '/update';
  static const home = '/';
}

/// Where the auth state sends the user; null keeps the current location.
String? riseRedirect(AuthState auth, String location) {
  String? only(String path) => location == path ? null : path;
  return switch (auth) {
    AuthChecking() => only(RiseRoutes.loading),
    UpdateRequired() => only(RiseRoutes.update),
    SignedOut() => location.startsWith(RiseRoutes.signIn) ? null : RiseRoutes.signIn,
    NoAccess() => only(RiseRoutes.noAccess),
    ProfileNeeded() => only(RiseRoutes.name),
    SignedIn() => const {
        RiseRoutes.loading,
        RiseRoutes.signIn,
        RiseRoutes.code,
        RiseRoutes.name,
        RiseRoutes.noAccess,
        RiseRoutes.update,
      }.contains(location)
          ? RiseRoutes.home
          : null,
  };
}

/// The router every Rise app uses: sign-in routes from this package, the app's own
/// home (and later its other routes), redirects from [authControllerProvider].
GoRouter buildRiseRouter(
  Ref ref, {
  required SignInOptions options,
  required WidgetBuilder home,
  List<RouteBase> appRoutes = const [],
}) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: RiseRoutes.loading,
    refreshListenable: refresh,
    redirect: (context, state) => riseRedirect(ref.read(authControllerProvider), state.matchedLocation),
    routes: [
      GoRoute(path: RiseRoutes.loading, builder: (_, _) => const RiseSplash()),
      GoRoute(
        path: RiseRoutes.signIn,
        builder: (_, _) => TargetScreen(options: options),
        routes: [GoRoute(path: 'code', builder: (_, _) => CodeScreen(options: options))],
      ),
      GoRoute(path: RiseRoutes.name, builder: (_, _) => const FirstNameScreen()),
      GoRoute(path: RiseRoutes.noAccess, builder: (_, _) => NoAccessScreen(options: options)),
      GoRoute(
        path: RiseRoutes.update,
        builder: (context, _) {
          final auth = ref.read(authControllerProvider);
          return RiseForcedUpdate(
            minimumVersion: auth is UpdateRequired ? auth.minimumVersion : null,
            onUpdate: () => launchUrl(
              Uri.parse(ref.read(authGatewayProvider).app.storeUrl),
              mode: LaunchMode.externalApplication,
            ),
          );
        },
      ),
      GoRoute(path: RiseRoutes.home, builder: (context, _) => home(context), routes: appRoutes),
    ],
  );
}

/// MaterialApp with the Rise theme, Portuguese first, and the app's router.
class RiseAuthApp extends ConsumerWidget {
  const RiseAuthApp({super.key, required this.title, required this.theme, required this.router, this.locale});

  final String title;
  final ThemeData theme;
  final Provider<GoRouter> router;
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    // The signed-in user's language; Portuguese before sign-in.
    final userLanguage = switch (auth) {
      SignedIn(:final me) || ProfileNeeded(:final me) => me.language.value,
      _ => null,
    };
    return MaterialApp.router(
      title: title,
      theme: theme,
      debugShowCheckedModeBanner: false,
      locale: locale ?? (userLanguage == null ? RiseL10n.defaultLocale : Locale(userLanguage)),
      supportedLocales: RiseL10n.supportedLocales,
      localizationsDelegates: RiseL10n.delegates,
      routerConfig: ref.watch(router),
    );
  }
}
