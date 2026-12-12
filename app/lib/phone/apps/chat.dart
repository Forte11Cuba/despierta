import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/model.dart';
import '../../engine/story_engine.dart';

import '../../bitcoin_apps/maranon/voucher_view.dart';
import '../../bitcoin_apps/naranjita/address_view.dart';
import '../app_icons.dart';
import '../guide_ring.dart';
import '../theme.dart';
import '../ui_strings.dart';
import 'barter_chat_view.dart';
import 'chat_extras.dart';
import 'tuzona_details.dart' show TzTransferDetails;
import '../../engine/tuzona_state.dart' show time12;

/// Aspecto de cada app de mensajería. Ninguna copia una app real.
class ChatStyle {
  const ChatStyle({
    required this.bar,
    required this.barText,
    required this.background,
    required this.listBackground,
    required this.listText,
    required this.listMuted,
    required this.incoming,
    required this.incomingText,
    required this.outgoing,
    required this.outgoingText,
    required this.systemText,
    required this.pattern,
    required this.inputBar,
  });

  final Color bar, barText, background, listBackground, listText, listMuted;
  final Color incoming, incomingText, outgoing, outgoingText, systemText;

  /// Color de los dibujitos del fondo de la conversación (null: liso).
  final Color? pattern;

  /// Barra de escritura decorativa (el jugador no escribe: elige opciones).
  final bool inputBar;

  /// TeVeoTodus: a juego con su logo. Rojo intenso, blanco y negro; sin naranja.
  static const teveotodus = ChatStyle(
    bar: DColors.tvtRed,
    barText: Colors.white,
    background: DColors.tvtBg,
    listBackground: Colors.white,
    listText: DColors.tvtText,
    listMuted: DColors.tvtMuted,
    incoming: DColors.tvtTheirs,
    incomingText: DColors.tvtText,
    outgoing: DColors.tvtMine,
    outgoingText: DColors.tvtText,
    systemText: DColors.tvtMuted,
    pattern: DColors.tvtPattern,
    inputBar: true,
  );

  /// Susurro: sobria y oscura, sin ruido.
  static const susurro = ChatStyle(
    bar: DColors.susBar,
    barText: DColors.susText,
    background: DColors.susBg,
    listBackground: DColors.susBg,
    listText: DColors.susText,
    listMuted: DColors.susMuted,
    incoming: DColors.susBubble,
    incomingText: DColors.susText,
    outgoing: Color(0xFF3A4046),
    outgoingText: DColors.susText,
    systemText: DColors.susMuted,
    pattern: null,
    inputBar: false,
  );

  /// Mensajes (SMS, script.md §2.11): la app del sistema, gris azulada y de solo lectura.
  static const messages = ChatStyle(
    bar: Color(0xFF37474F),
    barText: Colors.white,
    background: Color(0xFFF2F4F5),
    listBackground: Colors.white,
    listText: DColors.tvtText,
    listMuted: DColors.tvtMuted,
    incoming: Color(0xFFE3E7EA),
    incomingText: DColors.tvtText,
    outgoing: Color(0xFFCFE3F0),
    outgoingText: DColors.tvtText,
    systemText: DColors.tvtMuted,
    pattern: Color(0x00000000),
    inputBar: false,
  );

  static ChatStyle of(String app) => switch (app) {
    'susurro' => susurro,
    'messages' => messages,
    _ => teveotodus,
  };
}

/// Una mensajería: lista de chats o conversación abierta (script.md §2.2).
class ChatApp extends StatefulWidget {
  const ChatApp({super.key, required this.engine, required this.app});

