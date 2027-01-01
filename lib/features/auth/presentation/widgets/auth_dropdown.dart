import 'package:flutter/material.dart';

import 'package:lawlink/core/theme/app_theme.dart';

/// Dark, glass-style dropdown matching [AuthTextField]. Disabled when
/// [onChanged] is null. A [value] that is no longer in [items] (e.g. after the
/// parent choice changed) is shown as unselected instead of crashing.
class AuthDropdown<T> extends StatefulWidget {
  const AuthDropdown({
    super.key,
    required this.hint,
    required this.value,
    required this.items,
    required this.icon,
    required this.onChanged,
    this.labelOf,
  });

  final String hint;
  final T? value;
  final List<T> items;
  final IconData icon;
  final ValueChanged<T?>? onChanged;
  final String Function(T item)? labelOf;

  @override
  State<AuthDropdown<T>> createState() => _AuthDropdownState<T>();
}

class _AuthDropdownState<T> extends State<AuthDropdown<T>> {
  bool _focused = false;

  static const _textStyle = TextStyle(
    color: AppTheme.authText,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  String _label(T item) => widget.labelOf?.call(item) ?? item.toString();

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final value = widget.items.contains(widget.value) ? widget.value : null;

    return Focus(
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: AppTheme.authPanel.withValues(alpha: enabled ? 0.82 : 0.4),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _focused
                ? AppTheme.accent
                : AppTheme.onPrimary.withValues(alpha: 0.08),
            width: _focused ? 1.4 : 1,
          ),
          boxShadow: [
            if (_focused)
              BoxShadow(
                color: AppTheme.accent.withValues(alpha: 0.18),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: DropdownButtonFormField<T>(
          // ignore: deprecated_member_use
          value: value,
          onChanged: widget.onChanged,
          isExpanded: true,
          dropdownColor: AppTheme.authPanel,
          style: _textStyle,
          icon: const Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppTheme.authHint,
              size: 26,
            ),
          ),
          decoration: InputDecoration(
            filled: false,
            hintText: widget.hint,
            hintStyle: const TextStyle(color: AppTheme.authHint, fontSize: 16),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 24,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 18, right: 12),
              child: Icon(
                widget.icon,
                color: _focused ? AppTheme.onPrimary : AppTheme.authHint,
                size: 24,
              ),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 60),
          ),
          selectedItemBuilder: (context) => [
            for (final item in widget.items)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _label(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _textStyle,
                ),
              ),
          ],
          items: [
            for (final item in widget.items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(
                  _label(item),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _textStyle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
