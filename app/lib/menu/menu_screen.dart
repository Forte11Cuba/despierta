// Menú de inicio (specs/menu.md, aprobada el 9 dic 2026). FUERA del teléfono simulado, como el
// aviso y los créditos: interfaz del motor, fondo oscuro, letra del sistema. Ninguna app ni
// personaje del teléfono lo menciona.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../engine/model.dart';
import '../phone/apps/words.dart';
import '../phone/comic_view.dart' show SceneImageScope;
import '../phone/game_controller.dart';
import '../phone/theme.dart';
import '../phone/ui_strings.dart';
import 'real_apps_page.dart';

/// Colores de las pantallas del menú (fuera del teléfono): todas oscuras, como el aviso.
abstract final class MenuColors {
  static const light = Color(0xFFE6E8EA);
  static const muted = Color(0xFFA9B0B6);
  static const card = Color(0xFF1E2226);
  static const inner = Color(0xFF272C31);
  static const hole = Color(0xFF2A2E32);
}

const _light = MenuColors.light;
const _muted = MenuColors.muted;
const _hole = MenuColors.hole;

/// Botones de depuración en Ajustes del menú: solo con `--dart-define=DEBUG_TOOLS=true` (y en modo
/// depuración). Sin la marca, `flutter run` no los enseña.
const debugTools = kDebugMode && bool.fromEnvironment('DEBUG_TOOLS');

/// Tema oscuro de las pantallas del menú: los diálogos y los chips lo heredan.
final menuTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF56616B), brightness: Brightness.dark),
  scaffoldBackgroundColor: DColors.ink,
);

/// El menú: la portada del capítulo en curso de fondo y los botones abajo (menu.md §3.3).
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    final has = c.hasGame;
    final ch = c.currentChapter;
    return Theme(
      data: menuTheme,
      child: Scaffold(
        key: const ValueKey('menu-screen'),
        backgroundColor: DColors.ink,
        body: LayoutBuilder(
          builder: (context, box) {
            // Portadas verticales (9:16): en pantallas anchas se centran con bandas oscuras.
            final w = box.maxWidth > box.maxHeight * 9 / 16 ? box.maxHeight * 9 / 16 : box.maxWidth;
            return Center(
              child: SizedBox(
                width: w,
                height: box.maxHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    StoryCover(c.menuCover, width: w),
                    // Degradado del motor para que se lean el título y los botones.
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.25, 0.6, 1],
                          colors: [Color(0x00101214), Color(0xCC101214), Color(0xF2101214)],
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                c.story.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 14),
                              if (has)
                                _PrimaryButton(
                                  key: const ValueKey('menu-continue'),
                                  label: UiStrings.menuContinue,
                                  detail: ch == null ? null : UiStrings.chapterTitle(ch.number, ch.title),
                                  onPressed: c.resume,
                                ),
                              if (has)
                                _MenuButton(
                                  key: const ValueKey('menu-new-game'),
                                  label: UiStrings.menuNewGame,
                                  onPressed: () => _confirmNewGame(context),
                                )
                              else
                                _PrimaryButton(
                                  key: const ValueKey('menu-new-game'),
                                  label: UiStrings.menuNewGame,
                                  onPressed: c.newGame,
                                ),
                              _MenuButton(
                                key: const ValueKey('menu-stories'),
                                label: UiStrings.menuStories,
                                onPressed: () => _push(context, StoriesPage(c: c)),
                              ),
                              _MenuButton(
                                key: const ValueKey('menu-words'),
                                label: UiStrings.words,
                                onPressed: () => _push(context, MenuWordsPage(c: c)),
                              ),
                              _MenuButton(
                                key: const ValueKey('menu-real-apps'),
                                label: UiStrings.menuRealApps,
                                onPressed: () => _push(context, RealAppsPage(c: c)),
                              ),
                              _MenuButton(
                                key: const ValueKey('menu-settings'),
                                label: UiStrings.settings,
                                onPressed: () => _push(context, MenuSettingsPage(c: c)),
                              ),
                              _MenuButton(
                                key: const ValueKey('menu-credits'),
                                label: UiStrings.credits,
                                onPressed: () => _push(context, CreditsPage(name: c.playerName)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmNewGame(BuildContext context) async {
    final ok = await confirmErase(context, title: UiStrings.newGameTitle, yes: UiStrings.newGameYes);
    if (ok) c.newGame();
  }
}

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// Diálogo de borrar (menu.md §3.5 y §3.9): **Cancelar** · [yes], sin naranja.
Future<bool> confirmErase(
  BuildContext context, {
  required String title,
  required String yes,
  String body = UiStrings.newGameBody,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      key: const ValueKey('erase-dialog'),
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          key: const ValueKey('erase-cancel'),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text(UiStrings.cancel),
        ),
        TextButton(key: const ValueKey('erase-yes'), onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return ok ?? false;
}

/// El botón principal ("el camino"): naranja, como **Entendido** del aviso. Solo uno en el menú.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({super.key, required this.label, required this.onPressed, this.detail});

  final String label;
  final String? detail;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final d = detail;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: DColors.orange,
          foregroundColor: Colors.black,
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        ),
        onPressed: onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            if (d != null)
              Text(
                d,
                key: const ValueKey('menu-continue-chapter'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
              ),
          ],
        ),
      ),
    );
  }
}