  final StoryEngine engine;
  final String app;

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> {
  @override
  Widget build(BuildContext context) {
    final e = widget.engine;
    final style = ChatStyle.of(widget.app);
    final conv = e.conversation(e.openChatKey);
    // La mini viñeta de entrega del trueque, a pantalla completa (script.md §12.3.1).
    if (e.barter?.handover != null) return HandoverView(key: const ValueKey('handover'), engine: e);
    // Capítulo 7: la llamada en curso, a pantalla completa (script.md §7.4), y Contactos.
    if (e.callWith != null) return CallScreen(key: const ValueKey('call'), engine: e);
    if (conv == null && e.contactsOpen) {
      return ContactsView(engine: e, app: widget.app, bar: style.bar, barText: style.barText);
    }
    if (conv != null) return _ConversationView(engine: e, conv: conv, style: style);
    if (e.aliasFormOpen && widget.app == 'susurro') return AddByAlias(engine: e);
    return _ChatList(engine: e, app: widget.app, style: style, onAdd: widget.app == 'susurro' ? e.openAliasForm : null);
  }
}

class _ChatList extends StatelessWidget {
  const _ChatList({required this.engine, required this.app, required this.style, this.onAdd});

  final StoryEngine engine;
  final String app;
  final ChatStyle style;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final chats = engine.conversations(app);
    final highlightAdd = engine.awaits(AwaitKind.alias);
    return Material(
      color: style.listBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: style.bar,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                AppIcon(app, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    UiStrings.appNames[app] ?? '',
                    style: TextStyle(color: style.barText, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                // Contactos (capítulo 7): para abrir a alguien y llamarle.
                if (app == 'teveotodus')
                  IconButton(
                    key: const ValueKey('chat-contacts'),
                    tooltip: UiStrings.contacts,
                    icon: Icon(Icons.contacts, color: style.barText),
                    onPressed: () => engine.showContacts(true),
                  ),
              ],
            ),
          ),
          // Sin conversaciones (Mensajes antes del capítulo 7, script.md §2.11): un aviso discreto en
          // el centro, como la app de SMS de un teléfono recién estrenado.
          if (chats.isEmpty && onAdd == null)
            Expanded(
              child: Center(
                key: const ValueKey('chat-list-empty'),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 56, color: style.listMuted.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text(UiStrings.chatsEmpty, style: TextStyle(color: style.listMuted, fontSize: 16)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: chats.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, indent: 72, color: style.listMuted.withValues(alpha: 0.2)),
                itemBuilder: (context, i) {
                  final c = chats[i];
                  // Mientras el guion espera `paste`, se resalta la conversación donde se pega.
                  final target = engine.awaits(AwaitKind.paste) && engine.pasteChat == c.key;
                  return ListTile(
                    key: ValueKey('chat-${c.key}'),
                    leading: GuideRing(
                      active: target,
                      padding: const EdgeInsets.all(3),
                      child: _Avatar(
                        conv: c,
                        style: style,
                        size: 40,
                        sign: engine.signOf(c.name),
                        icon: engine.iconOf(c.name),
                        hooked: engine.isHooked(c.name),
                      ),
                    ),
                    title: Text(
                      engine.conversationTitle(c),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: style.listText, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      engine.conversationPreview(c),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: style.listMuted),
                    ),
                    onTap: () => engine.openChat(c.key),
                  );
                },
              ),
            ),
          if (onAdd != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                key: const ValueKey('susurro-add'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: style.listText,
                  side: BorderSide(color: highlightAdd ? style.listText : style.listMuted, width: highlightAdd ? 2 : 1),
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text(UiStrings.addByAlias),
                onPressed: onAdd,
              ),
            ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.conv,
    required this.style,
    required this.size,
    this.sign,
    this.icon,
    this.hooked = false,
  });

  /// El anzuelo de los Agentes (script.md §2.16).
  final bool hooked;

  /// Avatar que es el icono de una app (`phone.contacts[].icon`, script.md §2.1.1).
  final String? icon;

  final Conversation conv;
  final ChatStyle style;
  final double size;

  /// Seña del vecino (`phone.contacts`): su avatar. Sin seña, el genérico.
  final String? sign;

  @override
  Widget build(BuildContext context) {
    if (conv.app == 'susurro' && conv.contact == 'guide') return AppIcon('faro', size: size);
    if (icon != null) {
      return withHook(
        ClipOval(child: AppIcon(icon!, size: size)),
        hooked: hooked,
        size: size,
      );
    }
    // Icono de grupo solo en los grupos; un chat con una persona lleva avatar de persona.
    final group = conv.isGroup;
    final light = style.pattern != null;
    final generic = CircleAvatar(
      radius: size / 2,
      backgroundColor: light ? const Color(0xFFE2E2E2) : DColors.susBubble,
      child: Icon(
        group ? Icons.groups : Icons.person,
        size: size * 0.55,
        color: light ? const Color(0xFF8A8A8A) : DColors.susMuted,
      ),
    );
    return group
        ? generic
        : withHook(
            SignAvatar(sign: sign, size: size, fallback: generic),
            hooked: hooked,
            size: size,
          );
  }
}

