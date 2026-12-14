import 'package:flutter/material.dart';
import 'package:metro_mobile/design_system/design_system.dart';

/// Hàng nút viên thuốc chọn một trong vài mục (chiều chạy, tab nội dung).
/// Nhãn một dòng, cắt "…" nếu dài, nên không bao giờ tràn.
class BusPillSwitch extends StatelessWidget {
  const BusPillSwitch({
    required this.labels,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final m = context.metro;
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: m.secondary,
        borderRadius: MetroRadius.brPill,
      ),
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selected ? c.primary : Colors.transparent,
                      borderRadius: MetroRadius.brPill,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // Cùng kiểu nhãn tab của app (bodyMedium đậm).
                      style: context.text.bodyMedium?.copyWith(
                        color: i == selected ? c.onPrimary : m.mutedForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