/// El resto de botones: gris claro sobre oscuro, 48 dp de alto como mínimo.
class _MenuButton extends StatelessWidget {
  const _MenuButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(foregroundColor: _light, minimumSize: const Size.fromHeight(48)),
    onPressed: onPressed,
    child: Text(label, style: const TextStyle(fontSize: 17)),
  );
}

/// Una portada (`carpeta/IMG-NNN`) a lo ancho de [width]. Si falta la imagen, el gris con su id.
class StoryCover extends StatelessWidget {
  const StoryCover(this.id, {super.key, required this.width, this.alignment = Alignment.center});

  final String? id;
  final double width;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final i = id;
    if (i == null) return const ColoredBox(color: DColors.ink);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      SceneImageScope.assetOf(context, '', i),
      key: ValueKey('cover-$i'),
      fit: BoxFit.cover,
      alignment: alignment,
      // Del tamaño de la pantalla, no del archivo: menos memoria en un teléfono barato.
      cacheWidth: (width * dpr).round().clamp(1, 1080),
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => ColoredBox(
        color: const Color(0xFF55595D),
        child: Center(
          child: Text(i, style: const TextStyle(color: Colors.white70)),
        ),
      ),
    );
  }
}

/// Las pantallas del menú: fondo oscuro, Atrás arriba (y el de Android) vuelve al menú.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: menuTheme,
    child: Scaffold(
      backgroundColor: DColors.ink,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('menu-back'),
                    tooltip: UiStrings.back,
                    icon: const Icon(Icons.arrow_back, color: _light),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: child),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Créditos (menu.md §3.3): el aviso, las licencias y Cuba Bitcoin, como pantalla del menú.
