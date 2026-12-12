// Carga y valida los guiones YAML (content/schema/script.md y questions.md).
//
// La validación completa la hace tools/lint-content antes de que el contenido llegue a la app.
// Aquí solo se comprueba lo que el motor necesita para no romperse en mitad de una partida:
// destinos de goto/next, personajes, momentos del indicador, variables y conjuntos de preguntas.

import 'package:yaml/yaml.dart';

import '../minigames/barter/barter_game.dart';
import '../minigames/auction/auction_game.dart';
import '../minigames/backup/backup_game.dart';
import '../minigames/blackout/blackout_game.dart';
import '../minigames/channel/channel_game.dart';
import '../minigames/vouchers/vouchers_game.dart';
import '../minigames/route/route_game.dart';
import '../minigames/dice/dice_game.dart';
import '../minigames/ledger/ledger_game.dart';
import '../minigames/escrow/escrow_game.dart';
import '../minigames/dispute/dispute_game.dart';
import '../minigames/fortress/fortress_specs.dart';
import '../minigames/hooks/hooks_game.dart';
import '../minigames/lighthouse/lighthouse_specs.dart';
import '../minigames/apk_check/apk_check_game.dart';
import 'card.dart';
import 'model.dart';

class ContentException implements Exception {
  ContentException(this.errors);

  final List<String> errors;

  @override
  String toString() => 'Contenido no válido:\n${errors.join('\n')}';
}

const reservedTargets = {'end', 'lose'};

/// Nombres visibles de los personajes, de content/canon/characters.yaml.
Map<String, String> parseCharacters(String yamlText) {
  final doc = _plain(loadYaml(yamlText)) as Map;
  return {for (final c in (doc['characters'] as List).cast<Map>()) c['id'] as String: '${c['name']}'};
}

/// Lee `script.yaml` (y, si lo hay, `questions.yaml`) y devuelve el capítulo validado.
///
/// [folder] es la carpeta del capítulo (`00-prologue`): de ahí salen sus imágenes (script.md §8.0).
///
/// [sites] es el catálogo común de webs de Balsa (`content/web/sites.yaml`, script.md §2.10.1): sus
/// webs vigentes en el capítulo se suman a `phone.web.pages`.
Chapter parseChapter(
  String scriptYaml, {
  String? questionsYaml,
  Set<String>? speakers,
  String folder = '',
  WebCatalog sites = WebCatalog.empty,
}) {
  final errors = <String>[];
  final doc = _plain(loadYaml(scriptYaml)) as Map;

  final quizzes = questionsYaml == null ? <String, QuizSet>{} : _parseQuizzes(questionsYaml, errors);

  final state = <String, int>{};
  final strState = <String, String>{};
  for (final e in ((doc['state'] as Map?) ?? {}).entries) {
    if (e.value is int) {
      state['${e.key}'] = e.value as int;
    } else if (e.value is String) {
      strState['${e.key}'] = e.value as String;
    }
  }

  final salary = doc['salary'] == null ? null : _parseSalary(doc['salary'] as Map);
  final phone = _parsePhone((doc['phone'] as Map?) ?? const {}, sites, doc['chapter'] as int);

  final scenes = <Scene>[for (final s in (doc['scenes'] as List).cast<Map>()) _parseScene(s, errors)];

  final minigames = <String, Object>{};
  final minigameHintSigns = <String, String>{};
  for (final e in ((doc['minigames'] as Map?) ?? {}).entries) {
    final m = e.value as Map;
    if (m['hint_sign'] != null) minigameHintSigns['${e.key}'] = '${m['hint_sign']}';
    try {
      switch (m['type']) {
        case 'barter':
          minigames['${e.key}'] = BarterSpec.parse(m);
        case 'auction':
          minigames['${e.key}'] = AuctionSpec.parse(m);
        case 'ledger':
          minigames['${e.key}'] = LedgerSpec.parse(m);
        case 'dice':
          minigames['${e.key}'] = DiceSpec.parse(m);
        case 'backup':
          minigames['${e.key}'] = BackupSpec.parse(m);
        case 'channel':
          minigames['${e.key}'] = ChannelSpec.parse(m);
        case 'route':
          minigames['${e.key}'] = RouteSpec.parse(m);
        case 'blackout':
          minigames['${e.key}'] = BlackoutSpec.parse(m);
        case 'vouchers':
          minigames['${e.key}'] = VouchersSpec.parse(m);
        case 'escrow':
          minigames['${e.key}'] = EscrowSpec.parse(m);
        case 'dispute':
          minigames['${e.key}'] = DisputeSpec.parse(m);
        case 'hooks':
          minigames['${e.key}'] = HooksSpec.parse(m);
        case 'apk_check':
          minigames['${e.key}'] = ApkCheckSpec.parse(m);
        case 'hw_setup':
          minigames['${e.key}'] = HwSetupSpec.parse('${e.key}', m);
        case 'plate':
          minigames['${e.key}'] = PlateSpec.parse('${e.key}', m);
        case 'sign':
          minigames['${e.key}'] = SignSpec.parse('${e.key}', m);
        case 'mempool':
          minigames['${e.key}'] = MempoolSpec.parse('${e.key}', m);
        case 'hw_temporal':
          minigames['${e.key}'] = HwTemporalSpec.parse('${e.key}', m);
        case 'luggage':
          minigames['${e.key}'] = LuggageSpec.parse('${e.key}', m);
        case 'hw_restore':
          minigames['${e.key}'] = HwRestoreSpec.parse('${e.key}', m);
        default:
          errors.add('minigames/${e.key}: type no válido: ${m['type']}');
      }
    } catch (err) {
      errors.add('minigames/${e.key}: no se puede leer ($err)');
    }
  }

  final chapter = Chapter(
    number: doc['chapter'] as int,
    id: '${doc['id']}',
    title: '${doc['title']}',
    initialState: state,
    initialStrState: strState,
    phone: phone,
    salary: salary,
    scenes: scenes,
    quizzes: quizzes,
    folder: folder,
    inherit: [for (final v in (doc['inherit'] as List? ?? const [])) '$v'],
    naranjita: doc['naranjita'] == null ? null : _parseNaranjita(doc['naranjita'] as Map),
    maranon: doc['maranon'] == null ? null : _parseMaranon(doc['maranon'] as Map),
    mostron: doc['mostron'] == null ? null : _parseMostron(doc['mostron'] as Map),
    tuzona: doc['tuzona'] == null ? null : _parseTuzona(doc['tuzona'] as Map),
    hintSign: doc['hint_sign']?.toString(),
    minigameHintSigns: minigameHintSigns,
    minigames: minigames,
  );
  _validate(chapter, speakers, errors);
  if (errors.isNotEmpty) throw ContentException(errors);
  return chapter;
}

