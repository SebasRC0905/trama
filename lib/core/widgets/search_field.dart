import 'package:flutter/material.dart';

import '../core_theme.dart';

/// Campo de búsqueda con icono y botón para limpiar.
class SearchField extends StatefulWidget {
  final String hint;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.hint, required this.onChanged});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

// Es StatefulWidget porque guarda el texto escrito en un TextEditingController.
class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Botón X: borra el texto y avisa a la pantalla que la búsqueda está vacía.
  void _limpiar() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (valor) {
        widget.onChanged(valor);
        setState(() {});
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.textoSecundario,
        ),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: _limpiar,
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
      ),
    );
  }
}
