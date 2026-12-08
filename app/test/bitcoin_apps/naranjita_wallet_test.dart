// Derivación de la wallet de Naranjita con vectores de prueba oficiales. El capítulo 3 depende de
// que las mismas palabras regeneren la misma dirección: si algo de esto falla, no se publica.

import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:despierta/bitcoin_apps/naranjita/wallet/bech32.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/bip32.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/bip39.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/bip39_english.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/hashes.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/naranjita_wallet.dart';
import 'package:despierta/bitcoin_apps/naranjita/wallet/scam_address.dart';
import 'package:flutter_test/flutter_test.dart';

import 'bip39_vectors.dart';

Uint8List hex(String s) =>
    Uint8List.fromList([for (var i = 0; i < s.length; i += 2) int.parse(s.substring(i, i + 2), radix: 16)]);
String toHex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

// --- Base58Check, solo para comparar con los vectores (xprv, xpub, WIF) ---
const _b58 = '123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz';

String base58check(List<int> payload) {
  final data = [...payload, ...sha256(sha256(payload)).sublist(0, 4)];
  var n = BigInt.zero;
  for (final b in data) {
    n = (n << 8) | BigInt.from(b);
  }
  final out = StringBuffer();
  final base = BigInt.from(58);
  while (n > BigInt.zero) {
    out.write(_b58[(n % base).toInt()]);
    n = n ~/ base;
  }
  for (final b in data) {
    if (b != 0) break;
    out.write('1');
  }
  return out.toString().split('').reversed.join();
}

List<int> _u32(int v) => [(v >> 24) & 0xff, (v >> 16) & 0xff, (v >> 8) & 0xff, v & 0xff];

String xprv(ExtendedKey k) => base58check([
  ...hex('0488ade4'),
  k.depth,
  ..._u32(k.parentFingerprint),
  ..._u32(k.index),
  ...k.chainCode,
  0,
  ...k.privateKey,
]);

String xpub(ExtendedKey k) => base58check([
  ...hex('0488b21e'),
  k.depth,
  ..._u32(k.parentFingerprint),
  ..._u32(k.index),
  ...k.chainCode,
  ...k.publicKey,
]);

/// WIF comprimida de mainnet (formato de los vectores de BIP84).
String wif(ExtendedKey k) => base58check([0x80, ...k.privateKey, 1]);

