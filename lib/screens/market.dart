import 'package:material_ui/material_ui.dart';

import '../players.dart';
import '../reveal.dart';
import '../sfx.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

/// Save coins and choose exactly who to sign.
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, required this.store});

  final Store store;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  Player? _signed;

  Future<void> _sign(Player player) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sign ${player.name}?'),
        content: Text('This costs ${player.price} coins.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not yet'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign'),
          ),
        ],
      ),
    );
    if (yes != true || !await widget.store.sign(player)) return;
    Sfx.play(Sound.cheer);
    if (!mounted) return;
    setState(() => _signed = player);
    await revealSigning(context, player, kits[widget.store.kit]);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final owned = store.owned;
    final kit = kits[store.kit];
    final players = [...transferMarket]..sort((a, b) => a.price - b.price);
    return Screen(
      title: 'Transfers',
      actions: [Coins(store.coins), const SizedBox(width: 8)],
      children: [
        Text(
          _signed == null
              ? 'Win coins in matches and training, then pick your stars.'
              : '${_signed!.name} has joined ${store.clubName}!',
          style: _signed == null ? body : headline.copyWith(color: gold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 14,
          children: [
            for (final player in players)
              SizedBox(
                width: 104,
                child: Column(
                  children: [
                    PlayerCard(player: player, kit: kit),
                    const SizedBox(height: 6),
                    if (owned.contains(player.name))
                      const Text('Signed!', style: body)
                    else
                      GameButton(
                        key: Key('sign-${player.name}'),
                        height: 44,
                        onPressed: store.coins >= player.price
                            ? () => _sign(player)
                            : null,
                        child: Coins(
                          player.price,
                          size: 18,
                          color: store.coins >= player.price
                              ? ink
                              : Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