class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key, this.name});

  /// El nombre del jugador, si ya lo dio.
  final String? name;

  @override
  Widget build(BuildContext context) => MenuPage(
    key: const ValueKey('credits'),
    title: UiStrings.credits,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          UiStrings.outsideNotice(name),
          key: const ValueKey('credits-notice'),
          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        const Text(UiStrings.creditsLicense, style: TextStyle(color: _light, fontSize: 15)),
        const SizedBox(height: 14),
        const Text(
          UiStrings.creditsBy,
          style: TextStyle(color: _light, fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Historias (menu.md §3.6): una tarjeta por historia y el hueco gris de las futuras.
class StoriesPage extends StatelessWidget {
  const StoriesPage({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) {
    final ch = c.currentChapter;
    final progress = c.finished
        ? UiStrings.storyFinished
        : ch == null
        ? UiStrings.storyNotStarted
        : UiStrings.chapterTitle(ch.number, ch.title);
    return MenuPage(
      title: UiStrings.menuStories,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Card(
            key: ValueKey('story-${c.story.id}'),
            color: const Color(0xFF1E2226),
            clipBehavior: Clip.antiAlias,
            margin: EdgeInsets.zero,
            child: InkWell(
              onTap: () {
                c.chooseStory(c.story.id);
                Navigator.pop(context);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // La portada recortada a una franja horizontal centrada.
                  SizedBox(
                    height: 120,
                    child: LayoutBuilder(builder: (context, b) => StoryCover(c.menuCover, width: b.maxWidth)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.story.title,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        if (c.story.tagline.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(c.story.tagline, style: const TextStyle(color: _light, fontSize: 15)),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          progress,
                          key: const ValueKey('story-progress'),
                          style: const TextStyle(color: _muted, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Historias descargables, más adelante (§6): un hueco gris, sin texto ni toque.
          ExcludeSemantics(
            child: Container(
              key: const ValueKey('stories-hole'),
              height: 120,
              decoration: BoxDecoration(color: _hole, borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Palabras fuera del teléfono (menu.md §3.7): la misma página que Mis notas › Palabras, con la
/// partida guardada.
class MenuWordsPage extends StatelessWidget {
  const MenuWordsPage({super.key, required this.c});

  final GameController c;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: DColors.ink,
    body: SafeArea(
      child: WordsPage(
        words: c.menuWords,
        gender: c.gender,
        emptyText: UiStrings.wordsEmpty,
        chapterTitles: c.chapterTitles,
        // Con el estilo oscuro del menú (fuera del teléfono); dentro, el papel de Mis notas.
        dark: true,
        onBack: () => Navigator.pop(context),
      ),
    ),
  );
}

/// Ajustes de la app, no del teléfono (menu.md §3.9).
class MenuSettingsPage extends StatelessWidget {
  const MenuSettingsPage({super.key, required this.c, this.showDebug = debugTools});

  final GameController c;

  /// Los botones de depuración ([debugTools]; los tests los piden a mano).
  final bool showDebug;

  @override
  Widget build(BuildContext context) {
    final genderLine = c.genderLine;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => MenuPage(
        title: UiStrings.settings,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            if (c.hasGame && genderLine != null) ...[
              Text(genderLine.text?.resolve(Gender.n) ?? '', style: const TextStyle(color: _muted)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final g in Gender.values)
                    ChoiceChip(
                      key: ValueKey('menu-gender-${g.name}'),
                      label: Text(genderLine.options[g] ?? ''),
                      selected: c.gender == g,
                      onSelected: (_) => c.setGender(g),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            ListTile(
              key: const ValueKey('menu-see-notice'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline, color: _light),
              title: const Text(UiStrings.seeNotice, style: TextStyle(color: _light)),
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  content: Text(UiStrings.outsideNotice(c.playerName), key: const ValueKey('notice-again')),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text(UiStrings.close))],
                ),
              ),
            ),
            if (c.hasGame)
              ListTile(
                key: const ValueKey('menu-restart-chapter'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.replay, color: _light),
                title: const Text(UiStrings.restartChapter, style: TextStyle(color: _light)),
                onTap: () async {
                  final ok = await confirmErase(
                    context,
                    title: UiStrings.restartChapterTitle,
                    body: UiStrings.restartChapterBody,
                    yes: UiStrings.restartChapterYes,
                  );
                  if (!ok) return;
                  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                  await c.restartChapter();
                },
              ),
            if (c.hasGame)
              ListTile(
                key: const ValueKey('menu-delete-game'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline, color: _light),
                title: const Text(UiStrings.deleteGame, style: TextStyle(color: _light)),
                onTap: () async {
                  final ok = await confirmErase(
                    context,
                    title: UiStrings.deleteGameTitle,
                    yes: UiStrings.deleteGameYes,
                  );
                  if (!ok) return;
                  c.deleteGame();
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            if (showDebug) ..._debugButtons(context),
          ],
        ),
      ),
    );
  }

  /// Solo en depuración: no es texto del juego. Se mudaron aquí desde el teléfono (menu.md §3.9).
  List<Widget> _debugButtons(BuildContext context) {
    void toPhone() => Navigator.of(context).popUntil((r) => r.isFirst);
    final ch = c.progress?.chapter ?? c.chapters.first;
    return [
      const SizedBox(height: 16),
      TextButton.icon(
        key: const ValueKey('debug-new-game'),
        icon: const Icon(Icons.restart_alt),
        label: const Text('debug: nueva partida'),
        onPressed: () {
          toPhone();
          c.newGame();
        },
      ),
      TextButton.icon(
        key: const ValueKey('debug-goto'),
        icon: const Icon(Icons.skip_next),
        label: const Text('debug: ir a escena…'),
        onPressed: () async {
          final id = await showDialog<String>(
            context: context,
            builder: (ctx) => SimpleDialog(
              title: Text(ch.folder),
              children: [
                for (final s in ch.scenes)
                  SimpleDialogOption(
                    key: ValueKey('debug-scene-${s.id}'),
                    onPressed: () => Navigator.pop(ctx, s.id),
                    child: Text('${s.id} · ${s.kind}'),
                  ),
              ],
            ),
          );
          if (id == null || !context.mounted) return;
          toPhone();
          c.resume();
          c.debugGoTo(id);
        },
      ),
    ];
  }
}