class _ConversationView extends StatelessWidget {
  const _ConversationView({required this.engine, required this.conv, required this.style});

  final StoryEngine engine;
  final Conversation conv;
  final ChatStyle style;

  @override
  Widget build(BuildContext context) {
    // Un chat de ambiente es de solo lectura: su `preview` y, después, lo que llegue por `from`.
    final msgs = [
      if (conv.preview != null)
        ChatMessage(serial: -1, speaker: '', speakerName: '', text: conv.preview!, sender: conv.previewSender),
      ...conv.messages,
    ];
    final reversed = msgs.reversed.toList();
    final here = conv.key == engine.openChatKey;
    final pasting = here && (engine.canPaste || (engine.composer != null && conv.key == engine.storyChat));
    final neighbor = engine.barterNeighborIn(conv);
    final blocked = engine.isBlocked(conv.name);
    final showInput = style.inputBar && engine.choices == null && !pasting && neighbor == null && !blocked;
    final number = engine.numberOf(conv.name);
    final person = conv.name != null && !conv.isGroup && conv.app == 'teveotodus';
    final blockable = engine.canBlock(conv) && conv.app != 'susurro';
    final b = engine.barter;

    Widget list = ListView.builder(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      itemCount: reversed.length,
      itemBuilder: (context, i) {
        final m = reversed[i];
        final sender = m.sender;
        final canOpen = sender != null && engine.isBarterNeighborName(sender, conv.app);
        return _Bubble(
          m: m,
          style: style,
          sign: engine.signOf(sender),
          owner: sender ?? conv.name ?? '',
          onTap: canOpen ? () => engine.openPrivate(sender) : null,
          guide: canOpen && b != null && !b.openedPrivate,
          // Capítulo 5 (script.md §7.2): el enlace de una mint y el vale sobre la foto.
          mintUrl: m.mintLink == null ? null : engine.chapter.maranon?.mint(m.mintLink!)?.url,
          onMintLink: m.mintLink == null
              ? null
              : () {
                  if (!engine.openMintLink(m.mintLink!)) {
                    ScaffoldMessenger.maybeOf(context)
                      ?..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(content: Text(UiStrings.mrInstallFirst)));
                  }
                },
          guideLink: m.mintLink != null && engine.awaits(AwaitKind.addMint),
          voucher: m.voucher == null ? null : engine.voucherDrawing(m.voucher!),
          engine: engine,
        );
      },
    );
    if (style.pattern != null) {
      list = CustomPaint(painter: _DoodlePattern(style.pattern!), isComplex: true, child: list);
    }

