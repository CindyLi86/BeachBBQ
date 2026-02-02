import 'package:flutter/material.dart';
import 'difficulty_selection_overlay.dart';
import 'rules_panel.dart';
import 'shop_panel.dart';
import 'settings_panel.dart';
import 'about_panel.dart';
import '../models/game_settings.dart';
import '../models/level_progress.dart';

class MainMenuScreen extends StatelessWidget {
  final GameSettings settings;
  final LevelProgress levelProgress;
  
  const MainMenuScreen({
    super.key,
    required this.settings,
    required this.levelProgress,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.orange.shade300,
              Colors.orange.shade600,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 60),
              // Title
              const Text(
                'BBQ Master',
                style: TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(3, 3),
                      blurRadius: 8,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 80),
              // Menu Buttons
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _MenuButton(
                        label: 'Start',
                        icon: Icons.play_arrow,
                        onPressed: () {
                          _showDifficultySelection(context);
                        },
                      ),
                      const SizedBox(height: 20),
                      _MenuButton(
                        label: 'Rules',
                        icon: Icons.help_outline,
                        onPressed: () {
                          _showRulesPanel(context);
                        },
                      ),
                      const SizedBox(height: 20),
                      _MenuButton(
                        label: 'Shop',
                        icon: Icons.shopping_cart,
                        subtitle: 'coming soon',
                        onPressed: () {
                          _showShopPanel(context);
                        },
                      ),
                      const SizedBox(height: 20),
                      _MenuButton(
                        label: 'Settings',
                        icon: Icons.settings,
                        onPressed: () {
                          _showSettingsPanel(context);
                        },
                      ),
                      const SizedBox(height: 20),
                      _MenuButton(
                        label: 'About',
                        icon: Icons.info_outline,
                        onPressed: () {
                          _showAboutPanel(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Version Footer
              const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDifficultySelection(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => DifficultySelectionOverlay(
        levelProgress: levelProgress,
      ),
    );
  }

  void _showRulesPanel(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const RulesPanel(),
    );
  }

  void _showShopPanel(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const ShopPanel(),
    );
  }

  void _showSettingsPanel(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => SettingsPanel(settings: settings),
    );
  }

  void _showAboutPanel(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const AboutPanel(),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? subtitle;
  final VoidCallback onPressed;

  const _MenuButton({
    required this.label,
    required this.icon,
    this.subtitle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 70,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.brown.shade700,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 30),
            const SizedBox(width: 15),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

