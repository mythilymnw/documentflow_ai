import 'package:docuflow_ai/model/documentation_model.dart';
import 'package:docuflow_ai/view/documentation_page.dart';
import 'package:docuflow_ai/view/home_page.dart';
import 'package:go_router/go_router.dart';

/// Defines the application's routes using GoRouter.
final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomePage(),
    ),
    GoRoute(
      path: '/documentation',
      builder: (context, state) {
        // Extract the DocumentationModel from the route's extra parameter.
        final documentation = state.extra as DocumentationModel?;
        if (documentation != null) {
          return DocumentationPage(documentation: documentation);
        }
        // If no model is provided, redirect back to the home page.
        // This can happen if the user navigates to the URL directly.
        return const HomePage();
      },
    ),
  ],
);
