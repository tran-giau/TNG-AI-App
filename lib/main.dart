import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_chat_screen.dart';
import 'state/app_state.dart';
import 'theme/tng_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final appState = AppState();
  await appState.init();
  runApp(TngAiApp(state: appState));
}

class TngAiApp extends StatelessWidget {
  final AppState state;
  const TngAiApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (_, __) {
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
            statusBarIconBrightness:
                state.isLightMode ? Brightness.dark : Brightness.light,
            systemNavigationBarIconBrightness:
                state.isLightMode ? Brightness.dark : Brightness.light,
          ),
        );
        return MaterialApp(
          title: 'TNG AI 1.0',
          debugShowCheckedModeBanner: false,
          theme: TngTheme.build(false),
          darkTheme: TngTheme.build(false),
          themeMode: state.isLightMode ? ThemeMode.light : ThemeMode.dark,
          builder: (context, child) => Theme(
            data: TngTheme.build(state.isLightMode),
            child: child ?? const SizedBox.shrink(),
          ),
          home: HomeChatScreen(state: state),
        );
      },
    );
  }
}
