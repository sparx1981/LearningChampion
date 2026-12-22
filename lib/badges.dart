import 'package:material_ui/material_ui.dart';

import 'players.dart';
import 'store.dart';

class AwardBadge {
  const AwardBadge(this.name, this.how, this.icon, this.earned);

  final String name;
  final String how;
  final IconData icon;
  final bool Function(Store) earned;
}

final badges = [
  AwardBadge(
    'First whistle',
    'Play a match',
    Icons.sports,
    (s) => s.played >= 1,
  ),
  AwardBadge('Winner', 'Win a match', Icons.thumb_up, (s) => s.wins >= 1),
  AwardBadge(
    'Ten out of ten',
    'Get every training answer right',
    Icons.star,
    (s) => s.perfects >= 1,
  ),
  AwardBadge(
    'Training machine',
    'Get 10 out of 10 five times',
    Icons.bolt,
    (s) => s.perfects >= 5,
  ),
  AwardBadge(
    'Brick wall',
    'Win without letting in a goal',
    Icons.shield,
    (s) => s.cleanSheets >= 1,
  ),
  AwardBadge(
    'Goal getter',
    'Meet your weekly learning goal',
    Icons.calendar_month,
    (s) => s.goodWeeks >= 1,
  ),
  AwardBadge(
    'Cup winner',
    'Win a Cup Final',
    Icons.wine_bar,
    (s) => s.cups >= 1,
  ),
  AwardBadge(
    'Cup legend',
    'Win 5 Cup Finals',
    Icons.workspace_premium,
    (s) => s.cups >= 5,
  ),
  AwardBadge(
    'New signing',
    'Sign a player',
    Icons.person_add,
    (s) => transferMarket.any((p) => s.owned.contains(p.name)),
  ),
  AwardBadge(
    'Golden team',
    'Have 5 gold players',
    Icons.auto_awesome,
    (s) => s.squad.every((Player p) => p.rating >= 80),
  ),
  AwardBadge(
    'Ten wins',
    'Win 10 matches',
    Icons.military_tech,
    (s) => s.wins >= 10,
  ),
  AwardBadge(
    'Going up',
    'Win promotion',
    Icons.trending_up,
    (s) => s.season.division >= 1,
  ),
  AwardBadge(
    'Champions',
    'Finish top of a league',
    Icons.emoji_events,
    (s) => s.trophies >= 1,
  ),
];

Set<String> earnedBadges(Store store) => {
  for (final badge in badges)
    if (badge.earned(store)) badge.name,
};