// --- Escenas y líneas ----------------------------------------------------------

Scene _parseScene(Map s, List<String> errors) {
  final id = '${s['id']}';
  final ov = s['overlays'] as Map?;
  final tr = s['transfer'] as Map?;
  return Scene(
    id: id,
    kind: '${s['kind']}',
    app: s['app'] as String?,
    image: s['image'] as String?,
    minigame: s['minigame'] as String?,
    quiz: s['quiz'] as String?,
    next: s['next'] as String?,
    onSkip: s['on_skip'] as String?,
    skippable: (s['skippable'] as bool?) ?? true,
    hud: s['hud'] as String?,
    effect: s['effect'] as String?,
    overlays: ov == null
        ? null
        : Overlays('${ov['zone']}', [
            for (final c in (ov['cards'] as List).cast<Map>()) OverlayCard('${c['product']}', _gtext(c['text'])!),
          ]),
    clock: s['clock']?.toString(),
    battery: (s['battery'] as num?)?.toInt(),
    titleCard: (s['title_card'] as bool?) ?? false,
    detour: (s['detour'] as bool?) ?? false,
    quoteSpots: [for (final q in ((s['hotspots'] as List?) ?? const [])) ?QuoteSpot.parse(q)],
    device: s['device']?.toString(),
    link: s['link']?.toString(),
    title: s['title']?.toString(),
    body: [for (final p in (s['body'] as List? ?? const [])) '$p'],
    buttons: [
      for (final b in (s['buttons'] as List? ?? const []))
        if (b is Map) EndCardButton(id: '${b['id']}', label: '${b['label']}'),
    ],
    credits: s['credits']?.toString(),
    props: [
      for (final p in ((s['props'] as List?) ?? const []).whereType<Map>())
        if (p['rect'] case final List r when r.length == 4)
          ComicProp(
            '${p['kit']}',
            [for (final v in r) (v as num).toDouble()],
            calendar: switch (p['calendar']) {
              final Map c => PropCalendar(
                '${c['month']}',
                (c['first_column'] as num?)?.toInt() ?? 1,
                (c['days'] as num?)?.toInt() ?? 30,
              ),
              _ => null,
            },
          ),
    ],
    transfer: tr == null
        ? null
        : TransferSpec(
            to: tr['to']?.toString(),
            amount: tr['amount']?.toString(),
            note: tr['note']?.toString(),
            card: tr['card'] == null ? null : cardDigits('${tr['card']}'),
            cardError: tr['card_error']?.toString(),
            amountError: tr['amount_error']?.toString(),
            friends: tr['friends'] == null ? null : [for (final f in tr['friends'] as List) '$f'],
            order: tr['order']?.toString(),
            bank: tr['bank']?.toString(),
            op: tr['op']?.toString(),
            mobile: tr['mobile']?.toString(),
            all: tr['all'] == true,
          ),
    lines: [for (final l in ((s['lines'] as List?) ?? const []).cast<Map>()) _parseLine(id, l, errors)],
  );
}

Line _parseLine(String sceneId, Map l, List<String> errors) {
  final id = '${l['id']}';
  Condition? cond;
  if (l['if'] != null) {
    cond = Condition.tryParse('${l['if']}');
    if (cond == null) errors.add('$sceneId/$id: if no válido: ${l['if']}');
  }
  final opts = l['options'] as Map?;
  final rawHint = l['hint'];
  // Con `await: pay`, `hint` puede ser un mapa pantalla → texto (script.md §6.1); un mapa con
  // solo m/f/n es un texto con género.
  final screens = rawHint is Map && !rawHint.keys.every((k) => const {'m', 'f', 'n'}.contains('$k'))
      ? {for (final e in rawHint.entries) '${e.key}': _gtext(e.value)!}
      : null;
  return Line(
    id: id,
    speaker: l['speaker'] as String?,
    text: _gtext(l['text']),
    choices: l['choices'] == null
        ? null
        : [for (final c in (l['choices'] as List).cast<Map>()) Choice(_gtext(c['text'])!, '${c['goto']}')],
    awaitSpec: l['await'] == null ? null : _parseAwait(sceneId, id, l['await'], errors),
    set: {
      for (final e in ((l['set'] as Map?) ?? {}).entries)
        if (e.value is int) '${e.key}': e.value as int,
    },
    setStr: {
      for (final e in ((l['set'] as Map?) ?? {}).entries)
        if (e.value is String) '${e.key}': e.value as String,
    },
    condition: cond,
    goto: l['goto'] as String?,
    salary: l['salary']?.toString(),
    effect: l['effect'] as String?,
    notify: l['notify'] as String?,
    from: l['from'] as String?,
    sender: l['sender']?.toString(),
    input: l['input'] as String?,
    title: l['title'] as String?,
    hint: screens == null ? _gtext(rawHint) : null,
    hintScreens: screens,
    hintSign: l['hint_sign']?.toString(),
    options: opts == null ? const {} : {for (final g in Gender.values) g: opts[g.name]?.toString() ?? ''},
    hasObjective: l.containsKey('objective'),
    objective: _gtext(l['objective']),
    thought: (l['thought'] as bool?) ?? false,
    receive: (l['receive'] as num?)?.toInt(),
    confirm: (l['confirm'] as bool?) ?? false,
    block: (l['block'] as num?)?.toInt(),
    photo: l['photo']?.toString(),
    quote: l['quote']?.toString(),
    surface: l['surface']?.toString(),
    newPhone: l['new_phone'] == null
        ? null
        : NewPhone([
            for (final a in ((l['new_phone'] as Map)['installed'] as List)) '$a',
          ], look: (l['new_phone'] as Map)['look']?.toString()),
    seedWord: (l['seed_word'] as num?)?.toInt(),
    receiveLn: (l['receive_ln'] as num?)?.toInt(),
    receiveLnFail: (l['receive_ln_fail'] as num?)?.toInt(),
    invoice: l['invoice'] == null ? null : _parseInvoice(l['invoice'] as Map),
    receiveLnAddress: switch (l['receive_ln_address']) {
      final num n => n.toInt(),
      _ => null,
    },
    receiveLnAddressLock: switch (l['receive_ln_address']) {
      final Map m => m['lock']?.toString(),
      _ => null,
    },
    network: l['network']?.toString(),
    mintLink: l['mint_link']?.toString(),
    voucher: switch (l['voucher']) {
      final Map v => VoucherLine(
        '${v['id']}',
        screen: _fractions(v['screen']),
        corners: _fractions(v['screen_corners']),
      ),
      final String v => VoucherLine(v),
      _ => null,
    },
    mintDown: l['mint_down']?.toString(),
    aside: l['aside']?.toString(),
    trade: l['trade']?.toString(),
    counterpartMarks: l['counterpart_marks']?.toString(),
    receipt: switch (l['receipt']) {
      final Map r => ReceiptSpec(
        card: cardDigits('${r['card']}'),
        bank: '${r['bank'] ?? ''}',
        fromName: '${r['from_name'] ?? ''}',
        fromCard: cardDigits('${r['from_card'] ?? ''}'),
        timeOffsetMin: (r['time_offset_min'] as num?)?.toInt() ?? 0,
        op: '${r['op'] ?? ''}',
        amount: (r['amount'] as num?)?.toInt(),
        compare: r['compare'] == true,
      ),
      _ => null,
    },
    tuzonaIncome: _tzMove(l['tuzona_income']),
    tuzonaOutgoing: _tzMove(l['tuzona_outgoing']),
    // Capítulo 7 (script.md §7.4 y §2.12).
    forwarded: switch (l['forwarded']) {
      final Map f => ForwardedSpec('${f['from'] ?? ''}', f['avatar']?.toString()),
      _ => null,
    },
    link: l['link']?.toString(),
    joined: switch (l['joined']) {
      final Map j => JoinedSpec('${j['group'] ?? ''}', '${j['number'] ?? ''}'),
      _ => null,
    },
    callWith: switch (l['call']) {
      final Map c => c['with']?.toString(),
      _ => null,
    },
    screenshot: switch (l['screenshot']) {
      final Map x => ScreenshotSpec('${x['app'] ?? 'naranjita'}', (x['sats'] as num?)?.toInt() ?? 0),
      _ => null,
    },
    bluetooth: switch (l['bluetooth']) {
      final Map b => BluetoothSpec(
        from: '${b['from'] ?? ''}',
        fileName: '${(b['file'] as Map?)?['name'] ?? ''}',
        fileSize: '${(b['file'] as Map?)?['size'] ?? ''}',
        refuse: [for (final r in ((b['refuse'] as List?) ?? const []).cast<Map>()) _asideOrThought(r)],
      ),
      _ => null,
    },
    mempool: l['mempool']?.toString(),
    cajitaServer: l['cajita_server']?.toString(),
    hud: l['hud']?.toString(),
    checklistDone: l['checklist_done']?.toString(),
    paper: l['paper']?.toString(),
    silent: l['silent'] == true,
    delivery: l['delivery']?.toString(),
  );
}