    return ColoredBox(
      color: style.background,
      child: Column(
        children: [
          Container(
            color: style.bar,
            padding: const EdgeInsets.fromLTRB(4, 6, 12, 6),
            child: Row(
              children: [
                // Vuelve a la lista de chats. Con el mismo aro naranja que Atrás cuando el guion
                // espera otra app (primero a la lista, después al inicio).
                _BarBack(color: style.barText, highlighted: engine.suggestsBack, onPressed: engine.goBack),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        engine.conversationTitle(conv),
                        style: TextStyle(color: style.barText, fontSize: 17, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      // El número del contacto (script.md §2.16), si lo tiene y no es su nombre.
                      if (number != null && number != conv.name)
                        Text(
                          number,
                          key: const ValueKey('chat-number'),
                          style: TextStyle(color: style.barText.withValues(alpha: 0.8), fontSize: 12.5),
                        ),
                    ],
                  ),
                ),
                // **Llamar** (script.md §7.4), con el aro naranja cuando la historia espera esta llamada.
                if (person)
                  GuideRing(
                    active: engine.awaits(AwaitKind.call) && engine.pendingAwait!.value == conv.name,
                    padding: EdgeInsets.zero,
                    child: IconButton(
                      key: const ValueKey('chat-call'),
                      tooltip: UiStrings.call,
                      icon: Icon(Icons.call, color: style.barText),
                      onPressed: () => callOrSay(context, engine, conv.name!),
                    ),
                  ),
                if (style.pattern == null) ...[
                  Icon(Icons.lock_outline, color: style.barText.withValues(alpha: 0.4), size: 16),
                  const SizedBox(width: 10),
                ],
                _Avatar(
                  conv: conv,
                  style: style,
                  size: 36,
                  sign: engine.signOf(conv.name),
                  icon: engine.iconOf(conv.name),
                  hooked: engine.isHooked(conv.name),
                ),
                if (blockable && !blocked)
                  _ChatMenu(
                    color: style.barText,
                    guide: engine.awaits(AwaitKind.block) && engine.pendingAwait!.value == conv.name,
                    onBlock: () => confirmBlock(context, engine, conv),
                  ),
              ],
            ),
          ),
          Expanded(child: RepaintBoundary(child: list)),
          if (pasting) _Composer(engine: engine, style: style),
          if (neighbor != null) BarterBar(engine: engine, neighbor: neighbor),
          if (showInput) const _InputBar(),
          if (blocked)
            Container(
              key: const ValueKey('chat-blocked'),
              width: double.infinity,
              color: style.background,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Text(
                UiStrings.blocked,
                textAlign: TextAlign.center,
                style: TextStyle(color: style.systemText, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }
}

/// Los tres puntos del chat: **Bloquear** (capítulo 7).
class _ChatMenu extends StatelessWidget {
  const _ChatMenu({required this.color, required this.onBlock, this.guide = false});

  final Color color;
  final VoidCallback onBlock;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    return GuideRing(
      active: guide,
      padding: const EdgeInsets.all(2),
      child: PopupMenuButton<String>(
        key: const ValueKey('chat-menu'),
        tooltip: UiStrings.moreOptions,
        icon: Icon(Icons.more_vert, color: color),
        onSelected: (_) => onBlock(),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'block', key: ValueKey('chat-menu-block'), child: Text(UiStrings.blockMenu)),
        ],
      ),
    );
  }
}

/// Caja de texto para pegar la dirección (script.md §6): **Pegar** pone lo copiado sin enviarlo,
/// con el principio y el final destacados; la caja es de solo lectura y **Enviar** lo manda.
class _Composer extends StatelessWidget {
  const _Composer({required this.engine, required this.style});

  final StoryEngine engine;
  final ChatStyle style;

