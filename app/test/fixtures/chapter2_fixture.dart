// Guion de prueba propio para el capítulo 2 (no es el guion real): los dos minijuegos con las
// cifras de la spec (specs/02-everyones-ledger.md §5 y §6) y Naranjita 1.1 (§7). Los textos son
// marcadores; lo que se prueba es la mecánica.

import 'package:despierta/engine/loader.dart';
import 'package:despierta/engine/model.dart';

const ch2Fixture = r'''
chapter: 2
id: fixture-2
title: Fixture
state: { salto: 0 }
phone:
  installed: [apklisto, susurro, naranjita]
  store:
    - { app: naranjita, publisher: Equipo Naranjita, version: "1.1", text: Wallet. }
naranjita:
  version: "1.1"
  whats_new: Ver en qué bloque está cada movimiento.
  chain: { confirmations: 197 }
  fallback: { receive: 21000 }
minigames:
  ledger:
    type: ledger
    labels: { accounts: Cuentas, payments: Pagos de esta noche, you: Tú, points: puntos, record: Anotar, reject: No le alcanza, finish: Terminar }
    people:
      - { id: tu, player: true }
      - { id: rolando, name: Rolando }
      - { id: mayra, name: Mayra }
      - { id: mercy, name: Mercy }
      - { id: yosvany, name: Yosvany }
    start: { tu: 0, rolando: 40, mayra: 30, mercy: 30, yosvany: 50 }
    hints:
      payment: [Pista uno., Pista dos.]
      double_spend: Pista doble.
      finish: Pista fin.
    steps:
      - say: { name: mayra, text: "—Mira si le alcanza." }
      - payment: { from: rolando, to: mayra, amount: 10, text: "—Le paso 10 a Mayra.", line: Rolando paga 10 a Mayra, valid: true, balances: { rolando: 30, mayra: 40 }, wrong: { name: mayra, text: "—Mira otra vez." } }
      - payment: { from: mercy, to: rolando, amount: 50, text: "—Le paso 50 a Rolando.", line: Mercy paga 50 a Rolando, valid: false, wrong: { name: mayra, text: "—Mira cuánto tiene Mercy." } }
      - say: { name: mercy, text: "—Era para ver." }
      - payment: { from: mayra, to: tu, amount: 20, text: "—{nombre}, te paso 20.", line: "Mayra paga 20 a {nombre}", valid: true, balances: { mayra: 20, tu: 20 }, wrong: { name: mayra, text: "—Mira otra vez." } }
      - double_spend:
          question: Yosvany tiene 50. ¿Qué anotas?
          payments:
            - { id: a-mercy, from: yosvany, to: mercy, amount: 40, text: "—Mercy, te paso 40.", line: Yosvany paga 40 a Mercy, option: Anotar el de Mercy, balances: { yosvany: 10, mercy: 70 } }
            - { id: a-rolando, from: yosvany, to: rolando, amount: 40, text: "—Rolando, te paso 40.", line: Yosvany paga 40 a Rolando, option: Anotar el de Rolando, balances: { yosvany: 10, rolando: 70 } }
          both: Anotar los dos
          both_wrong: "No le alcanza para los dos: tiene 50."
          split: { mercy: a-mercy, yosvany: a-mercy, rolando: a-rolando, mayra: a-rolando }
      - say: { name: mayra, text: "—Ahora no coinciden." }
      - finish: true
  dice:
    type: dice
    labels: { rule: La regla, you: Tú, points: puntos, checker: Solo comprueba, roll: Tirar, check: Comprobar, copy: Copiar la página, reject: Rechazar, tamper: A ver qué pasa, schedule: Pasar páginas, finish: Terminar, page: Página, reward: Premio para, check_dice: Dados, check_payments: Pagos, payments_ok: A cada uno le alcanza, payments_bad: A alguien no le alcanza, check_reward: Premio del minero, pages: Páginas, more: "Y así, cada vez la mitad.", limit: Nunca llega a, total: Puntos que habrá en total }
    rule:
      text: [Gana quien saque 3 o menos con dos dados., "Premio: 50 puntos por página. Cada 4 páginas, la mitad.", Toda página lleva el sello de la anterior., "La tirada vale solo para la página tal como está escrita. Si la cambias, hay que tirar otra vez."]
      target: 3
      reward: 50
      halving_every: 4
      first_page: 4
    miners:
      - { id: tu, player: true }
      - { id: rolando, name: Rolando }
      - { id: mayra, name: Mayra }
      - { id: yosvany, name: Yosvany }
    checkers:
      - { id: mercy, name: Mercy }
    start: { tu: 0, rolando: 40, mayra: 30, mercy: 30, yosvany: 50 }
    hints: { roll: Toca Tirar., check: Toca Comprobar., copy: Copia., reject: Rechaza., tamper: Toca., predict: Elige., schedule: Toca Pasar páginas., finish: Toca Terminar. }
    steps:
      - say: { name: mayra, text: "—Cada uno tira." }
      - round:
          rolls: 3
          winner: rolando
          dice: [1, 2]
          page:
            number: 4
            lines:
              - { from: rolando, to: mayra, amount: 10, text: Rolando paga 10 a Mayra }
              - { from: mayra, to: tu, amount: 20, text: "Mayra paga 20 a {nombre}" }
              - { from: yosvany, to: rolando, amount: 40, text: Yosvany paga 40 a Rolando }
            reward: 50
          valid: true
          strike: { from: yosvany, to: mercy, amount: 40, text: Yosvany paga 40 a Mercy }
          wrong: "Mira la lista: todo tiene ✓."
      - say: { name: rolando, text: "—Nunca fueron tuyos." }
      - round:
          rolls: 2
          winner: yosvany
          dice: [1, 1]
          page: { number: 5, lines: [{ from: yosvany, to: mercy, amount: 10, text: Yosvany paga 10 a Mercy }], reward: 50 }
          valid: false
          reason: Desde la página 5, el premio es 25.
          wrong: Mira el premio. ¿Qué dice la regla?
      - round:
          rolls: 3
          winner: tu
          dice: [2, 1]
          page: { number: 5, lines: [{ from: yosvany, to: mercy, amount: 10, text: Yosvany paga 10 a Mercy }], reward: 25 }
          valid: true
          auto: true
      - say: { name: yosvany, text: "—¿Y si borro mi pago?" }
      - tamper: { page: 4, remove: { from: yosvany, to: rolando, amount: 40 }, broken: 5 }
      - say: { name: mayra, text: "—Hay que tirar otra vez." }
      - say: { name: rolando, text: "—Cada página encima lo hace más difícil." }
      - predict:
          name: mercy
          text: "—¿Se acaban los puntos nuevos?"
          options: [{ text: "No, siempre saldrán más." }, { text: Sí., correct: true }, { text: Depende de Mayra. }]
      - schedule:
          rows:
            - { from: 1, to: 4, reward: 50 }
            - { from: 5, to: 8, reward: 25 }
            - { from: 9, to: 12, reward: 12.5 }
            - { from: 13, to: 16, reward: 6.25 }
          limit: 400
      - verdict: { right: "Eso: nunca habrá más de 400.", wrong: "Mira la barra: se acerca a 400 y no lo pasa." }
      - finish: true
scenes:
  - id: s1
    kind: minigame
    minigame: ledger
    next: s2
  - id: s2
    kind: minigame
    minigame: dice
    next: s6
  - id: s6
    kind: phone
    app: susurro
    clock: "10:40"
    battery: 58
    skippable: false
    lines:
      - { id: a1, speaker: system, notify: apklisto, text: "Naranjita: actualización disponible.", await: notification, hint: Toca el aviso. }
      - { id: a3, await: { update: naranjita }, hint: Toca Actualizar. }
      - { id: a4, await: { app: naranjita }, hint: Toca Abrir. }
      - { id: b1, await: tx_details, hint: Toca el movimiento. }
      - { id: b4, await: view_block, hint: Toca Ver el bloque. }
      - { id: b5, await: find_tx, hint: Busca la línea. }
      - { id: c1, block: 1, speaker: player, thought: true, text: Uno más encima. }
      - { id: c4, await: { app: susurro }, hint: Vuelve. }
    next: end
''';

Chapter loadCh2Fixture() =>
    parseChapter(ch2Fixture, speakers: {'player', 'guide', 'system'}, folder: '02-everyones-ledger');