/// Una línea `aside` (`{aside, text}`) o un pensamiento del jugador (`{thought: true, text}`, con
/// seña vacía).
AsideLine _asideOrThought(Map r) =>
    AsideLine(r['thought'] == true ? '' : '${r['aside'] ?? ''}', gtextOf(r['text']) ?? const GText.plain(''));

TzLineMove? _tzMove(Object? raw) => raw is Map
    ? TzLineMove(
        order: '${raw['order']}',
        op: '${raw['op'] ?? ''}',
        toCard: raw['to_card'] == null ? null : cardDigits('${raw['to_card']}'),
        bank: raw['bank']?.toString(),
        note: raw['note']?.toString(),
        mobile: raw['mobile']?.toString(),
      )
    : null;

InvoiceLine _parseInvoice(Map i) => InvoiceLine(
  amount: (i['amount'] as num).toInt(),
  note: '${i['note'] ?? ''}',
  from: '${i['from'] ?? ''}',
  fee: (i['fee'] as num?)?.toInt() ?? 0,
  screen: _fractions(i['screen']),
  corners: _fractions(i['screen_corners']),
);

/// `screen` (`[x, y, ancho, alto]`) o `screen_corners` (`[x0, y0, … x3, y3]`): fracciones de la imagen.
List<double>? _fractions(Object? v) => (v as List?)?.map((x) => (x as num).toDouble()).toList();

