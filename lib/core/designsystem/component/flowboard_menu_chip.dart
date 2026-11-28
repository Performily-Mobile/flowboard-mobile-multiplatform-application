import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';

/// Filter chip that opens a menu to pick one of [options], like the filters of Personal,
/// Solicitudes and Asistencia.
///
/// It replaces the outlined dropdown fields in the screens where a value only filters what is
/// shown, so every filter of the app has the same pill shape. The chosen option has a check mark.
class FlowboardMenuChip<T> extends StatelessWidget {
  /// Creates the chip.
  ///
  /// [name] is the kind of value ("Área"); [selected] is the current option, shown after the name
  /// ("Área: Finanzas"), or [placeholder] when nothing is chosen yet.
  const FlowboardMenuChip({
    super.key,
    required this.name,
    required this.options,
    required this.selected,
    required this.optionLabel,
    required this.onSelect,
    this.placeholder = 'elige una',
  });

  final String name;
  final List<T> options;
  final T? selected;
  final String Function(T option) optionLabel;
  final ValueChanged<T> onSelect;
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final T? current = selected;
    final String label = '$name: ${current == null ? placeholder : optionLabel(current)}';
    return MenuAnchor(
      menuChildren: <Widget>[
        for (final T option in options)
          MenuItemButton(
            onPressed: () => onSelect(option),
            trailingIcon: option == current ? const Icon(FlowboardIcons.check, size: 18) : null,
            child: Text(optionLabel(option)),
          ),
      ],
      builder: (BuildContext context, MenuController controller, Widget? child) {
        void toggle() => controller.isOpen ? controller.close() : controller.open();
        return FilterChip(
          selected: current != null,
          showCheckmark: false,
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          onSelected: (bool _) => toggle(),
          deleteIcon: const Icon(FlowboardIcons.arrowDropDown, size: 18),
          deleteButtonTooltipMessage: 'Cambiar $name',
          onDeleted: toggle,
        );
      },
    );
  }
}