  @override
  Widget build(BuildContext context) {
    final text = engine.composer;
    final dark = style.pattern == null;
    return Container(
      key: const ValueKey('chat-composer'),
      color: style.bar,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: dark ? DColors.susBubble : Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.centerLeft,
              child: text == null
                  ? GuideRing(
                      active: engine.canPaste,
                      shape: BoxShape.rectangle,
                      radius: 16,
                      child: TextButton.icon(
                        key: const ValueKey('chat-paste'),
                        onPressed: engine.canPaste ? engine.paste : null,
                        icon: const Icon(Icons.content_paste),
                        label: const Text(UiStrings.tzPaste),
                        style: TextButton.styleFrom(foregroundColor: dark ? DColors.susText : DColors.tvtText),
                      ),
                    )
                  : ConstrainedBox(
                      // Una factura es larga: la caja enseña el final, que es lo que se compara.
                      constraints: const BoxConstraints(maxHeight: 112),
                      child: SingleChildScrollView(
                        reverse: true,
                        // Una dirección Lightning es corta y se lee entera: sin grupos (script.md §6).
                        child: text.contains('@')
                            ? Text(
                                text,
                                key: const ValueKey('chat-composer-ln-address'),
                                style: TextStyle(color: dark ? Colors.white : Colors.black, fontSize: 15),
                              )
                            : AddressText(
                                text,
                                color: dark ? DColors.susMuted : DColors.tvtMuted,
                                highlight: dark ? Colors.white : Colors.black,
                                fontSize: 14,
                                textAlign: TextAlign.left,
                                startGroups: text.startsWith('ln') ? 0 : highlightedStart,
                              ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 6),
          GuideRing(
            active: engine.canSend,
            padding: const EdgeInsets.all(2),
            child: IconButton(
              key: const ValueKey('chat-send'),
              tooltip: UiStrings.send,
              onPressed: engine.canSend ? engine.send : null,
              icon: Icon(Icons.send, color: engine.canSend ? DColors.orange : style.systemText),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarBack extends StatelessWidget {
  const _BarBack({required this.color, required this.highlighted, required this.onPressed});

  final Color color;
  final bool highlighted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GuideRing(
      active: highlighted,
      fill: true,
      strokeWidth: 2,
      padding: const EdgeInsets.all(2),
      child: IconButton(
        key: const ValueKey('chat-back'),
        tooltip: UiStrings.back,
        // Sin VisualDensity.compact: con ella la zona tocable se quedaba en 40 dp (recorrido de
        // pantallas, 10 dic 2026). 48 dp como pide Android.
        icon: Icon(Icons.arrow_back, color: color),
        onPressed: onPressed,
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.m,
    required this.style,
    this.sign,
    this.owner = '',
    this.onTap,
    this.guide = false,
    this.mintUrl,
    this.onMintLink,
    this.guideLink = false,
    this.voucher,
    this.engine,
  });

  final StoryEngine? engine;
  final String? mintUrl;
  final VoidCallback? onMintLink;
  final bool guideLink;
  final VoucherDrawing? voucher;

  final ChatMessage m;
  final ChatStyle style;

  /// Seña de quien escribe en el grupo (mini avatar junto al nombre).
  final String? sign;

  /// Quién publica la foto (elige la superficie).
  final String owner;

  /// Tocar una publicación de un vecino del trueque abre su privado (script.md §7.1).
  final VoidCallback? onTap;
  final bool guide;

  @override
  Widget build(BuildContext context) {
    if (m.isSeparator) {
      return Padding(
        key: ValueKey('separator-${m.serial}'),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 30),
        child: Divider(color: style.systemText.withValues(alpha: 0.5), thickness: 1),
      );
    }
    if (m.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Center(
          child: Text(
            m.text,
            textAlign: TextAlign.center,
            style: TextStyle(color: style.systemText, fontSize: 12.5),
          ),
        ),
      );
    }
    final mine = m.speaker == 'player';
    // Pulsación larga: copia el texto del mensaje, como en cualquier mensajería (así la tarjeta de
    // Yunior se pega en TuZona sin teclear 16 cifras, spec §4.3).
    final bubble = GestureDetector(
      key: ValueKey('bubble-${m.serial}'),
      onTap: onTap,
      onLongPress: () => copyMessage(context, m.text),
      child: _bubble(mine),
    );
    return onTap == null
        ? bubble
        : Align(
            alignment: Alignment.centerLeft,
            child: tappablePost(active: guide, child: bubble),
          );
  }

  Widget _bubble(bool mine) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 280),
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: mine ? style.outgoing : style.incoming,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(14),
                topRight: const Radius.circular(14),
                bottomLeft: Radius.circular(mine ? 14 : 3),
                bottomRight: Radius.circular(mine ? 3 : 14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // En los grupos, quién escribe: arriba, en negrita y en color.
                if (!mine && m.sender != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (sign != null) ...[
                          SignAvatar(
                            sign: sign,
                            size: 20,
                            fallback: const Icon(Icons.person, size: 18, color: Color(0xFF8A8A8A)),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          m.sender!,
                          style: TextStyle(
                            color: senderColor(m.sender!, dark: style.pattern == null),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (m.forwarded != null && engine != null) ForwardedHeader(engine: engine!, forwarded: m.forwarded!),
                if (m.screenshot != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, top: 2),
                    child: AppScreenshot(shot: m.screenshot!),
                  ),
                // El comprobante fuera de Mostrón (capítulo 7, script.md §2.15): la captura que
                // dibuja el motor.
                if (m.receipt != null && engine != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, top: 2),
                    child: SizedBox(
                      width: 230,
                      child: TzTransferDetails(
                        key: ValueKey('receipt-${m.serial}'),
                        compact: true,
                        amount: m.receiptCup ?? 0,
                        date: engine!.tzDate('hoy'),
                        time: time12(m.receiptAt ?? '0:00'),
                        op: m.receipt!.op,
                        toCard: m.receipt!.card,
                        bank: m.receipt!.bank,
                        fromName: m.receipt!.fromName,
                        fromCard: m.receipt!.fromCard,
                      ),
                    ),
                  ),
                if (m.photo != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, top: 2),
                    child: voucher == null
                        ? KitPhoto(item: m.photo!, surface: m.surface, owner: mine ? 'yo' : owner)
                        : Stack(
                            alignment: Alignment.center,
                            children: [
                              KitPhoto(item: m.photo!, surface: m.surface, owner: mine ? 'yo' : owner),
                              VoucherPaper(
                                key: ValueKey('photo-voucher-${voucher!.id}'),
                                voucher: voucher!,
                                width: 150,
                                shadow: true,
                              ),
                            ],
                          ),
                  ),
                Text(
                  m.text,
                  style: TextStyle(color: mine ? style.outgoingText : style.incomingText, fontSize: 15.5, height: 1.3),
                ),
                if (m.link != null && engine != null)
                  GuideRing(
                    active: engine!.awaits(AwaitKind.browser) && engine!.pendingAwait!.value == m.link,
                    shape: BoxShape.rectangle,
                    radius: 6,
                    child: InkWell(
                      key: ValueKey('chat-link-${m.link}'),
                      onTap: () => engine!.openUrl(m.link!),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          m.link!,
                          style: const TextStyle(
                            color: Color(0xFF1565C0),
                            decoration: TextDecoration.underline,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (mintUrl != null)
                  GuideRing(
                    active: guideLink,
                    shape: BoxShape.rectangle,
                    radius: 6,
                    child: InkWell(
                      key: ValueKey('mint-link-${m.mintLink}'),
                      onTap: onMintLink,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          mintUrl!,
                          style: const TextStyle(
                            color: Color(0xFF1565C0),
                            decoration: TextDecoration.underline,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Marca de enviado debajo de los mensajes propios (sin hora: el guion no la da).
          // Sin datos, el reloj de "sin enviar" (script.md §2.7); al volver, la doble marca.
          if (mine)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 4),
              child: Icon(
                m.pending ? Icons.schedule : m.delivery == 'sent' ? Icons.done : Icons.done_all,
                key: ValueKey('msg-${m.pending ? 'pending' : 'sent'}-${m.serial}'),
                size: 13,
                color: style.systemText,
              ),
            ),
        ],
      ),
    );
  }
}

/// Copia [text] al portapapeles y avisa con "Copiado".
Future<void> copyMessage(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  await Clipboard.setData(ClipboardData(text: text));
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text(UiStrings.copied), duration: Duration(milliseconds: 1200)));
}

/// Color del nombre de quien escribe en un grupo: siempre el mismo para el mismo nombre. Sin
/// naranja (en el canon, el naranja es lo que guía).
Color senderColor(String name, {required bool dark}) {
  const light = [Color(0xFFC2185B), Color(0xFF1565C0), Color(0xFF2E7D32), Color(0xFF6A1B9A), Color(0xFF00838F)];
  const onDark = [Color(0xFFF48FB1), Color(0xFF90CAF9), Color(0xFFA5D6A7), Color(0xFFCE93D8), Color(0xFF80DEEA)];
  final i = name.codeUnits.fold(0, (a, b) => a + b) % light.length;
  return dark ? onDark[i] : light[i];
}

/// Barra de escritura de TeVeoTodus. Decorativa: el jugador no escribe libre, elige opciones.
class _InputBar extends StatelessWidget {
  const _InputBar();

  @override
  Widget build(BuildContext context) {
    const icon = Color(0xFF8A8A8A);
    return ExcludeSemantics(
      child: Container(
        color: DColors.tvtBg,
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
                child: const Row(
                  children: [
                    Icon(Icons.sentiment_satisfied_alt, color: icon, size: 22),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(UiStrings.messageHint, style: TextStyle(color: icon, fontSize: 15)),
                    ),
                    Icon(Icons.attach_file, color: icon, size: 21),
                    SizedBox(width: 10),
                    Icon(Icons.photo_camera_outlined, color: icon, size: 21),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            const CircleAvatar(
              radius: 22,
              backgroundColor: DColors.tvtRed,
              child: Icon(Icons.mic, color: Colors.white, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fondo de TeVeoTodus: dibujitos simples en rosa pálido (círculos, corazones y estrellas
/// de trazo fino). Se pinta una vez y se reutiliza (RepaintBoundary): no pesa.
class _DoodlePattern extends CustomPainter {
  _DoodlePattern(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..isAntiAlias = true;
    const step = 56.0;
    var row = 0;
    for (var y = 18.0; y < size.height; y += step, row++) {
      var col = 0;
      for (var x = (row.isEven ? 18.0 : 46.0); x < size.width; x += step, col++) {
        final c = Offset(x, y);
        switch ((row + col) % 3) {
          case 0:
            canvas.drawCircle(c, 6, p);
          case 1:
            final h = Path()
              ..moveTo(x, y + 5)
              ..cubicTo(x - 9, y - 2, x - 4, y - 9, x, y - 3)
              ..cubicTo(x + 4, y - 9, x + 9, y - 2, x, y + 5);
            canvas.drawPath(h, p);
          default:
            canvas.drawLine(c.translate(-6, 0), c.translate(6, 0), p);
            canvas.drawLine(c.translate(0, -6), c.translate(0, 6), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_DoodlePattern old) => old.color != color;
}

/// Susurro: "Añadir por alias". Sin número de teléfono. El alias sugerido sale del guion.
class AddByAlias extends StatefulWidget {
  const AddByAlias({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<AddByAlias> createState() => _AddByAliasState();
}

class _AddByAliasState extends State<AddByAlias> {
  late final _ctl = TextEditingController();
  bool wrong = false;

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _submit(String v) {
    if (!widget.engine.confirmAlias(v)) setState(() => wrong = true);
  }

  @override
  Widget build(BuildContext context) {
    // Solo se sugiere el alias cuando el guion lo espera.
    final alias = widget.engine.awaits(AwaitKind.alias) ? widget.engine.pendingAwait!.value! : null;
    return ColoredBox(
      color: DColors.susBg,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            const AppIcon('susurro', size: 40),
            const SizedBox(height: 16),
            const Text(
              UiStrings.addByAlias,
              style: TextStyle(color: DColors.susText, fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ctl,
              autocorrect: false,
              enableSuggestions: false,
              style: const TextStyle(color: DColors.susText, fontSize: 18),
              cursorColor: DColors.susText,
              onSubmitted: _submit,
              onChanged: (_) => wrong ? setState(() => wrong = false) : null,
              decoration: InputDecoration(
                prefixText: '@ ',
                prefixStyle: const TextStyle(color: DColors.susMuted, fontSize: 18),
                hintText: alias,
                hintStyle: const TextStyle(color: Color(0xFF4B5258)),
                filled: true,
                fillColor: DColors.susBubble,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                errorText: wrong ? UiStrings.noSuchAlias : null,
                suffixIcon: IconButton(
                  tooltip: UiStrings.addByAlias,
                  icon: const Icon(Icons.person_add_alt_1, color: DColors.susText),
                  onPressed: () => _submit(_ctl.text),
                ),
              ),
            ),
            const SizedBox(height: 14),
            // Atajo: tocar el alias sugerido lo confirma (spec §4.1, paso 6).
            if (alias != null)
              ActionChip(
                avatar: const Icon(Icons.person_add_alt_1, size: 18, color: DColors.susText),
                label: Text(alias, style: const TextStyle(color: DColors.susText)),
                backgroundColor: DColors.susBubble,
                side: BorderSide.none,
                onPressed: () => _submit(alias),
              ),
          ],
        ),
      ),
    );
  }
}
