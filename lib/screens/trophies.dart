import 'package:material_ui/material_ui.dart';

import '../badges.dart';
import '../store.dart';
import '../theme.dart';

class TrophiesScreen extends StatelessWidget {
  const TrophiesScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final earned = earnedBadges(store);
    return Screen(
      title: 'Trophy cabinet',
      children: [
        Icon(
          Icons.emoji_events,
          size: 90,
          color: store.trophies > 0 ? gold : Colors.white30,
        ),
        Text(
          'League titles: ${store.trophies}',
          style: headline,
          textAlign: TextAlign.center,
        ),
        Text(
          '${earned.length} of ${badges.length} badges',
          style: body,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        for (final badge in badges)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Panel(
              padding: 10,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: earned.contains(badge.name)
                        ? gold
                        : Colors.white12,
                    child: Icon(
                      earned.contains(badge.name) ? badge.icon : Icons.lock,
                      color: earned.contains(badge.name) ? ink : Colors.white54,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badge.name,
                          style: headline.copyWith(fontSize: 19),
                        ),
                        Text(badge.how, style: body.copyWith(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