Object _lnAwait(String key, Map v) {
  final sug = (v['suggest'] as Map?) ?? const {};
  if (key == 'open_channel') {
    return OpenChannelAwait(
      amount: (sug['amount'] as num).toInt(),
      fees: {for (final e in ((v['fees'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt()},
      expect: '${v['expect'] ?? 'normal'}',
      otherAmount: _gtext(v['other_amount']),
      thoughts: {for (final e in ((v['thoughts'] as Map?) ?? const {}).entries) '${e.key}': _gtext(e.value)!},
    );
  }
  return CreateInvoiceAwait(
    amount: (sug['amount'] as num).toInt(),
    note: '${sug['note'] ?? ''}',
    otherAmount: _gtext(v['other_amount']),
  );
}

AwaitSpec? _parseAwait(String sceneId, String lineId, Object raw, List<String> errors) {
  if (raw == 'create_ln_address') return const AwaitSpec(AwaitKind.createLnAddress, null, CreateLnAddressAwait());
  if (raw is String) {
    for (final k in AwaitKind.values) {
      if (k.yamlName == raw && !_awaitWithValue.contains(k)) return AwaitSpec(k);
    }
  } else if (raw is Map && raw.length == 2 && raw['app'] != null && raw['screen'] != null) {
    // `{app: mostron, screen: disputes}` (script.md §2.9.7): la única `app` con dos claves.
    return AwaitSpec(AwaitKind.app, '${raw['app']}', '${raw['screen']}');
  } else if (raw is Map && raw.length == 1) {
    final key = raw.keys.first;
    if (key == 'app') return AwaitSpec(AwaitKind.app, '${raw['app']}');
    // Capítulo 7 (script.md §6).
    if (key == 'block') return AwaitSpec(AwaitKind.block, '${raw[key]}');
    if (key == 'call') return AwaitSpec(AwaitKind.call, '${raw[key]}');
    if (key == 'bluetooth') return AwaitSpec(AwaitKind.bluetooth, '${raw[key]}');
    if (key == 'settings') return AwaitSpec(AwaitKind.settings, '${raw[key]}');
    if (key == 'browser') return AwaitSpec(AwaitKind.browser, '${raw[key]}');
    if (key == 'browser_bar') return AwaitSpec(AwaitKind.browserBar, '${raw[key]}');
    // Capítulo 8 (specs/08-the-fortress.md §15).
    if (key == 'browser_search') return AwaitSpec(AwaitKind.browserSearch, '${raw[key]}');
    if (key == 'copy_address') return AwaitSpec(AwaitKind.copyAddress, '${raw[key]}');
    if (key == 'swap' && raw[key] is Map) {
      final v = raw[key] as Map;
      final dir = '${v['direction'] ?? 'ln_to_onchain'}';
      return AwaitSpec(
        AwaitKind.swap,
        dir,
        SwapAwait(direction: dir, amount: (v['amount'] as num).toInt()),
      );
    }
    if (key == 'send_onchain' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.sendOnchain,
        '${v['to'] ?? ''}',
        SendOnchainAwait(
          to: '${v['to'] ?? ''}',
          amount: (v['amount'] as num).toInt(),
          source: '${v['source'] ?? ''}',
          fee: '${v['fee'] ?? ''}',
          feeWrongSet: _ints(v['fee_wrong_set']),
        ),
      );
    }
    if (key == 'accelerate' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.accelerate,
        '${v['fee'] ?? ''}',
        AccelerateAwait(fee: '${v['fee'] ?? ''}', highThink: _gtext(v['high_think'])),
      );
    }
    if (key == 'sign' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(AwaitKind.sign, '${v['device'] ?? ''}', SignAwait(device: '${v['device'] ?? ''}'));
    }
    if (key == 'hw_passphrase' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.hwPassphrase,
        '${v['role'] ?? 'real'}',
        HwPassphraseAwait(
          role: '${v['role'] ?? 'real'}',
          mismatchSet: _ints(v['mismatch_set']),
          sameAsRealError: v['same_as_real_error']?.toString(),
          inSeedError: v['in_seed_error']?.toString(),
          shortError: v['short_error']?.toString(),
          readyNaranjita: v['ready_naranjita']?.toString(),
        ),
      );
    }
    if (key == 'hw_temporal' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.hwTemporal,
        null,
        HwTemporalAwait(
          minimal: v['minimal'] != false,
          skipPassphrase: v['skip_passphrase'] == true,
          mismatchSet: _ints(v['mismatch_set']),
        ),
      );
    }
    if (key == 'hw_add' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.hwAdd,
        '${v['id'] ?? 'cajita'}',
        HwAddAwait(id: '${v['id'] ?? 'cajita'}', name: '${v['name'] ?? 'Cajita'}'),
      );
    }
    if (key == 'hw_remove') {
      return AwaitSpec(AwaitKind.hwRemove, '${raw[key]}');
    }
    if (key == 'install') return AwaitSpec(AwaitKind.install, '${raw['install']}');
    if (key == 'alias') return AwaitSpec(AwaitKind.alias, '${raw['alias']}');
    if (key == 'uninstall') return AwaitSpec(AwaitKind.uninstall, '${raw['uninstall']}');
    if (key == 'update') return AwaitSpec(AwaitKind.update, '${raw['update']}');
    if (key == 'barter') return AwaitSpec(AwaitKind.barter, '${raw['barter']}');
    if (key == 'add_mint') return AwaitSpec(AwaitKind.addMint, '${raw['add_mint']}');
    if (key == 'open_order') return AwaitSpec(AwaitKind.openOrder, '${raw[key]}');
    if (key == 'take_order') return AwaitSpec(AwaitKind.takeOrder, '${raw[key]}');
    if (key == 'create_order') return AwaitSpec(AwaitKind.createOrder, '${raw[key]}');
    if (key == 'choose_node') return AwaitSpec(AwaitKind.chooseNode, '${raw[key]}');
    if (key == 'mint_tokens' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.mintTokens,
        '${v['mint']}',
        MintTokensAwait(
          mint: '${v['mint']}',
          amount: ((v['suggest'] as Map)['amount'] as num).toInt(),
          note: '${v['note'] ?? ''}',
          fee: (v['fee'] as num?)?.toInt() ?? 0,
          tokens: [for (final t in (v['tokens'] as List? ?? const [])) (t as num).toInt()],
          otherAmount: _gtext(v['other_amount']),
        ),
      );
    }
    if ((key == 'melt_quote' || key == 'melt') && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        key == 'melt' ? AwaitKind.melt : AwaitKind.meltQuote,
        null,
        MeltAwait(
          amount: (v['amount'] as num).toInt(),
          fee: (v['fee'] as num?)?.toInt() ?? 0,
          tokens: [for (final t in (v['tokens'] as List? ?? const [])) (t as num).toInt()],
        ),
      );
    }
    if (key == 'open_channel' && raw[key] is Map) {
      return AwaitSpec(AwaitKind.openChannel, null, _lnAwait('open_channel', raw[key] as Map));
    }
    if (key == 'create_ln_address') {
      final th = ((raw[key] as Map?)?['thoughts'] as Map?) ?? const {};
      return AwaitSpec(
        AwaitKind.createLnAddress,
        null,
        CreateLnAddressAwait(thoughtName: _gtext(th['name']), thoughtNickname: _gtext(th['nickname'])),
      );
    }
    if (key == 'have_tokens' && raw[key] is Map) {
      final v = raw[key] as Map;
      return AwaitSpec(
        AwaitKind.haveTokens,
        '${v['mint']}',
        HaveTokensAwait(mint: '${v['mint']}', amount: (v['amount'] as num).toInt()),
      );
    }
    if (key == 'have_room') {
      final v = raw[key];
      if (v is num) return AwaitSpec(AwaitKind.haveRoom, null, HaveRoomAwait(sats: v.toInt()));
      if (v is Map && v['lock'] != null) {
        return AwaitSpec(AwaitKind.haveRoom, null, HaveRoomAwait(lock: '${v['lock']}'));
      }
    }
    if (key == 'create_invoice' && raw[key] is Map) {
      return AwaitSpec(AwaitKind.createInvoice, null, _lnAwait('create_invoice', raw[key] as Map));
    }
  }
  errors.add('$sceneId/$lineId: await no válido: $raw');
  return null;
}

Map<String, int> _ints(Object? raw) => {for (final e in ((raw as Map?) ?? {}).entries) '${e.key}': e.value as int};

const _awaitWithValue = {
  AwaitKind.app,
  AwaitKind.install,
  AwaitKind.uninstall,
  AwaitKind.update,
  AwaitKind.barter,
  AwaitKind.alias,
  AwaitKind.openChannel,
  AwaitKind.createInvoice,
  AwaitKind.addMint,
  AwaitKind.mintTokens,
  AwaitKind.meltQuote,
  AwaitKind.melt,
  AwaitKind.openOrder,
  AwaitKind.takeOrder,
  AwaitKind.createOrder,
  AwaitKind.createLnAddress,
  AwaitKind.chooseNode,
  AwaitKind.haveTokens,
  AwaitKind.haveRoom,
  AwaitKind.block,
  AwaitKind.call,
  AwaitKind.bluetooth,
  AwaitKind.settings,
  AwaitKind.browser,
  AwaitKind.browserBar,
  AwaitKind.browserSearch,
  AwaitKind.sendOnchain,
  AwaitKind.accelerate,
  AwaitKind.sign,
  AwaitKind.swap,
};

