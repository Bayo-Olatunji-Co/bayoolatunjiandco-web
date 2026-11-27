import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/core.dart';
import '../data/data.dart';
import '../layout/footer.dart';
import '../layout/site_app_bar.dart';
import '../layout/site_drawer.dart';
import '../widgets/brand_button.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    void home(String _) => context.go('/');
    return Scaffold(
      appBar: SiteAppBar(items: navItems, onNav: home),
      endDrawer: SiteDrawer(items: navItems, onNav: home),
      body: SingleChildScrollView(
        child: Column(children: [
          Section(
            bg: context.pal.page,
            child: Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  heading(context, 'Page not found'),
                  const SizedBox(height: 16),
                  body('The page you are looking for does not exist or has moved.'),
                  const SizedBox(height: 24),
                  BrandButton('Back to home', style: BrandButtonStyle.primary, onPressed: () => context.go('/')),
                ]),
              ),
            ),
          ),
          Footer(links: footerLinks, onNav: home),
        ]),
      ),
    );
  }
}