import 'package:despierta/engine/model.dart';
import 'package:despierta/phone/comic_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Variantes por género de las viñetas (script.md §8.0): `IMG-NNN-m|f|n.webp`.
void main() {
  const folder = '04-the-lightning';
  const all = {
    'assets/images/04-the-lightning/IMG-012-m.webp',
    'assets/images/04-the-lightning/IMG-012-f.webp',
    'assets/images/04-the-lightning/IMG-012-n.webp',
  };

  test('elige la variante del género del jugador', () {
    for (final g in Gender.values) {
      expect(
        sceneImageAsset(folder, 'IMG-012', gender: g, variants: all),
        'assets/images/04-the-lightning/IMG-012-${g.name}.webp',
      );
    }
  });

  test('si falta la del género, cae a -n', () {
    const onlyN = {'assets/images/04-the-lightning/IMG-012-n.webp'};
    expect(
      sceneImageAsset(folder, 'IMG-012', gender: Gender.f, variants: onlyN),
      'assets/images/04-the-lightning/IMG-012-n.webp',
    );
    const mAndN = {'assets/images/04-the-lightning/IMG-012-m.webp', 'assets/images/04-the-lightning/IMG-012-n.webp'};
    expect(
      sceneImageAsset(folder, 'IMG-012', gender: Gender.f, variants: mAndN),
      'assets/images/04-the-lightning/IMG-012-n.webp',
    );
  });

  test('sin variantes (o sin -n ni la del género), la imagen base', () {
    expect(sceneImageAsset(folder, 'IMG-012', gender: Gender.m), 'assets/images/04-the-lightning/IMG-012.webp');
    expect(
      sceneImageAsset(folder, 'IMG-013', gender: Gender.m, variants: all),
      'assets/images/04-the-lightning/IMG-013.webp',
    );
    const onlyM = {'assets/images/04-the-lightning/IMG-012-m.webp'};
    expect(
      sceneImageAsset(folder, 'IMG-012', gender: Gender.f, variants: onlyM),
      'assets/images/04-the-lightning/IMG-012.webp',
    );
  });

  test('con carpeta delante, la variante de la otra carpeta', () {
    const v = {'assets/images/04-the-lightning/IMG-012-f.webp'};
    expect(
      sceneImageAsset('05-the-blackout', '04-the-lightning/IMG-012', gender: Gender.f, variants: v),
      'assets/images/04-the-lightning/IMG-012-f.webp',
    );
  });

  test('del manifiesto solo se guardan las variantes de imágenes', () {
    expect(
      imageVariantsOf([
        'assets/images/04-the-lightning/IMG-012.webp',
        'assets/images/04-the-lightning/IMG-012-m.webp',
        'assets/images/kit/hands-jugador-f-movil.webp',
        'assets/icons/maranon.webp',
        'assets/content/chapters/04-the-lightning/script.yaml',
      ]),
      {'assets/images/04-the-lightning/IMG-012-m.webp'},
    );
  });

  testWidgets('SceneImage carga la variante del ámbito; sin ámbito, la base', (tester) async {
    String shown() {
      final p = tester.widget<Image>(find.byType(Image)).image;
      return ((p is ResizeImage ? p.imageProvider : p) as AssetImage).assetName;
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: SceneImageScope(
          gender: Gender.f,
          variants: all,
          child: SceneImage('IMG-012', folder: folder),
        ),
      ),
    );
    expect(shown(), 'assets/images/04-the-lightning/IMG-012-f.webp');

    await tester.pumpWidget(const MaterialApp(home: SceneImage('IMG-012', folder: folder)));
    expect(shown(), 'assets/images/04-the-lightning/IMG-012.webp');
  });
}