NaranjitaSpec _parseNaranjita(Map n) => NaranjitaSpec(
  version: '${n['version']}',
  whatsNew: _gtext(n['whats_new']),
  confirmations: ((n['chain'] as Map?)?['confirmations'] as num?)?.toInt(),
  fallbackReceive: ((n['fallback'] as Map?)?['receive'] as num?)?.toInt(),
  fallbackVersion: (n['fallback'] as Map?)?['version']?.toString(),
  verifyWords: (n['verify_words'] as num?)?.toInt(),
  thoughtLater: _gtext((n['thoughts'] as Map?)?['later']),
  thoughtRestoreWithoutWords: _gtext((n['thoughts'] as Map?)?['restore_without_words']),
  thoughtCreateWhileRestoring: _gtext((n['thoughts'] as Map?)?['create_while_restoring']),
  lnPeer: (n['lightning'] as Map?)?['peer']?.toString(),
  lnNoRoom: _gtext((n['lightning'] as Map?)?['no_room']),
  lnFeeNote: _gtext((n['lightning'] as Map?)?['fee_note']),
  fallbackVerified: (n['fallback'] as Map?)?['verified'] == true,
  fallbackChannel: ((n['fallback'] as Map?)?['channel'] as num?)?.toInt(),
  fallbackLocal: ((n['fallback'] as Map?)?['local'] as num?)?.toInt(),
  hold: switch (n['hold']) {
    final Map h => HoldTexts(
      pending: _gtext(h['pending']) ?? const GText.plain(''),
      paid: _gtext(h['paid']) ?? const GText.plain(''),
      canceled: _gtext(h['canceled']) ?? const GText.plain(''),
      balance: _gtext(h['balance']) ?? const GText.plain(''),
    ),
    _ => null,
  },
  lnAddress: switch (n['ln_address']) {
    final Map a => LnAddressSpec(
      domain: '${a['domain'] ?? ''}',
      nicknames: [for (final x in (a['nicknames'] as List? ?? const [])) '$x'],
      fallback: (n['fallback'] as Map?)?['ln_address']?.toString(),
    ),
    _ => null,
  },
  onchainVsize: ((n['onchain'] as Map?)?['vsize'] as num?)?.toInt(),
  onchainSwapNote: _gtext((n['onchain'] as Map?)?['swap_note']),
  hwName: (n['hw'] as Map?)?['name']?.toString(),
  hwAllowMultiple: (n['hw'] as Map?)?['allow_multiple'] == true,
  hwRemoveNote: _gtext((n['hw'] as Map?)?['remove_note']),
  thoughtFeeTooHigh: _gtext((n['thoughts'] as Map?)?['fee_too_high']),
  thoughtWrongSource: _gtext((n['thoughts'] as Map?)?['wrong_source']),
  thoughtFeeTooLow: _gtext((n['thoughts'] as Map?)?['fee_too_low']),
  thoughtDecoyWrongSource: _gtext((n['thoughts'] as Map?)?['decoy_wrong_source']),
  thoughtDecoyFeeTooHigh: _gtext((n['thoughts'] as Map?)?['decoy_fee_too_high']),
  fallbackOnchain: ((n['fallback'] as Map?)?['onchain'] as num?)?.toInt(),
  fallbackHwBalance: _ints((n['fallback'] as Map?)?['hw_balance']),
  fallbackCajitaPassphraseOn: (n['fallback'] as Map?)?['cajita_passphrase_on'] == true,
);

MostronOrder _parseOrder(Map o, {required bool mine}) {
  final taker = o['taker'] as Map?;
  return MostronOrder(
    id: '${o['id']}',
    side: '${o['side'] ?? 'sell'}',
    method: '${o['method'] ?? ''}',
    mine: mine,
    cup: {
      for (final e in ((o['cup'] as Map?) ?? const {}).entries)
        '${e.key}': e.value is List
            ? [for (final v in e.value as List) (v as num).toInt()]
            : [(e.value as num).toInt()],
    },
    fixedSats: (o['fixed_sats'] as num?)?.toInt(),
    fixedCup: (o['fixed_cup'] as num?)?.toInt(),
    premium: o['premium'] as num?,
    min: (o['min'] as num?)?.toInt(),
    max: (o['max'] as num?)?.toInt(),
    rating: o['rating'] as num?,
    reviews: (o['reviews'] as num?)?.toInt(),
    sinceMonths: (o['since_months'] as num?)?.toInt(),
    isNew: o['new'] == true,
    takeable: o['takeable'] == true,
    alias: o['alias']?.toString(),
    card: o['card'] == null ? null : cardDigits('${o['card']}'),
    refuse: [
      for (final r in ((o['refuse'] as List?) ?? const []).cast<Map>()) _asideOrThought(r),
    ],
    prefill: o['prefill']?.toString(),
    cancelThought: _gtext(o['cancel_thought']),
    cancelSet: _ints(o['cancel_set']),
    takerAlias: taker?['alias']?.toString(),
    takerRating: taker?['rating'] as num?,
    takerReviews: (taker?['reviews'] as num?)?.toInt(),
    takerSinceMonths: (taker?['since_months'] as num?)?.toInt(),
    rate: o['rate'] != false,
  );
}

MostronSpec _parseMostron(Map m) {
  final price = (m['price'] as Map?) ?? const {};
  final locked = (m['locked_thoughts'] as Map?) ?? const {};
  return MostronSpec(
    version: '${m['version'] ?? '1.0'}',
    node: '${m['node'] ?? ''}',
    feePct: (m['fee_pct'] as num?) ?? 0,
    usdBtc: (price['usd_btc'] as num?)?.toInt() ?? 0,
    priceDate: '${price['date'] ?? ''}',
    welcome: [for (final w in (m['welcome'] as List? ?? const [])) _gtext(w)!],
    nodeNote: _gtext(m['node_note']),
    lockNote: _gtext(m['lock_note']),
    lockedCancel: _gtext(locked['cancel']),
    lockedDispute: _gtext(locked['dispute']),
    orders: [for (final o in ((m['orders'] as List?) ?? const []).cast<Map>()) _parseOrder(o, mine: false)],
    myOrders: [for (final o in ((m['my_orders'] as List?) ?? const []).cast<Map>()) _parseOrder(o, mine: true)],
    fallbackDisputes: [
      for (final d in ((((m['fallback'] as Map?) ?? const {})['disputes'] as List?) ?? const []).cast<Map>())
        ('${d['alias'] ?? ''}', '${d['result'] ?? 'cancel'}'),
    ],
    nodePicker: switch (m['node_picker']) {
      final Map p => NodePickerSpec(
        intro: _gtext(p['intro']),
        trustedNote: _gtext(p['trusted_note']),
        nodes: [
          for (final n in ((p['nodes'] as List?) ?? const []).cast<Map>())
            MostronNodeSpec(
              id: '${n['id']}',
              name: '${n['name'] ?? n['id']}',
              country: '${n['country'] ?? ''}',
              trusted: n['trusted'] == true,
              currency: n['currency']?.toString(),
              image: n['image']?.toString(),
              detail: _gtext(n['detail']),
              refuse: [
                for (final r in ((n['refuse'] as List?) ?? const []).cast<Map>())
                  // `{thought: true, text}`: un pensamiento del jugador (seña vacía).
                  AsideLine(
                    r['thought'] == true ? '' : '${r['aside'] ?? ''}',
                    _gtext(r['text']) ?? const GText.plain(''),
                  ),
              ],
            ),
        ],
        customText: _gtext((p['custom'] as Map?)?['text']),
        customWarning: _gtext((p['custom'] as Map?)?['warning']),
        customThought: _gtext((p['custom'] as Map?)?['thought']),
        stayThought: _gtext(p['stay_thought']),
      ),
      _ => null,
    },
  );
}

