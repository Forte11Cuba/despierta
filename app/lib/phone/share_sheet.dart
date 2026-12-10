// La hoja **Compartir** del sistema (specs/06-the-plaza.md §7.12, punto 6): las mensajerías
// instaladas y sus conversaciones. Al elegir una, el texto queda escrito en esa conversación, sin
// enviar (cuenta igual que Pegar). Las mensajerías que la historia no abre en el capítulo salen en
// la lista, pero no se abren.

import 'package:flutter/material.dart';

import '../engine/model.dart' show AwaitKind;
import '../engine/story_engine.dart';
import 'app_icons.dart';
import 'guide_ring.dart';
import 'theme.dart';
import 'ui_strings.dart';

Future<void> showShareSheet(BuildContext context, StoryEngine e, String text) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: const Color(0xFF1E2128),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
  builder: (context) => _ShareSheet(e: e, text: text),
);

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({required this.e, required this.text});

  final StoryEngine e;
  final String text;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  /// La mensajería elegida; null: la lista de mensajerías.
  String? _app;

  @override
  Widget build(BuildContext context) {
    final e = widget.e;
    final targets = e.shareTargets;
    final expected = e.pasteChat;
    final guide = e.awaits(AwaitKind.copyLnAddress) || e.awaits(AwaitKind.paste);
    final chats = targets.where((t) => t.app == _app).firstOrNull?.chats;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          key: const ValueKey('share-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(
                _app == null ? UiStrings.shareTitle : (UiStrings.appNames[_app] ?? ''),
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                children: [
                  if (chats == null)
                    for (final t in targets)
                      GuideRing(
                        color: DColors.orange,
                        active: guide && t.chats.any((c) => c.key == expected),
                        shape: BoxShape.rectangle,
                        radius: 12,
                        child: ListTile(
                          key: ValueKey('share-app-${t.app}'),
                          leading: AppIcon(t.app, size: 36),
                          title: Text(UiStrings.appNames[t.app] ?? '', style: const TextStyle(color: Colors.white)),
                          onTap: () => setState(() => _app = t.app),
                        ),
                      )
                  else if (chats.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(UiStrings.shareNoChats, style: TextStyle(color: Colors.white70)),
                    )
                  else
                    for (final c in chats)
                      GuideRing(
                        color: DColors.orange,
                        active: guide && c.key == expected,
                        shape: BoxShape.rectangle,
                        radius: 12,
                        child: ListTile(
                          key: ValueKey('share-chat-${e.conversationTitle(c)}'),
                          leading: const Icon(Icons.chat_bubble_outline, color: Colors.white70),
                          title: Text(e.conversationTitle(c), style: const TextStyle(color: Colors.white)),
                          onTap: () {
                            if (e.shareTo(c.key, widget.text)) Navigator.of(context).pop();
                          },
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
