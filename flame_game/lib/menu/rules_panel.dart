import 'package:flutter/material.dart';

class RulesPanel extends StatelessWidget {
  const RulesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        decoration: BoxDecoration(
          color: Colors.brown.shade50,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.brown.shade700,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Game Rules',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RuleSection(
                      icon: Icons.restaurant_menu,
                      title: 'Objective',
                      content:
                          'Cook delicious BBQ dishes and serve them to hungry customers. Complete orders before time runs out to earn coins and unlock new levels!',
                    ),
                    const SizedBox(height: 20),
                    _RuleSection(
                      icon: Icons.local_fire_department,
                      title: 'Cooking',
                      content:
                          '• Drag raw meat from the left panel onto the grill\n'
                          '• Tap meat to flip it when ready\n'
                          '• Watch the cooking status carefully\n'
                          '• Don\'t let it burn!',
                    ),
                    const SizedBox(height: 20),
                    _RuleSection(
                      icon: Icons.water_drop,
                      title: 'Sauces',
                      content:
                          '• Drag cooked meat to sauce bottles on the right\n'
                          '• Match the sauce with customer orders\n'
                          '• BBQ, Teriyaki, or Hot sauce available',
                    ),
                    const SizedBox(height: 20),
                    _RuleSection(
                      icon: Icons.dinner_dining,
                      title: 'Serving',
                      content:
                          '• Drag the finished dish to the plate\n'
                          '• The game will automatically match it with orders\n'
                          '• Serve quickly for bonus points!',
                    ),
                    const SizedBox(height: 20),
                    _RuleSection(
                      icon: Icons.delete,
                      title: 'Trash',
                      content:
                          '• Made a mistake? Drag meat to the trash can\n'
                          '• Burned or wrong items can be discarded',
                    ),
                    const SizedBox(height: 20),
                    _RuleSection(
                      icon: Icons.stars,
                      title: 'Scoring',
                      content:
                          '• Perfect orders earn maximum coins\n'
                          '• Good timing = bonus points\n'
                          '• Complete all orders to win the level',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _RuleSection({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.orange.shade400,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                content,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.brown.shade700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

