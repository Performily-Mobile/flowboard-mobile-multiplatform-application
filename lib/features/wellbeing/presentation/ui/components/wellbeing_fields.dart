import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flowboard/core/designsystem/icon/flowboard_icons.dart';
import 'package:flowboard/core/designsystem/theme/app_shapes.dart';
import 'package:flowboard/core/time/business_clock.dart';
import 'package:flowboard/features/wellbeing/presentation/ui/components/wellbeing_formatters.dart';

/// Text field whose value lives in the view model, with its label and error below it.
///
/// The label stays visible above the text (not a placeholder only).
class WellbeingTextField extends StatefulWidget {
  /// Creates the field.
  const WellbeingTextField({
    super.key,
    required this.label,
    required this.value,
    required this.onValueChange,
    this.error,
    this.hint,
    this.keyboardType = TextInputType.text,
    this.textCapitalization = TextCapitalization.sentences,
    this.inputFormatters,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.enabled = true,
  });

  final String label;
  final String value;
  final ValueChanged<String> onValueChange;
  final String? error;
  final String? hint;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<WellbeingTextField> createState() => _WellbeingTextFieldState();
}

class _WellbeingTextFieldState extends State<WellbeingTextField> {
  late final TextEditingController _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(WellbeingTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onValueChange,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textCapitalization: widget.textCapitalization,
      textInputAction: widget.textInputAction,
      inputFormatters: widget.inputFormatters,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.error,
        errorMaxLines: 3,
      ),
    );
  }
}

/// Read-only field that opens a menu with [options] and shows the [selected] one.
class WellbeingSelectField extends StatelessWidget {
  /// Creates the field.
  const WellbeingSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final String label;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String? current = selected;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite ? constraints.maxWidth : 240;
        return MenuAnchor(
          style: MenuStyle(minimumSize: WidgetStatePropertyAll<Size>(Size(width, 0))),
          menuChildren: <Widget>[
            for (final String option in options)
              MenuItemButton(
                onPressed: () => onSelect(option),
                trailingIcon: option == current ? const Icon(FlowboardIcons.check) : null,
                child: Text(option),
              ),
          ],
          builder: (BuildContext context, MenuController controller, Widget? child) {
            return Semantics(
              button: true,
              label: label,
              value: current,
              child: InkWell(
                borderRadius: AppShapes.extraSmall,
                onTap: () => controller.isOpen ? controller.close() : controller.open(),
                child: InputDecorator(
                  isEmpty: current == null,
                  isFocused: controller.isOpen,
                  decoration: InputDecoration(
                    labelText: label,
                    suffixIcon: const Icon(FlowboardIcons.arrowDropDown),
                  ),
                  child: Text(current ?? '', style: theme.textTheme.bodyLarge),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// "Rango de fechas" field. It opens a range picker that does not allow future days, because the
/// history only has past readings.
class DateRangeField extends StatelessWidget {
  /// Creates the field.
  const DateRangeField({super.key, required this.from, required this.to, required this.onRangeChange});

  final DateTime from;
  final DateTime to;
  final void Function(DateTime from, DateTime to) onRangeChange;

  Future<void> _pick(BuildContext context) async {
    final DateTime today = BusinessClock.today();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 5),
      lastDate: today,
      initialDateRange: DateTimeRange(start: from, end: to.isAfter(today) ? today : to),
      helpText: 'Selecciona el rango',
      confirmText: 'Aceptar',
      cancelText: 'Cancelar',
      saveText: 'Aceptar',
    );
    if (picked != null) onRangeChange(picked.start, picked.end);
  }

  @override
  Widget build(BuildContext context) {
    final String text = WellbeingFormatters.dateRange(from, to);
    return Semantics(
      button: true,
      label: 'Rango de fechas',
      value: text,
      child: InkWell(
        borderRadius: AppShapes.extraSmall,
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Rango de fechas',
            suffixIcon: Icon(FlowboardIcons.calendar),
          ),
          child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ),
    );
  }
}
