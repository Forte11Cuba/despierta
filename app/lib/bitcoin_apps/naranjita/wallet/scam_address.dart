// Dirección del estafador de las copias de Apklisto (`screen.address: true`, script.md §2.1).
//
// No sale de la semilla del jugador: se deriva de una semilla fija del motor, que no se muestra
// nunca, por la misma ruta de pruebas que Naranjita (BIP84 regtest, `bcrt1q…`). Así es la misma en
// cada partida (si la copia vuelve en el capítulo 7, será la misma) y se comprueba en los tests.
//
// Derivar cuesta 2048 rondas de PBKDF2, así que la dirección va ya calculada en
// [scamAddress]; el test `naranjita_wallet_test.dart` comprueba que sale de [scamMnemonic].
// Como todas las semillas del juego, esta se da por comprometida: no tiene ni tendrá fondos.

/// Semilla fija del motor para la dirección del estafador. Nunca se muestra.
const scamMnemonic = 'badge silent meat better switch tissue pass ski echo message feed rubber';

/// `deriveRegtestAddress(scamMnemonic)`, ya calculada.
const scamAddress = 'bcrt1qvsnhhwspf8x2d8ywjwqcd2ymswm0m2up4z7tmn';
