import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routes/router.dart';

class GraphqlWithNhostApp extends StatefulWidget {
  const GraphqlWithNhostApp({super.key});

  @override
  State<GraphqlWithNhostApp> createState() => _GraphqlWithNhostAppState();
}

class _GraphqlWithNhostAppState extends State<GraphqlWithNhostApp> {
  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Challenge App',
        routerConfig: GRouter.router,
      ),
    );
  }
}
