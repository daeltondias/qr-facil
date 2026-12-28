import 'package:material_ui/material_ui.dart';

import '../data/app_store.dart';
import '../models/qr_payload.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

/// Lista o histórico completo ou somente os favoritos.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    required this.store,
    this.favoritesOnly = false,
    super.key,
  });

  final AppStore store;
  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: favoritesOnly ? 'Favoritos' : 'Histórico',
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final entries = favoritesOnly ? store.favorites : store.entries;
          if (entries.isEmpty) {
            return EmptyState(
              icon: favoritesOnly
                  ? Icons.favorite_border_rounded
                  : Icons.history_rounded,
              message: favoritesOnly
                  ? 'Toque no coração de um código para guardá-lo aqui.'
                  : 'Os códigos que você ler ou criar aparecem aqui.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final day = dayLabel(entry.createdAt);
              final newDay =
                  index == 0 || dayLabel(entries[index - 1].createdAt) != day;

              return Column(
                key: ValueKey(entry.id),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (newDay)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(day, textAlign: TextAlign.center),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _tile(context, entry),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, QrEntry entry) {
    final type = detectType(entry.content);
    final origin = entry.source == EntrySource.scanned ? 'Lido' : 'Criado';

    return Dismissible(
      key: ValueKey('swipe-${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFFDEDE7),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.deepOrange,
        ),
      ),
      onDismissed: (_) => _delete(context, entry),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
          leading: TypeBadge(type),
          title: Text(
            type.label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${summarize(entry.content)}\n$origin às ${_time(entry.createdAt)}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ResultScreen(store: store, entry: entry),
            ),
          ),
          trailing: PopupMenuButton<VoidCallback>(
            tooltip: 'Opções',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => store.toggleFavorite(entry),
                child: Text(
                  entry.favorite ? 'Remover dos favoritos' : 'Favoritar',
                ),
              ),
              PopupMenuItem(
                value: () => _delete(context, entry),
                child: const Text('Excluir'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _delete(BuildContext context, QrEntry entry) {
    final messenger = ScaffoldMessenger.of(context);
    store.remove(entry);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Item excluído.'),
          persist: false,
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => store.restore(entry),
          ),
        ),
      );
  }
}

String _two(int value) => value.toString().padLeft(2, '0');

String _time(DateTime date) => '${_two(date.hour)}:${_two(date.minute)}';

String dayLabel(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  bool sameDay(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  if (sameDay(today)) return 'Hoje';
  if (sameDay(DateTime(today.year, today.month, today.day - 1))) return 'Ontem';
  return '${_two(date.day)}/${_two(date.month)}/${date.year}';
}