TuzonaSpec _parseTuzona(Map t) => TuzonaSpec(
  loading: (t['loading'] as num?)?.toInt(),
  myCard: t['my_card'] == null ? null : cardDigits('${t['my_card']}'),
  myBank: t['my_bank']?.toString(),
  movements: [
    for (final x in ((t['movements'] as List?) ?? const []).cast<Map>())
      TzMovementSpec(
        day: '${x['day'] ?? 'hoy'}',
        time: '${x['time'] ?? '0:00'}',
        // Capítulo 7 (script.md §2.15): el importe puede ir por mes.
        amount: switch (x['amount']) {
          final num n => n.toInt(),
          final Map m => (m.values.first as num).toInt(),
          _ => 0,
        },
        amounts: switch (x['amount']) {
          final Map m => {for (final e in m.entries) '${e.key}': (e.value as num).toInt()},
          _ => const {},
        },
        label: '${x['label'] ?? ''}',
        op: '${x['op'] ?? ''}',
        toCard: x['to_card'] == null ? null : cardDigits('${x['to_card']}'),
        bank: x['bank']?.toString(),
        income: x['income'] == true,
      ),
  ],
);

MaranonSpec _parseMaranon(Map m) => MaranonSpec(
  version: '${m['version']}',
  fallbackMint: (m['fallback'] as Map?)?['mint']?.toString(),
  fallbackTokens: [for (final t in ((m['fallback'] as Map?)?['tokens'] as List? ?? const [])) (t as num).toInt()],
  mints: [
    for (final x in ((m['mints'] as List?) ?? const []).cast<Map>())
      MintSpec('${x['id']}', '${x['name']}', '${x['url']}', [for (final u in (x['units'] as List? ?? const [])) '$u']),
  ],
  vouchers: [
    for (final x in ((m['vouchers'] as List?) ?? const []).cast<Map>())
      VoucherSpec(
        '${x['id']}',
        (x['amount'] as num).toInt(),
        '${x['mint']}',
        spentByOther: x['spent_by_other'] == true,
        tokens: [for (final t in (x['tokens'] as List? ?? const [])) (t as num).toInt()],
      ),
  ],
);

// --- Teléfono -----------------------------------------------------------------

PhoneSpec _parsePhone(Map p, WebCatalog sites, int chapter) {
  final scriptPages = [
    for (final w in ((((p['web'] as Map?) ?? const {})['pages'] as List?) ?? const []).cast<Map>())
      WebPage(
        url: '${w['url']}',
        title: '${w['title'] ?? ''}',
        theme: w['theme']?.toString(),
        accent: w['accent']?.toString(),
        dark: w['dark'] as bool?,
        blocks: [for (final b in ((w['blocks'] as List?) ?? const []).cast<Map>()) ?_webBlock(b)],
      ),
  ];
  final webSearches = [
    for (final s in ((((p['web'] as Map?) ?? const {})['searches'] as List?) ?? const []).cast<Map>())
      WebSearch(
        id: '${s['id']}',
        query: '${s['query'] ?? ''}',
        summary: gtextOf(s['summary']),
        results: [for (final r in (s['results'] as List? ?? const [])) '$r'],
      ),
  ];
  final live = [
    for (final s in sites.sites)
      if (s.chapter <= chapter) s,
  ];
  return PhoneSpec(
    installed: [for (final a in (p['installed'] as List? ?? const [])) '$a'],
    contacts: {
      for (final c in ((p['contacts'] as List?) ?? const []).cast<Map>())
        if (c['sign'] != null) '${c['name']}': '${c['sign']}',
    },
    contactIcons: {
      for (final c in ((p['contacts'] as List?) ?? const []).cast<Map>())
        if (c['icon'] != null) '${c['name']}': '${c['icon']}',
    },
    // Capítulo 7 (script.md §2.16 y §2.10).
    contactNumbers: {
      for (final c in ((p['contacts'] as List?) ?? const []).cast<Map>())
        if (c['number'] != null) '${c['name']}': '${c['number']}',
    },
    contactCopies: {
      for (final c in ((p['contacts'] as List?) ?? const []).cast<Map>())
        if (c['copy_of'] != null) '${c['name']}': '${c['copy_of']}',
    },
    contactOrder: [for (final c in ((p['contacts'] as List?) ?? const []).cast<Map>()) '${c['name']}'],
    web: _resolveWeb(
      [
        ...scriptPages,
        // Una página del guion con la misma url sustituye a la del catálogo (script.md §2.10.1).
        for (final s in live)
          if (!scriptPages.any((w) => w.url == s.page.url)) s.page,
      ],
      sites,
      chapter,
    ),
    webSearches: webSearches,
    websites: {
      for (final s in live) ...{?s.app: s.page.url, ?s.copy: s.page.url},
    },
    previousVersions: {for (final id in sites.published.keys) id: ?sites.previousVersion(id, chapter)},
    store: [
      for (final s in (p['store'] as List? ?? const []).cast<Map>())
        StoreItem(
          '${s['app']}',
          '${s['text'] ?? ''}',
          publisher: s['publisher']?.toString(),
          version: s['version']?.toString(),
          website: s['website']?.toString(),
          copies: [
            for (final c in ((s['copies'] as List?) ?? const []).cast<Map>())
              StoreCopy(
                id: '${c['id']}',
                name: '${c['name']}',
                publisher: '${c['publisher'] ?? ''}',
                text: '${c['text'] ?? ''}',
                screenText: '${(c['screen'] as Map?)?['text'] ?? ''}',
                screenButton: '${(c['screen'] as Map?)?['button'] ?? ''}',
                screenAddress: (c['screen'] as Map?)?['address'] == true,
                icon: c['icon']?.toString(),
                version: c['version']?.toString(),
                onInstall: _ints(c['on_install']),
                onUninstall: _ints(c['on_uninstall']),
                onOpen: c['on_open']?.toString(),
              ),
          ],
        ),
    ],
    chats: {
      for (final e in ((p['chats'] as Map?) ?? {}).entries)
        '${e.key}': [
          for (final c in (e.value as List).cast<Map>())
            AmbientChat('${c['name'] ?? ''}', '${c['preview'] ?? ''}', sender: c['sender']?.toString()),
        ],
    },
  );
}

