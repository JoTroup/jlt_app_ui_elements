import 'dart:math';
import 'package:animations/animations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jlt_app_theme_handler/jlt_app_theme_handler.dart';
import 'package:lottie/lottie.dart';
import 'package:reveal_text/reveal_text.dart';
import 'package:tinycolor2/tinycolor2.dart';
import 'package:wave_widget/wave_widget.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SideBarController {
  static final SideBarController _instance = SideBarController._internal();
  factory SideBarController() => _instance;
  SideBarController._internal();

  bool isExpanded = false;
  bool isCompactDevice = false;
  int currentViewIndex = 0;

  String customLogoUrl = "";


  ValueNotifier<Widget> currentMenu = ValueNotifier(Container());

  Tween<Offset> offsetAnimationPrimary = Tween(
      begin: const Offset(0,0),
      end: const Offset(0,0)
  );

  Tween<Offset> offsetAnimationSecondary = Tween(
      begin: const Offset(0,0),
      end: const Offset(0,0)
  );



}

class SideBarLottieButton {
  final String name;
  final String lottieStringAssetPath;
  double? sizeOverride;
  Widget widget = Container();
  Function? onTap;

  SideBarLottieButton({required this.name, required this.lottieStringAssetPath, required this.widget, this.onTap, this.sizeOverride});
}

class AppUiElements {

  Widget appLogo({double? fontSize, bool animated = true}) {
    return Row(
      key: const ValueKey("app_logo"),
      spacing: 4,
      mainAxisSize: MainAxisSize.min,
      textBaseline: TextBaseline.alphabetic,
      crossAxisAlignment: CrossAxisAlignment.baseline,

      children: [
        animated ? RevealText(key: const ValueKey("app_name"), text: '${AppTheme().appName}', letterSpacing: -3, textStyle: AppTheme().getAppLogoTextStyle().copyWith(fontSize: fontSize ?? 24), animateBy: AnimationType.letters,) : Text('${AppTheme().appName}', style: AppTheme().getAppLogoTextStyle().copyWith(fontSize: fontSize ?? 24)),
        Container(
            child: animated ? RevealText(key: const ValueKey("app_tagline"), text: "${AppTheme().appTagline}", textStyle: AppTheme().getAppLogoSubtitleTextStyle().copyWith(fontSize: fontSize ?? 24, fontWeight: FontWeight.w100), animateBy: AnimationType.words,) : Text("${AppTheme().appTagline}", style: AppTheme().getAppLogoSubtitleTextStyle().copyWith(fontSize: fontSize ?? 24, fontWeight: FontWeight.w100),)
        )
      ],
    );
  }

  BoxConstraints getAppWidthConstraints({double addWidth = 0}) {
    return BoxConstraints(maxWidth: 700 + addWidth);
  }

