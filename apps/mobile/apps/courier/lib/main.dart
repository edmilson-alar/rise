import 'package:flutter/material.dart';
import 'package:rise_api/api.dart';
import 'package:rise_design/rise_design.dart';

/// API address, set per environment at build time:
/// flutter run --dart-define=API_BASE_URL=https://.../api/v1
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://rise-api.91-108-113-173.sslip.io/api/v1',
);

void main() => runApp(RiseApp(api: PlatformApi(ApiClient(basePath: apiBaseUrl))));

class RiseApp extends StatelessWidget {
  const RiseApp({super.key, required this.api});

  final PlatformApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rise Courier',
      theme: RiseTheme.light(),
      home: HomePage(api: api),
    );
  }
}

/// Sprint 1 starter screen: shows the brand and whether the staging API answers.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.api});

  final PlatformApi api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Ping?> _ping = widget.api.ping();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(RiseSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const RiseMark(size: 120),
                const SizedBox(height: RiseSpace.lg),
                Text('Rise Courier', style: text.titleLarge),
                const SizedBox(height: RiseSpace.xs),
                Text('Estafeta', style: text.bodySmall),
                const SizedBox(height: RiseSpace.xl),
                FutureBuilder<Ping?>(
                  future: _ping,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Text('A ligar ao servidor…');
                    }
                    final ping = snapshot.data;
                    if (snapshot.hasError || ping == null) {
                      return Column(
                        children: [
                          const Text('Sem ligação ao servidor'),
                          const SizedBox(height: RiseSpace.sm),
                          FilledButton(
                            onPressed: () => setState(() => _ping = widget.api.ping()),
                            child: const Text('Tentar de novo'),
                          ),
                        ],
                      );
                    }
                    return Text('Servidor: ${ping.status} (${ping.service} ${ping.version})');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