void main() {
  group('Hashes', () {
    test('RIPEMD-160 (vectores de sus autores)', () {
      expect(toHex(ripemd160([])), '9c1185a5c5e9fc54612808977ee8f548b2258d31');
      expect(toHex(ripemd160('abc'.codeUnits)), '8eb208f7e05d987a9b044a8e98c6b087f15a0bfc');
      expect(toHex(ripemd160('message digest'.codeUnits)), '5d0689ef49d2fae572b881b123a85ffa21595f36');
      expect(toHex(ripemd160('abcdefghijklmnopqrstuvwxyz'.codeUnits)), 'f71c27109c692c1b56bbdceb5b9d2865b3708dbc');
      expect(
        toHex(ripemd160('12345678901234567890123456789012345678901234567890123456789012345678901234567890'.codeUnits)),
        '9b752e45573d4b39f4dbd3323cab82bf63326bfb',
      );
      expect(toHex(ripemd160(List.filled(1000000, 0x61))), '52783243c1697bdbe16d37f97f68f08325dc1528');
    });
  });

  group('BIP39', () {
    test('la lista de palabras es la de tools/data/bip39-english.txt', () {
      final file = File('../tools/data/bip39-english.txt').readAsStringSync().split(RegExp(r'\s+'))
        ..removeWhere((w) => w.isEmpty);
      expect(bip39English, file);
      expect(bip39English.length, 2048);
    });

    test('vectores oficiales: entropía → frase → semilla → xprv maestra', () {
      for (final (entropy, mnemonic, seed, master) in trezorVectors) {
        expect(entropyToMnemonic(hex(entropy)), mnemonic);
        expect(validateMnemonic(mnemonic), isTrue);
        final s = mnemonicToSeed(mnemonic, passphrase: 'TREZOR');
        expect(toHex(s), seed, reason: mnemonic);
        expect(xprv(ExtendedKey.master(s)), master, reason: mnemonic);
      }
    });

    test('una frase con el checksum mal no es válida', () {
      expect(validateMnemonic(List.filled(12, 'abandon').join(' ')), isFalse);
      expect(validateMnemonic('${List.filled(11, 'abandon').join(' ')} zzzz'), isFalse);
    });

    test('las frases nuevas tienen 12 palabras de la lista y checksum válido', () {
      for (var i = 0; i < 20; i++) {
        final m = newGameMnemonic();
        expect(m.split(' ').length, 12);
        expect(validateMnemonic(m), isTrue);
      }
      // Con la misma fuente de azar, la misma frase; con otra, distinta.
      expect(generateMnemonic(random: Random(1)), generateMnemonic(random: Random(1)));
      expect(newGameMnemonic(), isNot(newGameMnemonic()));
    });
  });

  group('BIP32 (vectores 1, 2 y 3 de BIP32)', () {
    test('vector 1', () {
      final m = ExtendedKey.master(hex('000102030405060708090a0b0c0d0e0f'));
      expect(
        xprv(m),
        'xprv9s21ZrQH143K3QTDL4LXw2F7HEK3wJUD2nW2nRk4stbPy6cq3jPPqjiChkVvvNKmPGJxWUtg6LnF5kejMRNNU3TGtRBeJgk33yuGBxrMPHi',
      );
      expect(
        xpub(m),
        'xpub661MyMwAqRbcFtXgS5sYJABqqG9YLmC4Q1Rdap9gSE8NqtwybGhePY2gZ29ESFjqJoCu1Rupje8YtGqsefD265TMg7usUDFdp6W1EGMcet8',
      );
      expect(
        xprv(m.derivePath("m/0'")),
        'xprv9uHRZZhk6KAJC1avXpDAp4MDc3sQKNxDiPvvkX8Br5ngLNv1TxvUxt4cV1rGL5hj6KCesnDYUhd7oWgT11eZG7XnxHrnYeSvkzY7d2bhkJ7',
      );
      expect(
        xpub(m.derivePath("m/0'/1")),
        'xpub6ASuArnXKPbfEwhqN6e3mwBcDTgzisQN1wXN9BJcM47sSikHjJf3UFHKkNAWbWMiGj7Wf5uMash7SyYq527Hqck2AxYysAA7xmALppuCkwQ',
      );
      expect(
        xprv(m.derivePath("m/0'/1/2'/2")),
        'xprvA2JDeKCSNNZky6uBCviVfJSKyQ1mDYahRjijr5idH2WwLsEd4Hsb2Tyh8RfQMuPh7f7RtyzTtdrbdqqsunu5Mm3wDvUAKRHSC34sJ7in334',
      );
      expect(
        xpub(m.derivePath("m/0'/1/2'/2/1000000000")),
        'xpub6H1LXWLaKsWFhvm6RVpEL9P4KfRZSW7abD2ttkWP3SSQvnyA8FSVqNTEcYFgJS2UaFcxupHiYkro49S8yGasTvXEYBVPamhGW6cFJodrTHy',
      );
    });

    test('vector 2', () {
      final m = ExtendedKey.master(
        hex(
          'fffcf9f6f3f0edeae7e4e1dedbd8d5d2cfccc9c6c3c0bdbab7b4b1aeaba8a5a29f9c999693908d8a8784817e7b7875726f6c696663605d5a5754514e4b484542',
        ),
      );
      expect(
        xprv(m.derivePath('m/0')),
        'xprv9vHkqa6EV4sPZHYqZznhT2NPtPCjKuDKGY38FBWLvgaDx45zo9WQRUT3dKYnjwih2yJD9mkrocEZXo1ex8G81dwSM1fwqWpWkeS3v86pgKt',
      );
      expect(
        xpub(m.derivePath("m/0/2147483647'/1/2147483646'")),
        'xpub6ERApfZwUNrhLCkDtcHTcxd75RbzS1ed54G1LkBUHQVHQKqhMkhgbmJbZRkrgZw4koxb5JaHWkY4ALHY2grBGRjaDMzQLcgJvLJuZZvRcEL',
      );
    });

    test('vector 3 (ceros a la izquierda)', () {
      final m = ExtendedKey.master(
        hex(
          '4b381541583be4423346c643850da4b320e46a87ae3d2a4e6da11eba819cd4acba45d239319ac14f863b8d5ab5a0d0c64d2e8a1e7d1457df2e5a3c51c73235be',
        ),
      );
      expect(
        xprv(m.derivePath("m/0'")),
        'xprv9uPDJpEQgRQfDcW7BkF7eTya6RPxXeJCqCJGHuCJ4GiRVLzkTXBAJMu2qaMWPrS7AANYqdq6vcBcBUdJCVVFceUvJFjaPdGZ2y9WACViL4L',
      );
    });
  });

  group('Bech32 (BIP173)', () {
    test('checksums válidos', () {
      for (final s in [
        'A12UEL5L',
        'a12uel5l',
        'an83characterlonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1tt5tgs',
        'abcdef1qpzry9x8gf2tvdw0s3jn54khce6mua7lmqqqxw',
        '11qqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqqc8247j',
        'split1checkupstagehandshakeupstreamerranterredcaperred2y9e3w',
        '?1ezyfcl',
      ]) {
        expect(bech32Decode(s), isNotNull, reason: s);
      }
    });

    test('cadenas no válidas', () {
      for (final s in [
        '\x201nwldj5',
        '\x7f1axkwrx',
        'an84characterslonghumanreadablepartthatcontainsthenumber1andtheexcludedcharactersbio1569pvx',
        'pzry9x0s0muk',
        '1pzry9x0s0muk',
        'x1b4n0q5v',
        'li1dgmt3',
        'A1G7SGD8',
        '10a06t8',
        '1qzzfhee',
      ]) {
        expect(bech32Decode(s), isNull, reason: s);
      }
    });

    test('direcciones SegWit v0', () {
      expect(
        toHex(decodeSegwitV0('bc', 'BC1QW508D6QEJXTDG4Y5R3ZARVARY0C5XW7KV8F3T4')!),
        '751e76e8199196d454941c45d1b3a323f1433bd6',
      );
      expect(
        toHex(decodeSegwitV0('tb', 'tb1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3q0sl5k7')!),
        '1863143c14c5166804bd19203356da136c985678cd4d27a1b8c6329604903262',
      );
      expect(
        segwitV0Address('bc', hex('751e76e8199196d454941c45d1b3a323f1433bd6')),
        'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4',
      );
      for (final (hrp, s) in [
        ('bc', 'tc1qw508d6qejxtdg4y5r3zarvary0c5xw7kg3g4ty'),
        ('bc', 'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t5'),
        ('bc', 'BC13W508D6QEJXTDG4Y5R3ZARVARY0C5XW7KN40WF2'),
        ('bc', 'bc1rw5uspcuh'),
        ('bc', 'BC1QR508D6QEJXTDG4Y5R3ZARVARYV98GJ9P'),
        ('tb', 'tb1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3q0sL5k7'),
        ('tb', 'tb1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3pjxtptv'),
        ('bc', 'bc1gmk9yu'),
      ]) {
        expect(decodeSegwitV0(hrp, s), isNull, reason: s);
      }
    });
  });

  group('BIP84', () {
    const abandon = 'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about';

    test('vector oficial de BIP84 (mainnet, m/84\'/0\'/0\'/0/0): misma derivación', () {
      final root = ExtendedKey.master(mnemonicToSeed(abandon));
      final k = root.derivePath("m/84'/0'/0'/0/0");
      expect(wif(k), 'KyZpNDKnfs94vbrwhJneDi77V6jF64PWPF8x5cdJb8ifgg2DUc9d');
      expect(toHex(k.publicKey), '0330d54fd0dd420a6e5f8d3624f5f3482cae350f79d5f0753bf5beef9c2d91af3c');
      expect(segwitV0Address('bc', hash160(k.publicKey)), 'bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu');
      final k1 = root.derivePath("m/84'/0'/0'/0/1");
      expect(segwitV0Address('bc', hash160(k1.publicKey)), 'bc1qnjg0jd8228aq7egyzacy8cys3knf9xvrerkf9g');
      final change = root.derivePath("m/84'/0'/0'/1/0");
      expect(segwitV0Address('bc', hash160(change.publicKey)), 'bc1q8c6fshw2dlwun7ekn9qwf37cu2rn755upcp6el');
    });

    test('ruta de pruebas m/84\'/1\'/0\'/0/0: el programa de la dirección de testnet conocida', () {
      // Dirección de testnet de esta frase y esta ruta (la usan bitcoinjs, BDK y Electrum en sus
      // tests). Regtest usa el mismo programa con otro prefijo.
      final program = decodeSegwitV0('tb', 'tb1q6rz28mcfaxtmd6v789l9rrlrusdprr9pqcpvkl')!;
      final address = deriveRegtestAddress(abandon);
      expect(decodeSegwitV0('bcrt', address), program);
      expect(address, 'bcrt1q6rz28mcfaxtmd6v789l9rrlrusdprr9pz3cppk');
    });
  });

  group('Naranjita', () {
    test('la dirección es bcrt1q, válida y siempre la misma para las mismas palabras', () {
      final m = newGameMnemonic();
      final a = deriveRegtestAddress(m);
      expect(a, startsWith('bcrt1q'));
      expect(a.length, 44); // bcrt + 1 + 33 de datos (v0 + 20 bytes) + 6 de checksum
      expect(isGameAddress(a), isTrue);
      expect(deriveRegtestAddress(m), a);
      expect(deriveRegtestAddress(newGameMnemonic()), isNot(a));
    });

    test('nunca deriva ni acepta direcciones de mainnet ni de testnet', () {
      expect(() => deriveRegtestAddress(newGameMnemonic(), path: "m/84'/0'/0'/0/0"), throwsArgumentError);
      expect(isGameAddress('bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu'), isFalse);
      expect(isGameAddress('tb1q6rz28mcfaxtmd6v789l9rrlrusdprr9pqcpvkl'), isFalse);
      expect(isGameAddress('bcrt1q6rz28mcfaxtmd6v789l9rrlrusdprr9pz3cppm'), isFalse); // checksum mal
    });
  });
  group('Dirección del estafador (screen.address)', () {
    test('sale de la semilla fija del motor, es bcrt1q válida y no es la del jugador', () {
      expect(validateMnemonic(scamMnemonic), isTrue);
      expect(deriveRegtestAddress(scamMnemonic), scamAddress, reason: 'La constante ya calculada cuadra');
      expect(isGameAddress(scamAddress), isTrue);
      expect(scamAddress, startsWith('bcrt1q'));
      expect(
        scamAddress,
        isNot(
          deriveRegtestAddress(
            'abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon abandon about',
          ),
        ),
      );
      expect(scamAddress, isNot(deriveRegtestAddress(newGameMnemonic())));
    });
  });
}