  Widget glassContainer({Function(dynamic)? onTap, required Widget child, EdgeInsets padding = EdgeInsets.zero, BorderRadius? borderRadius, List<BoxShadow>? boxShadow, Color? glassColor, bool? withBubbleBackground, int backgroundRotationTurns = 0, int backgroundBottomOffset = 0, Color? backgroundColor}) {
    BorderRadius calculatedBorderRadius = borderRadius ?? AppTheme().getAppRadius() * 2;
    List<BoxShadow> calculatedBoxShadow;
    if(glassColor != null) {
      calculatedBoxShadow = [
        BoxShadow(
          color: glassColor.withAlpha(50),
          blurRadius: 5,
          offset: const Offset(0, 3),
        )
      ];
    } else {
      calculatedBoxShadow = boxShadow ?? [
        BoxShadow(
          color: Colors.black.withAlpha(10),
          blurRadius: 5,
          offset: const Offset(0, 3),
        )
      ];
    }
    Color calculatedBackgroundColor = Colors.white.withAlpha(140);
    if(glassColor == null) {
      calculatedBackgroundColor = backgroundColor ?? Colors.white.withAlpha(140);
    }

    Widget content = Material(
      color: Colors.transparent,
      borderRadius: calculatedBorderRadius,
      child: InkWell(
        borderRadius: calculatedBorderRadius,
        onTap: onTap != null ? () => onTap(null) : null,
        splashColor: glassColor?.withAlpha(100),
        focusColor: glassColor != null ? glassColor.withAlpha(100) : AppTheme().getPrimaryColour().withAlpha(100),
        highlightColor: glassColor?.withAlpha(100),
        hoverColor: glassColor != null ? glassColor.withAlpha(50) : AppTheme().getPrimaryColour().withAlpha(50),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: calculatedBorderRadius,
            boxShadow: calculatedBoxShadow,
          ),
          child: Material(
            color: calculatedBackgroundColor,
            borderRadius: calculatedBorderRadius,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );

    if (withBubbleBackground == true) {
      content = Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            bottom: backgroundBottomOffset.toDouble(),
            child: Container(
              constraints: getAppWidthConstraints(),
              decoration: BoxDecoration(
                borderRadius: calculatedBorderRadius,
              ),
              child: ClipRRect(
                borderRadius: calculatedBorderRadius,
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(AppTheme().getPrimaryColour(), BlendMode.srcATop),
                  child: RotatedBox(
                    quarterTurns: backgroundRotationTurns,
                    child: Lottie.asset(
                      frameRate: const FrameRate(60),
                      'assets/lotties/bubbles_lottie.json',
                      package: 'jlt_app_ui_elements',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              constraints: getAppWidthConstraints(),
              child: content,
            ),
          ),
        ],
      );
    }
    return content;
  }



  /// HELPER FUNCTIONS
  void handleNavigationChange({
    required SideBarController sideBarController,
    required BuildContext context,
    required int selectedIndex,
    required Widget replacementWidget,
    required Function? updateMenu,
    required bool mounted,
    bool forceDisableAnimation = false,
  }) {

    bool disableAnimation = false;
    Offset offsetPrimary = const Offset(0, 0);
    Offset offsetSecondary = const Offset(0, 0);
    Widget returnContent = Container();

    returnContent = replacementWidget;

    if (AppTheme().currentViewIndex > selectedIndex) {
      offsetPrimary = Offset(0, MediaQuery.of(context).size.width > MediaQuery.of(context).size.height ? -2 : -1.2);
      offsetSecondary = Offset(0, MediaQuery.of(context).size.width > MediaQuery.of(context).size.height ? 2 : 1.2);
    }

    if (AppTheme().currentViewIndex < selectedIndex) {
      offsetPrimary = Offset(0, MediaQuery.of(context).size.width > MediaQuery.of(context).size.height ? 2 : 1.2);
      offsetSecondary = Offset(0, MediaQuery.of(context).size.width > MediaQuery.of(context).size.height ? -2 : -1.2);
    }
    AppTheme().currentViewIndex = selectedIndex;

    sideBarController.offsetAnimationPrimary = Tween<Offset>(begin: offsetPrimary, end: Offset.zero);
    sideBarController.offsetAnimationSecondary = Tween<Offset>(begin: Offset.zero, end: offsetSecondary);

    sideBarController.currentMenu.value = disableAnimation == false
        ? PageTransitionSwitcher(
            child: returnContent,
            transitionBuilder: (Widget child, Animation<double> primaryAnimation, Animation<double> secondaryAnimation) {
              sideBarController.currentViewIndex = selectedIndex;
              return Align(
                alignment: Alignment.topCenter,
                child: SlideTransition(
                  position: sideBarController.offsetAnimationPrimary.animate(CurvedAnimation(parent: primaryAnimation, curve: Curves.fastEaseInToSlowEaseOut)),
                  child: SlideTransition(
                    position: sideBarController.offsetAnimationSecondary.animate(CurvedAnimation(parent: secondaryAnimation, curve: Curves.fastEaseInToSlowEaseOut)),
                    child: child,
                  ),
                ),
              );
            },
          )
        : returnContent;

    if (mounted) {
      if (updateMenu != null) {
        updateMenu(() {});
      }
    }
  }

  Widget animatedNavButton({
    required BuildContext context,
    required Function onTap,
    required hoverAnimationController,
    required menuNameString,
    required lottieString,
    required setState,
    required bool expandedMenuTitle,
    required bool isCompactView,
    double? widthOverride,
    double? heightOverride,
    int? selectedHighlightRightIndex,
    Axis direction = Axis.vertical,
  }) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        alignment: isCompactView ? Alignment.topCenter : direction == Axis.horizontal ? Alignment.bottomCenter : Alignment.centerRight,
        children: [
          if (selectedHighlightRightIndex != null)
            RotatedBox(
              quarterTurns: isCompactView || direction == Axis.horizontal ? 1 : 0,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(color: AppTheme().getPrimaryColour(), borderRadius: AppTheme().getAppRadius()),
                width: AppTheme().currentViewIndex == selectedHighlightRightIndex ? 3 : 0,
                height: AppTheme().currentViewIndex == selectedHighlightRightIndex ? heightOverride ?? 32 : 0,
                child: Column(),
              ),
            ),

          Material(
            borderRadius: AppTheme().getAppRadius(),
            color: direction == Axis.horizontal ? (selectedHighlightRightIndex == AppTheme().currentViewIndex ? AppTheme().getPrimaryColour().withAlpha(50) : Colors.transparent) : Colors.transparent,
            child: InkWell(
              onTap: () => onTap(),
              borderRadius: AppTheme().getAppRadius(),
              onHover: (value) {
                if (value) {
                  hoverAnimationController.forward().then((value) => hoverAnimationController.reset());
                }
              },
              child: Row(
                children: [
                  Builder(
                    builder: (context) {
                      EdgeInsets padding = EdgeInsets.only(left: AppTheme().getAppPadding().left, right: AppTheme().getAppPadding().right, top: AppTheme().getAppPadding().top / 2, bottom: AppTheme().getAppPadding().bottom / 2);
                      if(direction == Axis.horizontal) {
                        padding = AppTheme().getAppPadding()/2;
                      }
                      return Padding(
                        padding: padding,
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.center,
                          children: [
                            ColorFiltered(
                              colorFilter: ColorFilter.mode(AppTheme().getPrimaryColour().darken(70), BlendMode.srcIn),
                              child: Lottie.asset(
                                lottieString,
                                width: widthOverride ?? 32,
                                height: heightOverride ?? 32,
                                controller: hoverAnimationController,
                                onLoaded: (p0) {
                                  setState(() {
                                    hoverAnimationController.duration = p0.duration;
                                  });
                                },
                              ),
                            ),
                            if (expandedMenuTitle) Container(width: 10),
                            AnimatedSize(
                              duration: Duration(milliseconds: 200),
                              curve: Curves.fastEaseInToSlowEaseOut,
                              child: Container(
                                constraints: BoxConstraints(minWidth: expandedMenuTitle ? 125 : 0, maxWidth: expandedMenuTitle ? 150 : 0),
                                width: expandedMenuTitle ? null : 0,
                                height: expandedMenuTitle ? null : 0,
                                child: ClipRect(child: Text(expandedMenuTitle ? menuNameString : "")),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration settingsFormFieldDecoration({required String labelText, String? hintText}) {
    return InputDecoration(floatingLabelBehavior: FloatingLabelBehavior.always, label: Text(labelText), hintText: hintText);
  }

  Widget settingsMenuRow({required IconData icon, required String title, Widget? functionWidget, Widget? contentWidget, bool? disableWidget}) {
    return IgnorePointer(
      ignoring: disableWidget ?? false,
      child: glassContainer(
        child: Container(
          padding: AppTheme().getAppPadding(),
          decoration: BoxDecoration(
            borderRadius: AppTheme().getAppRadius(),
            //border: Border.all(color: Colors.black12, width: 1),
          ),
          foregroundDecoration: disableWidget != null && disableWidget ? BoxDecoration(color: Colors.black45, borderRadius: AppTheme().getAppRadius()) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Row(
                    spacing: 16,
                    children: [
                      Icon(icon),
                      Text(title, style: AppTheme().getH2TextStyle()),
                    ],
                  ),
                  if (functionWidget != null) functionWidget,
                ],
              ),
        
              Container(
                margin: EdgeInsets.only(top: contentWidget != null ? 12 : 0),
                child: contentWidget ?? Container(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget settingsSectionHeading({required String title}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(),
        Row(children: [Text(title, style: AppTheme().getH2TextStyle(subHeading: true))]),
        Divider(thickness: 1, color: Colors.black26, radius: BorderRadius.circular(25)),
      ],
    );
  }

  Widget settingsSubMenuRow({String? settingTitle, Widget? functionWidget, Widget? contentWidget, bool? disableWidget, bool? isFuture}) {
    return IgnorePointer(
      ignoring: disableWidget ?? false,
      child: Container(
        foregroundDecoration: disableWidget != null && disableWidget ? BoxDecoration(color: Colors.black45, borderRadius: AppTheme().getAppRadius()) : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 16,
          children: [
            contentWidget ?? Text(settingTitle ?? "", style: AppTheme().getBodyTextStyle()),
            if (functionWidget != null) functionWidget,
          ],
        ),
      ),
    );
  }

  Widget lottieButton({required BuildContext context, required Function onTap, required lottieString, required hoverAnimationController, required setState, bool bigBorderButton = false, String menuNameString = "", double? widthOverride, double? heightOverride, String? tooltipString}) {
    return Tooltip(
      message: tooltipString ?? "",
      child: Material(
        color: Colors.white,
        borderRadius: AppTheme().primaryBorderRadius,

        child: InkWell(
          borderRadius: AppTheme().primaryBorderRadius,

          onTap: () => onTap(),
          onHover: (value) {
            if (value) {
              hoverAnimationController.forward().then((value) => hoverAnimationController.reset());
            }
          },
          child: Container(
            width: bigBorderButton ? 150 : 32,
            height: bigBorderButton ? 150 : 32,
            decoration: bigBorderButton
                ? BoxDecoration(
                    borderRadius: AppTheme().primaryBorderRadius,
                    border: Border.all(color: Colors.black54, width: 2),
                  )
                : BoxDecoration(),
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: [
                    SizedBox(
                      width: widthOverride ?? 24,
                      height: heightOverride ?? 24,
                      child: Center(
                        child: Lottie.asset(
                          lottieString,
                          controller: hoverAnimationController,
                          onLoaded: (p0) {
                            setState(() {
                              hoverAnimationController.duration = p0.duration;
                            });
                          },
                        ),
                      ),
                    ),

                    if (menuNameString.isNotEmpty) ...[
                      Text(
                        menuNameString.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: AppTheme().getH2TextStyle(subHeading: true),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> confirmActionDialog({required BuildContext context,TickerProvider? tickerProvider, String? message, String? confirmButtonText, String? cancelButtonText, actionAlignment = MainAxisAlignment.spaceBetween}) {

    return genericDialog(
        context: context,
        tickerProvider: tickerProvider,
        iconSizeOverride: 70,
        headingAlignment: MainAxisAlignment.center,
        contentOverride: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Expanded(child: Text(message ?? "", softWrap: true, style: AppTheme().getH3TextStyle(), textAlign: TextAlign.center,))],
            ),
          ],
        ),
        widthOverride: 400,
        overrideActions: [
          TextButton(
            child: Text(cancelButtonText ?? 'cancel'),
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextButton(
            child: Text(confirmButtonText ?? 'confirm'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
        actionAlignment: actionAlignment,
    );


    ///archived for generic dialog
    AnimationController? hoverAnimationController = tickerProvider != null ? AnimationController(vsync: tickerProvider) : null;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actionsAlignment: actionAlignment,
          title: Row(
            children: [
              if (hoverAnimationController != null)
                Lottie.asset(
                  "assets/lotties/main-help.json",
                  controller: hoverAnimationController,
                  width: 32,
                  height: 32,
                  onLoaded: (p0) {
                    hoverAnimationController.duration = p0.duration;
                    hoverAnimationController.reset();
                    hoverAnimationController.forward().then((value) => hoverAnimationController.stop());
                  },
                ),
              Container(width: 10),
              Text('Are you sure?', style: AppTheme().getH2TextStyle()),
            ],
          ),
          content: Container(
            width: MediaQuery.of(context).size.width * 0.4,
            padding: EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Expanded(child: Text(message ?? "", softWrap: true))],
            ),
          ),
          actions: <Widget>[
            TextButton(
              //style: AppTheme().getBodyTextStyle(),
              child: Text(cancelButtonText ?? 'cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),

            TextButton(
              //style: AppTheme().getBodyTextStyle(),
              child: Text(confirmButtonText ?? 'confirm'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> genericDialog({
    required BuildContext context,
    TickerProvider? tickerProvider,
    bool disableIcon = false,
    bool disableHeading = false,
    MainAxisAlignment headingAlignment = MainAxisAlignment.start,
    String? lottieIconOverride,
    double? iconSizeOverride,
    bool? closeIcon,
    String? title,
    String? description,
    Widget? contentOverride,
    List<Widget>? overrideActions,
    MainAxisAlignment? actionAlignment,
    bool scrollable = true,
    double? actionSpacing,
    bool? automaticallyPop,
    double? widthOverride}) {

    AnimationController? hoverAnimationController;
    tickerProvider != null ? hoverAnimationController  = AnimationController(vsync: tickerProvider) : null;

    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8, maxWidth: widthOverride ?? MediaQuery.of(context).size.width * 0.8),
          child: glassContainer(
            child: Container(
              padding: AppTheme().getAppPadding(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  if (disableHeading == false)
                    Padding(
                      padding: AppTheme().getAppPadding().copyWith(left: 0, right: 0, top: 0, bottom: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 8,
                        children: [
                          Row(
                            mainAxisAlignment: headingAlignment,
                            spacing: 16,
                            children: [
                              if(closeIcon == true)
                                InkWell(
                                  borderRadius: BorderRadius.circular(100),
                                  onTap: () => Navigator.of(context).pop(false),
                                  child: Icon(Icons.close, size: 24, color: Colors.black54),
                                ),

                              if (disableIcon == false && hoverAnimationController != null)
                                ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    AppTheme().getPrimaryAccentColour(),
                                    BlendMode.srcIn,
                                  ),
                                  child: Lottie.asset(
                                    lottieIconOverride ?? "assets/lotties/main-check.json",
                                    controller: hoverAnimationController,
                                    width: iconSizeOverride ?? 32,
                                    height: iconSizeOverride ?? 32,
                                    onLoaded: (p0) {
                                      hoverAnimationController?.duration = p0.duration;
                                      hoverAnimationController?.reset();
                                      hoverAnimationController?.forward().then((value) => hoverAnimationController?.stop());
                                    },
                                  ),
                                ),
                              if(title != null)
                                Expanded(child: Text(title, style: AppTheme().getH2TextStyle())),
                            ],
                          ),

                          if (description != null) ...[
                            Text(description),
                          ]
                        ],
                      ),
                    ),

                  if(scrollable)
                  Flexible(
                    child: SingleChildScrollView(
                      child: Container(
                        //padding: description != null ? AppTheme().getAppPadding().copyWith(left: 0, right: 0, bottom: 0) : null,
                        child: contentOverride ?? Text(title ?? ""),
                      )
                    )
                  ),

                  if(!scrollable)
                    contentOverride ?? Text(title ?? ""),

                  if (overrideActions != null) Row(spacing: actionSpacing ?? 8, mainAxisAlignment: actionAlignment ?? MainAxisAlignment.center, children: overrideActions),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget getKeyboardWidget({required Function setState, required fieldController, required Function submit, bool specialCharacters = false, bool numericOnly = true, bool keyboardTypeToggle = false}) {
    return _CustomKeyboardWidget(
      tenderEntryController: fieldController,
      submit: submit,
      numericOnly: numericOnly,
      keyboardTypeToggle: keyboardTypeToggle,
      specialCharacters: specialCharacters,
    );
  }

  Color generateRandomColor() {
    Random random = Random();
    return Color.fromARGB(255, 180 + random.nextInt(76), 180 + random.nextInt(76), 180 + random.nextInt(76));
  }
}

class _CustomKeyboardWidget extends StatefulWidget {
  final TextEditingController tenderEntryController;
  final Function submit;
  final bool numericOnly;
  final bool specialCharacters;
  final bool keyboardTypeToggle;
  const _CustomKeyboardWidget({required this.tenderEntryController, required this.submit, required this.numericOnly, required this.specialCharacters, required this.keyboardTypeToggle});

  @override
  State<_CustomKeyboardWidget> createState() => _CustomKeyboardWidgetState();
}

class _CustomKeyboardWidgetState extends State<_CustomKeyboardWidget> {
  late bool isQwerty = !widget.numericOnly;

  void switchKeyboard() {
    setState(() {
      isQwerty = !isQwerty;
    });
  }

  void onKeyboardTap(String value) {
    setState(() {
      widget.tenderEntryController.text = widget.tenderEntryController.text + value;
    });
  }

  void onRemove() {
    setState(() {
      if (widget.tenderEntryController.text.isNotEmpty) {
        widget.tenderEntryController.text = widget.tenderEntryController.text.substring(0, widget.tenderEntryController.text.length - 1);
      }
    });
  }

  void onSubmit() {
    widget.submit();
  }

  late List numericCharacters = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '0', if (widget.specialCharacters) '.'];
  static const qwertyCharacters = [
    // Row 1
    'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P',
    // Row 2
    '', 'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L',
    // Row 3
    '', '', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '',
  ];

  @override
  Widget build(BuildContext context) {
    isQwerty = !widget.numericOnly;
    final characters = isQwerty ? qwertyCharacters : numericCharacters;
    final itemsPerRow = isQwerty ? 10 : 3;
    final spacing = isQwerty ? 4.0 : 8.0;
    const footerHeight = 56.0;
    const columnSpacing = 16.0;

    Widget buildGrid(BoxConstraints constraints) {
      final rows = (characters.length / itemsPerRow).ceil();
      final gridWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width;
      final gridHeight = constraints.maxHeight.isFinite ? constraints.maxHeight : 400.0;
      final cellWidth = (gridWidth - (itemsPerRow - 1) * spacing) / itemsPerRow;
      final cellHeight = (gridHeight - (rows - 1) * spacing) / rows;
      final childAspectRatio = cellWidth > 0 && cellHeight > 0 ? cellWidth / cellHeight : 1.0;

      return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: itemsPerRow,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          childAspectRatio: childAspectRatio,
        ),
        itemCount: characters.length,
        itemBuilder: (context, index) {
          final char = characters[index];
          if (char.isEmpty) return SizedBox.shrink();
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => onKeyboardTap(char),
              borderRadius: AppTheme().getAppRadius()/2,
              child: AppUiElements().glassContainer(
                borderRadius: AppTheme().getAppRadius()/2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(char, style: TextStyle(fontSize: isQwerty ? 14 : 18)),
                ),
              ),
            ),
          );
        },
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : MediaQuery.of(context).size.width;
        final safeWidth = max(100.0, maxWidth);
        const footerHeight = 56.0;
        const columnSpacing = 16.0;

        return Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: buildGrid(BoxConstraints(
                minWidth: safeWidth,
                maxWidth: safeWidth,
                minHeight: 0,
                maxHeight: double.infinity,
              )),
            ),
            SizedBox(height: columnSpacing),
            SizedBox(
              height: footerHeight,
              child: Row(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.keyboardTypeToggle)
                        ElevatedButton(
                            onPressed: switchKeyboard,
                            child: Text(isQwerty ? '123' : 'ABC', overflow: TextOverflow.clip)
                        ),
                      ElevatedButton(onPressed: onRemove, child: Icon(Icons.backspace)),
                    ],
                  ),
                  ElevatedButton(
                      onPressed: onSubmit,
                      child: Text('Submit', overflow: TextOverflow.clip)
                  )
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class MenuHeroWidget extends StatefulWidget {
  final String? lottieAsset;
  final String title;
  final Widget? functionWidget;
  final Widget? contentWidget;
  final bool? disableWidget;

  const MenuHeroWidget({
    super.key,
    this.lottieAsset,
    required this.title,
    this.functionWidget,
    this.contentWidget,
    this.disableWidget,
  });

  @override
  State<MenuHeroWidget> createState() => _MenuHeroWidgetState();
}

class _MenuHeroWidgetState extends State<MenuHeroWidget> with TickerProviderStateMixin {
  late AnimationController hoverAnimationController;

  @override
  void initState() {
    super.initState();
    hoverAnimationController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    hoverAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppTheme().getAppRadius().copyWith(bottomLeft: Radius.zero, bottomRight: Radius.zero),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotatedBox(
            quarterTurns: 2,
            child: WavesWidget(
              amplitude: 5,
              size: Size(double.infinity, 90),
              waveLayers: [WaveLayer.solid(duration: 30000, heightFactor: 0.9, color: AppTheme().getPrimaryColour())],
            ),
          ),
          Padding(
            padding: AppTheme().getAppPadding().copyWith(top: 0, bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ColorFiltered(
                  colorFilter: ColorFilter.mode(Colors.white, BlendMode.srcIn),
                  child: Lottie.asset(
                    widget.lottieAsset ?? "assets/lotties/main-account.json",
                    controller: hoverAnimationController,
                    width: 32,
                    height: 32,
                    onLoaded: (p0) {
                      hoverAnimationController.duration = p0.duration;
                      hoverAnimationController.reset();
                      hoverAnimationController.forward().then((value) => hoverAnimationController.stop());
                    },
                  ),
                ),
                Expanded(
                  child: Text(widget.title, style: AppTheme().getH2TextStyle(color: Colors.white)),
                ),
                if (widget.functionWidget != null) widget.functionWidget!,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SideNavBar extends StatefulWidget {
  final SideBarController sideBarController;
  final List<SideBarLottieButton> primaryActions;
  final List<SideBarLottieButton> settingsActions;
  final String logoAssetPath;
  final String? appName;
  final double? appNameFontSize;
  final Function setState;
  final bool isExpandable;
  final bool mounted;
  final Color? backgroundColor;
  final EdgeInsets? marginOverride;
  final EdgeInsets? paddingOverride;
  final MainAxisAlignment primaryActionsAlignment;
  final Axis direction;

  const SideNavBar({
    super.key,
    required this.sideBarController,
    required this.primaryActions,
    this.primaryActionsAlignment = MainAxisAlignment.center,
    this.direction = Axis.vertical,
    required this.settingsActions,
    required this.logoAssetPath,
    this.appName,
    this.appNameFontSize,
    required this.setState,
    required this.mounted,
    this.isExpandable = true,
    this.backgroundColor,
    this.marginOverride,
    this.paddingOverride,

  });

  @override
  State<SideNavBar> createState() => _SideNavBarState();
}

class _SideNavBarState extends State<SideNavBar> with TickerProviderStateMixin {
  late List<AnimationController> primaryControllers;
  late List<AnimationController> settingsControllers;

  @override
  void initState() {
    super.initState();
    primaryControllers = List.generate(widget.primaryActions.length, (_) => AnimationController(vsync: this));
    settingsControllers = List.generate(widget.settingsActions.length, (_) => AnimationController(vsync: this));
  }

  @override
  void dispose() {
    for (var c in primaryControllers) { c.dispose(); }
    for (var c in settingsControllers) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sideBarController = widget.sideBarController;
    if (sideBarController.isCompactDevice) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Wrap(
            direction: widget.direction,
            children: List.generate(widget.primaryActions.length, (index) {
              final action = widget.primaryActions[index];
              return AppUiElements().animatedNavButton(
                context: context,
                widthOverride: action.sizeOverride,
                heightOverride: action.sizeOverride,
                onTap: () {
                  AppUiElements().handleNavigationChange(
                    selectedIndex: index,
                    updateMenu: widget.setState,
                    replacementWidget: action.widget,
                    context: context,
                    mounted: widget.mounted,
                    sideBarController: sideBarController,
                  );
                },
                hoverAnimationController: primaryControllers[index],
                lottieString: action.lottieStringAssetPath,
                setState: widget.setState,
                selectedHighlightRightIndex: index,
                menuNameString: "",
                expandedMenuTitle: false,
                isCompactView: sideBarController.isCompactDevice,
                direction: widget.direction,
              );
            }),
          ),
        ],
      );
    }

    return Padding(
      padding: widget.marginOverride ?? AppTheme().getAppPadding()/2,
      child: AppUiElements().glassContainer(
        backgroundColor: widget.backgroundColor,
        child: Container(
          padding: widget.paddingOverride ?? (widget.direction == Axis.horizontal
              ? AppTheme().getAppPadding().copyWith(top: 0, bottom: 0)/2
              : AppTheme().getAppPadding().copyWith(left: 0, right: 0)/2),
          child: Flex(
            direction: widget.direction,
            spacing: 16,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: sideBarController.isExpanded ? AppTheme().getAppPadding().copyWith(top: 24, bottom: 24) : EdgeInsets.all(24),
                child: Wrap(
                  spacing: sideBarController.isExpanded ? 16 : 0,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if(sideBarController.customLogoUrl.isNotEmpty)
                      ...[
                        Image.network(sideBarController.customLogoUrl, width: 36, height: 36, errorBuilder: (context, error, stackTrace) {
                          if(widget.logoAssetPath.endsWith(".svg")) {
                            return SvgPicture.asset(widget.logoAssetPath, width: 36, height: 36);
                          } else {
                            return Image.asset(widget.logoAssetPath, width: 36, height: 36);
                          }
                        }),
                      ]
                    else
                      ...[
                        if(widget.logoAssetPath.endsWith(".svg"))
                          SvgPicture.asset(widget.logoAssetPath, width: 36, height: 36)
                        else
                          Image.asset(widget.logoAssetPath, width: 36, height: 36),
                      ],

                   AnimatedSize(
                      duration: const Duration(milliseconds: 100),
                      child: SizedBox(
                        width: sideBarController.isExpanded ? null : 0,
                        child: ClipRect(
                          child: sideBarController.isExpanded
                              ? (widget.appName != null
                                  ? Text(
                                      key: ValueKey('app_name_${widget.appName}_${sideBarController.isExpanded}'),
                                      widget.appName!,
                                      style: AppTheme().getH2TextStyle(
                                        subHeading: true,
                                        color: Colors.black87,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )
                                  : AppUiElements().appLogo(fontSize: widget.appNameFontSize, animated: false))
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),


              Expanded(
                child: Flex(
                  direction: widget.direction,
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: widget.primaryActionsAlignment,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Builder(builder: (context) {
                      final actions = Flex(
                        direction: widget.direction,
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(widget.primaryActions.length, (index) {
                          final action = widget.primaryActions[index];
                          return AppUiElements().animatedNavButton(
                            context: context,
                            widthOverride: action.sizeOverride,
                            heightOverride: action.sizeOverride,
                            onTap: () {
                              AppUiElements().handleNavigationChange(
                                selectedIndex: index,
                                updateMenu: widget.setState,
                                replacementWidget: action.widget,
                                context: context,
                                mounted: widget.mounted,
                                sideBarController: sideBarController,
                              );
                            },
                            hoverAnimationController: primaryControllers[index],
                            lottieString: action.lottieStringAssetPath,
                            setState: widget.setState,
                            selectedHighlightRightIndex: index,
                            menuNameString: action.name,
                            expandedMenuTitle: sideBarController.isExpanded,
                            isCompactView: sideBarController.isCompactDevice,
                            direction: widget.direction,
                          );
                        }),
                      );
                      return widget.direction == Axis.horizontal
                          ? Flexible(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: actions,
                              ),
                            )
                          : actions;
                    }),
                  ],
                ),
              ),


              if (!AppTheme().isDeviceSmall() && widget.isExpandable)
                Row(
                  children: [
                    Center(
                      child: AnimatedRotation(
                        turns: sideBarController.isExpanded ? 0 : 0.5,
                        duration: Duration(milliseconds: 300),
                        child: IconButton(
                          onPressed: () {
                            widget.setState(() {
                              sideBarController.isExpanded = !sideBarController.isExpanded;
                            });
                          },
                          icon: Icon(widget.direction == Axis.horizontal ? Icons.arrow_upward : Icons.arrow_left, color: Colors.black38),
                        ),
                      ),
                    ),
                  ],
                ),

              Wrap(
                direction: widget.direction,
                children: List.generate(widget.settingsActions.length, (index) {
                  final action = widget.settingsActions[index];
                  return AppUiElements().animatedNavButton(
                    context: context,
                    widthOverride: action.sizeOverride,
                    heightOverride: action.sizeOverride,
                    onTap: () {
                      if (action.onTap != null) action.onTap!();
                    },
                    hoverAnimationController: settingsControllers[index],
                    lottieString: action.lottieStringAssetPath,
                    setState: widget.setState,
                    menuNameString: widget.settingsActions[index].name,
                    expandedMenuTitle: sideBarController.isExpanded,
                    isCompactView: sideBarController.isCompactDevice,
                    direction: widget.direction,
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