/// Las páginas de Balsa del capítulo, ya resueltas (script.md §2.10.1): el bloque `version` lleva la
/// versión publicada en el capítulo (o no sale) y un `link` a una página que no existe no se pinta.
List<WebPage> _resolveWeb(List<WebPage> pages, WebCatalog sites, int chapter) {
  final urls = {for (final p in pages) p.url};
  return [
    for (final p in pages)
      WebPage(
        url: p.url,
        title: p.title,
        theme: p.theme,
        accent: p.accent,
        dark: p.dark,
        blocks: [
          for (final b in p.blocks)
            if (b.kind == WebBlockKind.version)
              ?_versionBlock(b.value, sites.publishedVersion(b.value, chapter))
            else if (b.kind != WebBlockKind.link || urls.contains(b.to))
              b,
        ],
      ),
  ];
}

WebBlock? _versionBlock(String id, String? v) => v == null ? null : WebBlock(WebBlockKind.version, value: v, to: id);

/// Lee el catálogo común de webs (`content/web/sites.yaml`, script.md §2.10.1).
WebCatalog parseWebCatalog(String yamlText) {
  final doc = _plain(loadYaml(yamlText));
  if (doc is! Map) return WebCatalog.empty;
  return WebCatalog(
    published: {
      for (final e in ((doc['published'] as Map?) ?? const {}).entries)
        '${e.key}': {for (final v in ((e.value as Map?) ?? const {}).entries) ?int.tryParse('${v.key}'): '${v.value}'},
    },
    sites: [
      for (final s in ((doc['sites'] as List?) ?? const []).cast<Map>())
        WebSite(
          chapter: (s['chapter'] as num?)?.toInt() ?? 0,
          app: s['app']?.toString(),
          copy: s['copy']?.toString(),
          page: WebPage(
            url: '${s['url']}',
            title: '${s['title'] ?? ''}',
            theme: s['theme']?.toString(),
            accent: s['accent']?.toString(),
            dark: s['dark'] as bool?,
            blocks: [for (final b in ((s['blocks'] as List?) ?? const []).cast<Map>()) ?_webBlock(b)],
          ),
        ),
    ],
  );
}

/// Un bloque de una página de Balsa (script.md §2.10): una sola clave.
WebBlock? _webBlock(Map b) {
  if (b.isEmpty) return null;
  final key = '${b.keys.first}';
  final v = b[key];
  return switch (key) {
    'icon' => WebBlock(WebBlockKind.icon, value: '$v'),
    'heading' => WebBlock(WebBlockKind.heading, text: gtextOf(v)),
    'text' => WebBlock(WebBlockKind.text, text: gtextOf(v)),
    'button' => WebBlock(WebBlockKind.button, text: gtextOf(v)),
    'fields' => WebBlock(
      WebBlockKind.fields,
      count: ((v as Map?)?['count'] as num?)?.toInt() ?? 12,
      think: [for (final t in ((v?['think'] as List?) ?? const [])) gtextOf(t)!],
    ),
    'link' => WebBlock(WebBlockKind.link, to: '${(v as Map)['to']}', text: gtextOf(v['text'])),
    'seal' => WebBlock(WebBlockKind.seal, value: '${(v as Map)['value'] ?? ''}', text: gtextOf(v['label'])),
    // script.md §2.10.1: el id de la app o la copia; [_resolveWeb] pone la versión publicada.
    'version' => WebBlock(WebBlockKind.version, value: '$v'),
    // Capítulo 8 (specs/08-the-fortress.md §9.6, §9.7 y §15.8b).
    'product' => WebBlock(
      WebBlockKind.product,
      product: WebProduct(
        name: gtextOf((v as Map)['name']) ?? const GText.plain(''),
        tagline: gtextOf(v['tagline']) ?? const GText.plain(''),
        priceUsd: (v['price_usd'] as num?)?.toInt() ?? 0,
        device: '${v['device'] ?? 'small'}',
        shipsToCuba: v['ships_to_cuba'] == true,
      ),
    ),
    'boards' => WebBlock(
      WebBlockKind.boards,
      boards: [
        for (final bd in ((v as List?) ?? const []).cast<Map>())
          WebBoard(
            device: '${bd['device'] ?? 'small'}',
            label: gtextOf(bd['label']) ?? const GText.plain(''),
            priceUsd: (bd['price_usd'] as num?)?.toInt() ?? 0,
          ),
      ],
    ),
    'limits' => WebBlock(WebBlockKind.limits, text: gtextOf(v)),
    'mempool' => const WebBlock(WebBlockKind.mempool),
    'recent_blocks' => const WebBlock(WebBlockKind.recentBlocks),
    'your_tx' => const WebBlock(WebBlockKind.yourTx),
    _ => null,
  };
}

// --- Indicador -----------------------------------------------------------------

SalaryBlock _parseSalary(Map s) {
  return SalaryBlock(
    title: _gtext(s['title'])!,
    rateLabel: _gtext(s['rate_label'])!,
    usdLabel: _gtext(s['usd_label']),
    buysLabel: _gtext(s['buys_label']),
    sourceNote: _gtext(s['source_note']),
    cup: (s['cup'] as num).toInt(),
    products: [for (final p in (s['products'] as List).cast<Map>()) Product('${p['id']}', _gtext(p['label'])!)],
    moments: [
      for (final m in (s['moments'] as List).cast<Map>())
        Moment(
          id: '${m['id']}',
          label: _gtext(m['label']),
          rate: m['rate'] as num,
          cup: (m['cup'] as num?)?.toInt(),
          usd: m['usd'] as num,
          prices: _intMap(m['prices']),
          units: _intMap(m['units']),
        ),
    ],
  );
}

Map<String, int> _intMap(Object? raw) => {
  for (final e in ((raw as Map?) ?? {}).entries) '${e.key}': (e.value as num).round(),
};

// --- Preguntas -----------------------------------------------------------------

Map<String, QuizSet> _parseQuizzes(String yamlText, List<String> errors) {
  final doc = _plain(loadYaml(yamlText)) as Map;
  final out = <String, QuizSet>{};
  for (final s in (doc['sets'] as List).cast<Map>()) {
    final set = QuizSet(
      id: '${s['id']}',
      title: _gtext(s['title'])!,
      subtitle: _gtext(s['subtitle']),
      start: _gtext(s['start'])!,
      later: _gtext(s['later'])!,
      done: _gtext(s['done'])!,
      showResults: (s['show_results'] as bool?) ?? false,
      questions: [
        for (final q in (s['questions'] as List).cast<Map>())
          Question('${q['id']}', q['chapter'] as int, _gtext(q['text'])!, [
            for (final o in (q['options'] as List).cast<Map>())
              QuizOption(
                '${o['id']}',
                _gtext(o['text'])!,
                correct: (o['correct'] as bool?) ?? false,
                dontKnow: (o['dont_know'] as bool?) ?? false,
              ),
          ]),
      ],
    );
    if (out.containsKey(set.id)) errors.add('questions: conjunto repetido ${set.id}');
    out[set.id] = set;
  }
  return out;
}

