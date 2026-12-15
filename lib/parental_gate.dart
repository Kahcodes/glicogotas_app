import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<bool> solicitarAutorizacao(BuildContext context, String aviso) async {
  final autorizado = await showDialog<bool>(
    context: context,
    builder: (_) => _AutorizacaoDialog(aviso: aviso),
  );
  return autorizado == true;
}

class _AutorizacaoDialog extends StatefulWidget {
  const _AutorizacaoDialog({required this.aviso});

  final String aviso;

  @override
  State<_AutorizacaoDialog> createState() => _AutorizacaoDialogState();
}

class _AutorizacaoDialogState extends State<_AutorizacaoDialog> {
  final _random = Random.secure();
  final _resposta = TextEditingController();
  late int _primeiro;
  late int _segundo;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _novoDesafio();
  }

  void _novoDesafio() {
    _primeiro = 13 + _random.nextInt(17);
    _segundo = 6 + _random.nextInt(4);
  }

  @override
  void dispose() {
    _resposta.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    if (int.tryParse(_resposta.text) == _primeiro * _segundo) {
      Navigator.pop(context, true);
      return;
    }
    _resposta.clear();
    setState(() {
      _erro = 'Resposta incorreta. Resolva a nova conta.';
      _novoDesafio();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      icon: const Icon(Icons.lock_outline, color: Color(0xFF680DDF)),
      title: const Text('Área dos responsáveis'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.aviso),
          const SizedBox(height: 16),
          const Text('Peça a um adulto para resolver a conta e autorizar o acesso.'),
          const SizedBox(height: 12),
          TextField(
            controller: _resposta,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(
              labelText: 'Quanto é $_primeiro × $_segundo?',
              errorText: _erro,
              errorMaxLines: 3,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _confirmar(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _confirmar,
          child: const Text('Autorizar'),
        ),
      ],
    );
  }
}
