// Naranjita 1.3, Lightning: el canal con el nodo de Naranjita, las facturas y los pagos (modelo y
// codificación). Las cifras son las del diseño de la persona (9 dic 2026): 10 000 de la cadena →
// 200 de comisión + 9 800 de capacidad; pagar 8 000 deja 1 800 y hueco para 8 000.

import 'dart:convert';

import 'package:despierta/bitcoin_apps/naranjita/lightning/invoice.dart';
import 'package:despierta/bitcoin_apps/naranjita/lightning/ln_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_chain.dart';
import 'package:despierta/bitcoin_apps/naranjita/naranjita_state.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/bech32.dart';
import 'package:despierta/engine/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

const _seed = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';
const _day = 4;

NaranjitaState _wallet() => NaranjitaState(
  mnemonic: _seed,
  welcomed: true,
  version: '1.3',
  verified: true,
  movements: [NaranjitaMovement(10000, confirmed: true, day: 3, clock: '18:20')],
)..ensureChain(6);

/// Canal abierto y confirmado con los 10 000.
NaranjitaState _open() {
  final w = _wallet();
  expect(w.openChannel(10000, day: _day, clock: '9:00'), isNull);
  w.addBlocks(1);
  return w;
}

void main() {
  group('abrir el canal', () {
    test('10 000 de la cadena: 200 de comisión y 9 800 de capacidad, todo de tu lado', () {
      final w = _wallet();
      final tip = w.tip!;
      expect(w.balance, 10000);
      expect(w.openChannel(10000, day: _day, clock: '9:00'), isNull);
      final c = w.channel!;
      expect(c.openFee, 200);
      expect(c.capacity, 9800);
      expect(c.local, 9800);
      expect(c.remote, 0);
      expect(c.local + c.remote, c.capacity);
      // Sale de la cadena en cuanto se firma, aunque esté pendiente.
      expect(w.balance, 0);
      final m = w.openMovement(c)!;
      expect(m.sats, -10000);
      expect(m.isChannelOpen, isTrue);
      expect(m.confirmed, isFalse);
      expect(c.pending, isTrue);
      expect(c.fundingTip, tip);
    });

    test('la apertura entra en el bloque siguiente', () {
      final w = _wallet();
      final tip = w.tip!;
      w.openChannel(10000);
      final c = w.channel!, m = w.openMovement(c)!;
      w.addBlocks(1);
      expect(c.pending, isFalse);
      expect(c.fundingHeight, tip + 1);
      expect(m.confirmed, isTrue);
      expect(m.height, tip + 1);
      expect(w.confirmations(m), 1);
      w.addBlocks(2);
      expect(c.fundingHeight, tip + 1);
      expect(w.confirmations(m), 3);
    });

    test('`confirm` de un cobro no confirma la apertura por su cuenta, pero el bloque sí', () {
      final w = _wallet();
      w.openChannel(10000);
      w.receive(500, day: _day, clock: '9:10');
      expect(w.lastPending!.sats, 500);
      w.confirmLast();
      final m = w.openMovement(w.channel!)!;
      expect(m.confirmed, isTrue);
      expect(w.movements.where((x) => x.sats == 500).single.height, m.height);
      expect(w.balance, 500);
    });

    test('no se abre sin sats confirmados, con menos que la comisión ni dos veces', () {
      final w = _wallet();
      expect(w.openChannel(10001), LnError.notEnoughOnChain);
      expect(w.openChannel(200), LnError.tooSmall);
      expect(w.openChannel(10000), isNull);
      expect(w.openChannel(100), LnError.channelExists);
    });

    test('con el canal pendiente no se paga ni se cobra', () {
      final w = _wallet()..openChannel(10000);
      final t = w.addInvoiceFrom('Tomás', 1000, 'x');
      expect(w.payInvoice(t.code), LnError.channelPending);
      final mine = w.createInvoice(100, 'y');
      expect(w.receiveInvoice(mine.code), LnError.channelPending);
    });
  });

  group('pagar y recibir', () {
    test('pagar 8 000 a Tomás deja 1 800 de tu lado y hueco para 8 000, sin comisión', () {
      final w = _open();
      final inv = w.addInvoiceFrom('Tomás', 8000, 'Rebobinar turbina', day: _day, clock: '9:30');
      final tip = w.tip, moves = w.movements.length;
      expect(w.payInvoice(inv.code, day: _day, clock: '9:31'), isNull);
      expect(w.lightning.sendable, 1800);
      expect(w.lightning.receivable, 8000);
      expect(w.channel!.capacity, 9800);
      final p = w.lightning.lastPayment!;
      expect(p.sats, 8000);
      expect(p.fee, 0);
      expect(p.incoming, isFalse);
      expect(p.peer, 'Tomás');
      // Sin bloque: la cadena no se mueve y no hay movimiento en la cadena.
      expect(w.tip, tip);
      expect(w.movements.length, moves);
    });

    test('con el canal lleno, recibir no cabe', () {
      final w = _open();
      final inv = w.createInvoice(8000, 'Para la turbina', day: _day, clock: '9:00');
      expect(w.receiveInvoice(inv.code, day: _day, clock: '9:05'), LnError.noRoom);
      expect(w.lightning.failed!.sats, 8000);
      expect(w.lightning.failed!.room, 0);
      expect(inv.paid, isFalse);
      expect(w.lightning.sendable, 9800);
    });

    test('tras pagar 8 000: recibir 8 000 cabe, 8 001 no', () {
      final w = _open();
      w.payInvoice(w.addInvoiceFrom('Tomás', 8000, 'Rebobinar turbina').code);
      final big = w.createInvoice(8001, 'uno más');
      expect(w.receiveInvoice(big.code), LnError.noRoom);
      final ok = w.createInvoice(8000, 'justo');
      expect(w.receiveInvoice(ok.code), isNull);
      expect(w.lightning.failed, isNull);
      expect(w.lightning.sendable, 9800);
      expect(w.lightning.receivable, 0);
      expect(w.lightning.lastPayment!.incoming, isTrue);
    });

    test('`receive_ln` paga la última factura del jugador', () {
      final w = _open();
      w.payInvoice(w.addInvoiceFrom('Tomás', 8000, 'x').code);
      w.createInvoice(8000, 'Para lo que haga falta');
      expect(w.receiveLn(8000), isNull);
      expect(w.lightning.invoices.where((i) => i.mine).single.paid, isTrue);
    });

    test('una factura sirve una vez', () {
      final w = _open();
      final inv = w.addInvoiceFrom('Tomás', 1000, 'x');
      expect(w.payInvoice(inv.code), isNull);
      expect(w.payInvoice(inv.code), LnError.alreadyPaid);
      expect(w.lightning.sendable, 8800);
      final mine = w.createInvoice(500, 'y');
      expect(w.receiveInvoice(mine.code), isNull);
      expect(w.receiveInvoice(mine.code), LnError.alreadyPaid);
    });

    test('una factura caducada no vale (1 hora)', () {
      final w = _open();
      final inv = w.addInvoiceFrom('Tomás', 1000, 'x', day: _day, clock: '9:00');
      expect(w.lightning.checkPay(inv.code, gameMinutes(_day, '9:59')), isNull);
      expect(w.payInvoice(inv.code, day: _day, clock: '10:00'), LnError.expired);
      final mine = w.createInvoice(100, 'y', day: _day, clock: '9:00');
      expect(w.receiveInvoice(mine.code, day: _day + 1, clock: '8:00'), LnError.expired);
    });

    test('no se paga más de lo que hay de tu lado, ni una factura propia, ni una inventada', () {
      final w = _open();
      expect(w.payInvoice(w.addInvoiceFrom('Tomás', 9801, 'x').code), LnError.notEnough);
      expect(w.payInvoice(w.createInvoice(100, 'mía').code), LnError.ownInvoice);
      final foreign = encodeInvoice(sats: 100, note: 'z', minutes: 0, salt: 'otro');
      expect(w.payInvoice(foreign), LnError.invalid);
      expect(w.payInvoice('hola'), LnError.invalid);
    });

    test('sin canal, ni pagar ni recibir', () {
      final w = _wallet();
      expect(w.payInvoice(w.addInvoiceFrom('Tomás', 100, 'x').code), LnError.noChannel);
      expect(w.receiveInvoice(w.createInvoice(100, 'y').code), LnError.noChannel);
    });
  });

  group('facturas', () {
    test('importe en la parte legible, como BOLT11', () {
      expect(invoiceAmountPart(15000), '150u');
      expect(invoiceAmountPart(8000), '80u');
      expect(invoiceAmountPart(8001), '80010n');
      expect(invoiceAmountPart(100000), '1m');
    });

    test('empiezan igual con el mismo importe; el final cambia', () {
      final w = _wallet();
      final a = w.createInvoice(8000, 'Para la turbina', day: _day, clock: '9:00');
      final b = w.createInvoice(8000, 'Para la turbina', day: _day, clock: '9:00');
      expect(a.code, startsWith('lnbcrt80u1p'));
      expect(b.code.substring(0, 11), a.code.substring(0, 11));
      expect(a.code, isNot(b.code));
      expect(a.code.substring(a.code.length - 8), isNot(b.code.substring(b.code.length - 8)));
      expect(a.code.length, greaterThan(200));
      // Siempre la misma para los mismos datos (determinista).
      expect(
        encodeInvoice(sats: 8000, note: 'n', minutes: 7, salt: 's'),
        encodeInvoice(sats: 8000, note: 'n', minutes: 7, salt: 's'),
      );
    });

    test('se lee el importe y la nota; una letra cambiada la invalida', () {
      final code = encodeInvoice(sats: 15000, note: 'Para la turbina', minutes: 4 * 1440 + 600, salt: 'x');
      final d = decodeInvoice(code);
      expect(d.kind, InvoiceKind.regtest);
      expect(d.sats, 15000);
      expect(d.note, 'Para la turbina');
      expect(decodeInvoice('lightning:${code.toUpperCase()}').sats, 15000);
      expect(decodeInvoice(' ${code.substring(0, 40)}\n${code.substring(40)} ').kind, InvoiceKind.regtest);
      final i = code.length - 10;
      final altered = code.replaceRange(i, i + 1, code[i] == 'q' ? 'p' : 'q');
      expect(decodeInvoice(altered).kind, InvoiceKind.invalid);
    });

    test('una factura de la red real no se acepta nunca', () {
      final w = _open();
      final real = bech32Encode('lnbc80u', [for (var i = 0; i < 120; i++) i % 32]);
      expect(decodeInvoice(real).kind, InvoiceKind.otherNetwork);
      expect(w.payInvoice(real), LnError.otherNetwork);
    });
  });

  group('guardar y cargar', () {
    test('ida y vuelta por JSON con el canal pendiente; la cadena de la partida lo confirma', () {
      final w = _wallet();
      w.openChannel(10000, day: _day, clock: '9:00');
      final tip = w.tip!;
      final json = jsonDecode(jsonEncode(w.toJson())) as Map;
      final back = NaranjitaState.fromJson(json);
      expect(back.channel!.capacity, 9800);
      expect(back.channel!.pending, isTrue);
      expect(back.balance, 0);
      // Al engancharla a la partida, con un bloque más en la cadena, la apertura entra.
      final g = GameState(chapterId: 'c', sceneId: 's', vars: {}, naranjita: back, chain: SimChain(tip + 1));
      expect(g.naranjita!.channel!.fundingHeight, tip + 1);
      expect(g.naranjita!.openMovement(g.naranjita!.channel!)!.confirmed, isTrue);
    });

    test('facturas, pagos, "No cabe" y el orden se conservan', () {
      final w = _open();
      final t = w.addInvoiceFrom('Tomás', 8000, 'Rebobinar turbina', fee: 0, day: _day, clock: '9:30');
      w.payInvoice(t.code, day: _day, clock: '9:31');
      final big = w.createInvoice(8001, 'grande', day: _day, clock: '9:40');
      w.receiveInvoice(big.code, day: _day, clock: '9:41');
      final back = NaranjitaState.fromJson(jsonDecode(jsonEncode(w.toJson())) as Map)..chain = w.chain;
      expect(back.lightning.sendable, 1800);
      expect(back.lightning.receivable, 8000);
      expect(back.lightning.find(t.code)!.paid, isTrue);
      expect(back.payInvoice(t.code, day: _day, clock: '9:50'), LnError.alreadyPaid);
      expect(back.lightning.failed!.sats, 8001);
      expect(back.lightning.payments.single.note, 'Rebobinar turbina');
      expect(back.seq, w.seq);
      expect(back.channel!.fundingHeight, w.channel!.fundingHeight);
    });

    test('una partida de antes de la 1.3 carga sin nada de Lightning', () {
      final old = {
        'mnemonic': _seed,
        'address': null,
        'welcomed': true,
        'version': '1.2',
        'prints': <String>[],
        'movements': [
          {'sats': 10000, 'ok': true, 'day': 3, 'height': 2500},
        ],
      };
      final w = NaranjitaState.fromJson(old);
      expect(w.lightning.isEmpty, isTrue);
      expect(w.channel, isNull);
      expect(w.balance, 10000);
      expect(w.seq, 0);
      expect(w.toJson().containsKey('ln'), isFalse);
    });

    test('borrar y recuperar la wallet devuelve el canal (copia en el nodo de Naranjita)', () {
      final w = _open();
      w.payInvoice(w.addInvoiceFrom('Tomás', 8000, 'x').code);
      w.wipe();
      expect(w.channel, isNull);
      expect(w.restore(_seed.split(' '), (_) => true), RestoreResult.ok);
      expect(w.lightning.sendable, 1800);
      expect(w.balance, 0);
    });
  });
}