// --- Validación mínima ---------------------------------------------------------

void _validate(Chapter ch, Set<String>? speakers, List<String> errors) {
  if (ch.scenes.length != ch.sceneIndex.length) errors.add('Hay ids de escena repetidos');
  if (!ch.scenes.any((s) => s.kind != 'setup')) errors.add('No hay escenas jugables');

  bool targetOk(Scene s, String t) =>
      reservedTargets.contains(t) || ch.sceneIndex.containsKey(t) || s.lineIndex.containsKey(t);

  for (final s in ch.scenes) {
    final where = s.id;
    if (s.lines.length != s.lineIndex.length) errors.add('$where: ids de línea repetidos');
    if (s.next != null && !targetOk(s, s.next!)) errors.add('$where: next apunta a ${s.next}');
    if (s.kind == 'quiz') {
      if (!ch.quizzes.containsKey(s.quiz)) errors.add('$where: no existe el conjunto ${s.quiz}');
      if (s.onSkip == null || !targetOk(s, s.onSkip!)) errors.add('$where: on_skip no válido');
      if (s.next == null) errors.add('$where: quiz sin next');
    }
    if (s.hud != null && ch.salary == null) errors.add('$where: hud sin bloque salary');
    for (final c in s.overlays?.cards ?? const <OverlayCard>[]) {
      if (ch.salary == null || !ch.salary!.products.any((p) => p.id == c.product)) {
        errors.add('$where: tarjeta con producto desconocido ${c.product}');
      }
    }
    for (final l in s.lines) {
      final lw = '${s.id}/${l.id}';
      if (l.goto != null && !targetOk(s, l.goto!)) errors.add('$lw: goto apunta a ${l.goto}');
      for (final c in l.choices ?? const <Choice>[]) {
        if (!targetOk(s, c.goto)) errors.add('$lw: opción apunta a ${c.goto}');
      }
      if (l.speaker != null && speakers != null && !speakers.contains(l.speaker)) {
        errors.add('$lw: personaje desconocido ${l.speaker}');
      }
      if (l.text != null && l.speaker == null && s.kind != 'setup') errors.add('$lw: texto sin speaker');
      if (l.salary != null && ch.salary?.momentIndex[l.salary] == null) {
        errors.add('$lw: momento desconocido ${l.salary}');
      }
      final a = l.awaitSpec;
      if (a?.kind == AwaitKind.app && (a!.value == 'lockscreen' || a.value == 'home')) {
        errors.add('$lw: await app no admite ${a.value}');
      }
      if (a?.kind == AwaitKind.install && !ch.phone.store.any((i) => i.app == a!.value)) {
        errors.add('$lw: ${a!.value} no está en phone.store');
      }
      if (a?.kind == AwaitKind.barter) {
        final mg = ch.minigames[a!.value];
        if (mg is! BarterSpec || !mg.chat) errors.add('$lw: ${a.value} no es un trueque con view: chat');
      }
      if (a?.kind == AwaitKind.update && !ch.phone.store.any((i) => i.app == a!.value && i.version != null)) {
        errors.add('$lw: ${a!.value} no está en phone.store con version');
      }
      if ((a?.kind == AwaitKind.openOrder || a?.kind == AwaitKind.takeOrder || a?.kind == AwaitKind.createOrder) &&
          ch.mostron?.order(a!.value) == null) {
        errors.add('$lw: ${a!.value} no es una orden de mostron');
      }
      if ((l.trade != null || l.tuzonaIncome != null || l.tuzonaOutgoing != null) &&
          ch.mostron?.order(l.trade ?? l.tuzonaIncome?.order ?? l.tuzonaOutgoing!.order) == null) {
        errors.add('$lw: orden desconocida');
      }
      if (a?.kind == AwaitKind.chooseNode && ch.mostron?.nodePicker?.node(a!.value) == null) {
        errors.add('$lw: ${a!.value} no es un nodo de mostron.node_picker');
      }
      if ((a?.kind == AwaitKind.browser || a?.kind == AwaitKind.browserBar) && ch.phone.page(a!.value) == null) {
        errors.add('$lw: ${a.value} no es una página de phone.web');
      }
      if (a?.kind == AwaitKind.browserSearch && ch.phone.search(a!.value) == null) {
        errors.add('$lw: ${a.value} no es una búsqueda de phone.web.searches');
      }
      if (l.link != null && ch.phone.page(l.link) == null) errors.add('$lw: link ${l.link} no está en phone.web');
      if (a?.kind == AwaitKind.bluetooth && l.bluetooth == null) errors.add('$lw: await bluetooth sin bluetooth');
      if (a?.kind == AwaitKind.uninstall && ch.phone.copy(a!.value!) == null) {
        errors.add('$lw: ${a.value} no es una copia de phone.store');
      }
      for (final v in [...l.set.keys, ...l.setStr.keys, ?l.condition?.variable]) {
        if (!ch.hasVar(v)) errors.add('$lw: variable no declarada $v');
      }
    }
    if (s.kind == 'minigame') {
      if (!ch.minigames.containsKey(s.minigame)) errors.add('$where: no existe el minijuego ${s.minigame}');
      if (s.next == null) errors.add('$where: minijuego sin next');
    }
  }
  for (final v in ch.inherit) {
    if (!ch.hasVar(v)) errors.add('inherit: variable no declarada $v');
  }
  for (final i in ch.phone.store) {
    for (final c in i.copies) {
      if (c.onOpen != null && ch.sceneIndex[c.onOpen]?.detour != true) {
        errors.add('phone.store/${c.id}: on_open no es una escena detour');
      }
      for (final v in [...c.onInstall.keys, ...c.onUninstall.keys]) {
        if (!ch.initialState.containsKey(v)) errors.add('phone.store/${c.id}: variable no declarada $v');
      }
    }
  }
}

// --- Utilidades ----------------------------------------------------------------

GText? _gtext(Object? raw) => gtextOf(raw);

/// Convierte YamlMap/YamlList en Map/List normales.
Object? _plain(Object? node) {
  if (node is YamlMap) return {for (final e in node.entries) '${e.key}': _plain(e.value)};
  if (node is YamlList) return [for (final e in node) _plain(e)];
  return node;
}
