import 'package:material_ui/material_ui.dart';
import 'package:jlt_app_theme_handler/jlt_app_theme_handler.dart';
import 'package:jlt_app_ui_elements/jlt_app_ui_elements.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();


  final appTheme = AppTheme()
    ..appName = 'JLT'
    ..appTagline = 'UI Elements'
    ..setPrimaryColour(primaryColour: const Color(0xFF3157A4));
  appTheme.updateTheme(appTheme.getThemeData());

  runApp(ExampleApp(theme: appTheme));
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, required this.theme});

  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JLT UI Elements example',
      theme: theme.theme.value,
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatefulWidget {
  const ExampleHomePage({super.key});

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage> {
  final _sidebar = SideBarController()
    ..isExpanded = true
    ..isCompactDevice = false;
  Axis _navigationDirection = Axis.vertical;

  List<SideBarLottieButton> get _primaryActions => [
        SideBarLottieButton(
          name: 'Overview',
          lottieStringAssetPath: 'assets/animations/main-home.json',
          widget: const _DemoPage(page: _DemoPageType.overview),
          sizeOverride: 20
        ),
        SideBarLottieButton(
          name: 'Components',
          lottieStringAssetPath: 'assets/animations/main-category.json',
          widget: const _DemoPage(page: _DemoPageType.components),
          sizeOverride: 20
        ),
        SideBarLottieButton(
          name: 'Dialogs',
          lottieStringAssetPath: 'assets/animations/main-tabs.json',
          widget: const _DemoPage(page: _DemoPageType.dialogs),
          sizeOverride: 20
        ),
      ];

  @override
  void initState() {
    super.initState();
    _sidebar.currentViewIndex = 0;
    _sidebar.currentMenu.value = const _DemoPage(page: _DemoPageType.overview);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JLT UI Elements'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(left: 12, right: 4),
            child: Center(child: Text('Navigation')),
          ),
          DropdownButton<Axis>(
            value: _navigationDirection,
            underline: const SizedBox.shrink(),
            items: const [
              DropdownMenuItem(value: Axis.vertical, child: Text('Vertical')),
              DropdownMenuItem(value: Axis.horizontal, child: Text('Horizontal')),
            ],
            onChanged: (direction) {
              if (direction != null) {
                setState(() => _navigationDirection = direction);
              }
            },
          ),
          IconButton(
            tooltip: 'Toggle compact navigation',
            onPressed: () {
              setState(() {
                _sidebar.isCompactDevice = !_sidebar.isCompactDevice;
              });
            },
            icon: Icon(
              _sidebar.isCompactDevice
                  ? Icons.view_sidebar_outlined
                  : Icons.view_carousel_outlined,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = _sidebar.isCompactDevice || constraints.maxWidth < 680;
          final direction = compact ? Axis.horizontal : _navigationDirection;
          _sidebar.isCompactDevice = compact;
          final navigation = SideNavBar(
            key: ValueKey('navigation-$direction-$compact'),
            direction: direction,
            sideBarController: _sidebar,
            primaryActions: _primaryActions,
            settingsActions: [
              SideBarLottieButton(
                name: 'About',
                lottieStringAssetPath: 'assets/animations/menu.json',
                widget: const SizedBox.shrink(),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'JLT UI Elements',
                  applicationVersion: '1.0.0',
                ),
              ),
            ],
            logoAssetPath: 'assets/jlt_mark.svg',
            appName: 'JLT UI Elements',
            setState: (VoidCallback callback) {
              if (mounted) setState(callback);
            },
            mounted: mounted,
            isExpandable: !compact,
          );
          final page = Expanded(
            child: ValueListenableBuilder<Widget>(
              valueListenable: _sidebar.currentMenu,
              builder: (context, currentPage, _) => currentPage,
            ),
          );

          if (direction == Axis.horizontal) {
            return Column(
              children: [
                SizedBox(height: compact ? 76 : 112, child: navigation),
                page,
              ],
            );
          }

          return Row(
            children: [
              SizedBox(width: 252, child: navigation),
              page,
            ],
          );
        },
      ),
    );
  }
}

enum _DemoPageType { overview, components, dialogs }

class _DemoPage extends StatelessWidget {
  const _DemoPage({required this.page});

  final _DemoPageType page;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: switch (page) {
            _DemoPageType.overview => const _OverviewPage(),
            _DemoPageType.components => const _ComponentsPage(),
            _DemoPageType.dialogs => const _DialogsPage(),
          },
        ),
      ),
    );
  }
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage();

  @override
  Widget build(BuildContext context) {
    final appUi = AppUiElements();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('UI elements', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'An interactive sample app for trying the widgets in '
          'jlt_app_ui_elements.',
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 110,
          child: appUi.glassContainer(
            withBubbleBackground: true,
            padding: const EdgeInsets.all(24),
            onTap: (dynamic _) {},
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Glass container'),
                SizedBox(height: 8),
                Text('Includes the package bubble animation as a background.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        appUi.settingsSectionHeading(title: 'Quick checks'),
        appUi.settingsSubMenuRow(
          settingTitle: 'Resize the window to try compact mode.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _FeatureCard(
              icon: Icons.menu,
              title: 'Navigation',
              description: 'Switch between vertical, horizontal and compact.',
            ),
            _FeatureCard(
              icon: Icons.tune,
              title: 'Components',
              description: 'Try the settings rows and glass styling.',
            ),
            _FeatureCard(
              icon: Icons.chat_bubble_outline,
              title: 'Dialogs',
              description: 'Open the confirmation and generic dialogs.',
            ),
          ],
        ),
      ],
    );
  }
}

class _ComponentsPage extends StatefulWidget {
  const _ComponentsPage();

  @override
  State<_ComponentsPage> createState() => _ComponentsPageState();
}

class _ComponentsPageState extends State<_ComponentsPage> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    final appUi = AppUiElements();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Components', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        appUi.settingsSectionHeading(title: 'Settings widgets'),
        appUi.settingsMenuRow(
          icon: Icons.notifications_outlined,
          title: 'Notifications',
          contentWidget: const Text('A settings row with a content area.'),
          functionWidget: Switch(
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
        ),
        const SizedBox(height: 20),
        appUi.glassContainer(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Glass container'),
              const SizedBox(height: 8),
              const Text('Tap the button to exercise its InkWell callback.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Glass container tapped')),
                  );
                },
                icon: const Icon(Icons.touch_app),
                label: const Text('Test interaction'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialogsPage extends StatelessWidget {
  const _DialogsPage();

  @override
  Widget build(BuildContext context) {
    final appUi = AppUiElements();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dialogs', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Exercise the package dialog helpers.'),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () async {
            final confirmed = await appUi.confirmActionDialog(
              context: context,
              message: 'This is a sample confirmation dialog.',
            );
            if (context.mounted && confirmed != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(confirmed ? 'Confirmed' : 'Cancelled'),
                ),
              );
            }
          },
          child: const Text('Show confirmation dialog'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => appUi.genericDialog(
            context: context,
            title: 'Generic dialog',
            description: 'A customizable dialog provided by the package.',
            disableIcon: true,
            contentOverride: const Text(
              'Use this area for any widget content.',
            ),
            overrideActions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
          child: const Text('Show generic dialog'),
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return AppUiElements().glassContainer(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 190,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme().getPrimaryColour()),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(description),
          ],
        ),
      ),
    );
  }
}
