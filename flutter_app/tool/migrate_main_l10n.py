# -*- coding: utf-8 -*-
"""One-shot migration: L10n/themeNotifier -> Provider AppSettings + AppLocalizations."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MAIN = ROOT / "lib" / "main.dart"


def snake_to_getter(key: str) -> str:
    if key == "language":
        return "languageLabel"
    if "_" not in key:
        return key
    parts = key.split("_")
    return parts[0] + "".join(p[:1].upper() + p[1:] for p in parts[1:])


def main() -> None:
    t = MAIN.read_text(encoding="utf-8")

    t = t.replace("import 'l10n/app_strings.dart';\n", "")
    extra_imports = """import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:master_chas/core/app_settings.dart';
import 'package:master_chas/core/app_themes.dart';
import 'package:master_chas/core/money_format.dart';
import 'package:master_chas/l10n/app_localizations.dart';
import 'package:master_chas/l10n/context_ext.dart';
import 'package:master_chas/l10n/catalog_access.dart';
"""
    if "package:provider/provider.dart" not in t:
        t = t.replace(
            "import 'package:flutter/services.dart';\n",
            "import 'package:flutter/services.dart';\n" + extra_imports,
        )

    t = re.sub(r"^final ValueNotifier<ThemeMode> themeNotifier =.*\n", "", t, flags=re.M)

    t = re.sub(
        r"  final savedTheme = StorageHelper\.getString\('app_theme'\);\n"
        r"  if \(savedTheme == 'dark'\) \{\n"
        r"    themeNotifier\.value = ThemeMode\.dark;\n"
        r"  \} else if \(savedTheme == 'light'\) \{\n"
        r"    themeNotifier\.value = ThemeMode\.light;\n"
        r"  \}\n"
        r"  L10n\.lang\.value = AppLang\.fromStorage\(StorageHelper\.getString\('app_language'\)\);\n\n",
        "  final appSettings = AppSettings();\n  await appSettings.load();\n\n",
        t,
    )

    t = t.replace(
        "runApp(const MasterChasApp());",
        "runApp(\n    ChangeNotifierProvider<AppSettings>.value(\n      value: appSettings,\n      child: const MasterChasApp(),\n    ),\n  );",
    )

    old_app = r"class MasterChasApp extends StatelessWidget \{[\s\S]*?^class GlobalState"
    new_app = r"""class MasterChasApp extends StatelessWidget {
  const MasterChasApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppSettings>();
    return MaterialApp(
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      debugShowCheckedModeBanner: false,
      locale: app.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      themeMode: app.themeMode,
      theme: AppThemes.light(null),
      darkTheme: AppThemes.dark(null),
      home: GlobalState.isLoggedIn ? const DashboardScreen() : const OnboardingScreen(),
    );
  }
}

class GlobalState"""
    t = re.sub(old_app, new_app, t, count=1, flags=re.M)

    def repl_tr(m: re.Match[str]) -> str:
        g = snake_to_getter(m.group(1))
        return f"context.l10n.{g}"

    t = re.sub(r"L10n\.tr\('([^']+)'\)", repl_tr, t)

    t = re.sub(
        r"  void _onUiLocale\(\) \{\s*if \(mounted\) setState\(\(\) \{\}\);\s*\}\s*\n",
        "",
        t,
    )
    t = re.sub(
        r"  void _onGlobalUi\(\) \{\s*if \(mounted\) setState\(\(\) \{\}\);\s*\}\s*\n",
        "",
        t,
    )
    t = re.sub(r"^\s*L10n\.lang\.addListener\(_onUiLocale\);\s*\n\s*themeNotifier\.addListener\(_onUiLocale\);\s*\n", "", t, flags=re.M)
    t = re.sub(r"^\s*L10n\.lang\.removeListener\(_onUiLocale\);\s*\n\s*themeNotifier\.removeListener\(_onUiLocale\);\s*\n", "", t, flags=re.M)
    t = re.sub(r"^\s*L10n\.lang\.addListener\(_onGlobalUi\);\s*\n\s*themeNotifier\.addListener\(_onGlobalUi\);\s*\n", "", t, flags=re.M)
    t = re.sub(r"^\s*L10n\.lang\.removeListener\(_onGlobalUi\);\s*\n\s*themeNotifier\.removeListener\(_onGlobalUi\);\s*\n", "", t, flags=re.M)

    t = t.replace("category.name", "context.l10n.categoryTitle(category.categoryKey)")
    t = t.replace("service.name", "context.l10n.serviceTitle(service.serviceKey)")
    t = t.replace("widget.service.name", "context.l10n.serviceTitle(widget.service.serviceKey)")

    t = t.replace(
        "Text('Услуга в \"${context.l10n.categoryTitle(category.categoryKey)}\"', style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),",
        "Text(context.l10n.serviceInCategory(context.l10n.categoryTitle(category.categoryKey)), style: GoogleFonts.inter(fontSize: 13, color: context.textSecondary)),",
    )

    t = t.replace(
        "_ServiceItemWidget(service: service, categoryName: category.name),",
        "_ServiceItemWidget(service: service, categoryName: context.l10n.categoryTitle(category.categoryKey)),",
    )

    MAIN.write_text(t, encoding="utf-8")
    print("migrate_main_l10n: done")


if __name__ == "__main__":
    main()
