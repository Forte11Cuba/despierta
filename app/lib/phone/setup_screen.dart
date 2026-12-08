import 'package:flutter/material.dart';

import '../engine/model.dart';
import '../engine/story_engine.dart';

/// `kind: setup`: la configuración de un teléfono nuevo (nombre y género).
/// Los textos salen del guion; los botones de confirmar son iconos para no inventar texto.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.engine});

  final StoryEngine engine;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.engine.currentLine!;
    final title = l.title ?? widget.engine.scene.lines.first.title;
    return ColoredBox(
      color: const Color(0xFFF4F5F6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(title, style: const TextStyle(fontSize: 14, color: Color(0xFF6B7178), letterSpacing: 0.3)),
            const SizedBox(height: 12),
            Text(
              l.text!.resolve(Gender.n),
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500, color: Color(0xFF22262A)),
            ),
            const SizedBox(height: 24),
            if (l.input == 'name') ..._name() else ..._gender(l),
            const SizedBox(height: 16),
            if (l.hint != null)
              Text(
                l.hint!.resolve(Gender.n),
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF6B7178), height: 1.35),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _name() => [
    TextField(
      controller: _ctl,
      autofocus: true,
      maxLength: 20,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 20),
      onChanged: (_) => setState(() {}),
      onSubmitted: (v) => widget.engine.submitName(v),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        suffixIcon: IconButton.filled(
          icon: const Icon(Icons.arrow_forward),
          style: IconButton.styleFrom(backgroundColor: const Color(0xFF3A4046)),
          onPressed: _ctl.text.trim().isEmpty ? null : () => widget.engine.submitName(_ctl.text),
        ),
      ),
    ),
  ];

  List<Widget> _gender(Line l) => [
    for (final g in Gender.values)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF22262A),
            textStyle: const TextStyle(fontSize: 17),
          ),
          onPressed: () => widget.engine.submitGender(g),
          child: Text(l.options[g] ?? ''),
        ),
      ),
  ];
}
