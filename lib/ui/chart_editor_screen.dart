import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme.dart';
import '../data/chart_models.dart';
import '../data/models.dart';
import 'widgets/avatar_badge.dart';
import 'widgets/big_button.dart';

/// Guardian-only editing: which charts a child uses, and the items inside them.
/// Everything saves as it changes, so nothing is lost by leaving the screen.
class ChartEditorScreen extends StatelessWidget {
  const ChartEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final assigned = c.editorCharts?.assigned ?? const <String>[];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: c.backFromEditor,
                  tooltip: l.t('back'),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.t('editCharts'),
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    Text(l.t('assignHint'),
                        style: const TextStyle(fontSize: 14, color: AppColors.inkSoft)),
                  ],
                ),
                const Spacer(),
                for (final child in c.children) ...[
                  _ChildChip(
                    child: child,
                    selected: child.id == c.editorChildId,
                    onTap: () => c.setEditorChild(child.id),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                itemCount: c.chartTemplates.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final template = c.chartTemplates[index];
                  return _TemplateCard(
                    template: template,
                    assigned: assigned.contains(template.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: BigButton(
                label: l.t('addChart'),
                icon: Icons.add_rounded,
                width: 300,
                onTap: c.addChartTemplate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChildChip extends StatelessWidget {
  const _ChildChip({required this.child, required this.selected, required this.onTap});

  final Child child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.purple : Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Text(
              child.name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(width: 8),
            AvatarBadge.forChild(child, size: 34),
          ],
        ),
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.assigned});

  final ChartTemplate template;
  final bool assigned;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: assigned ? AppColors.mint.withValues(alpha: 0.5) : const Color(0xFFF1EDFB),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Switch(
                value: assigned,
                onChanged: (_) => c.toggleAssignment(template.id),
                activeThumbColor: AppColors.mint,
              ),
              const SizedBox(width: 6),
              Text(
                l.t('used'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: assigned ? AppColors.mint : AppColors.inkSoft,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(child: _TitleField(template: template)),
              const SizedBox(width: 10),
              Text(
                '${template.items.length}',
                style: const TextStyle(fontSize: 14, color: AppColors.inkSoft),
              ),
              IconButton(
                tooltip: l.t('delete'),
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                onPressed: () => c.deleteChartTemplate(template.id),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < template.items.length; i++)
            _ItemRow(template: template, item: template.items[i], index: i),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => c.addChartItem(template.id),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(l.t('addItem'), style: const TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleField extends StatefulWidget {
  const _TitleField({required this.template});

  final ChartTemplate template;

  @override
  State<_TitleField> createState() => _TitleFieldState();
}

class _TitleFieldState extends State<_TitleField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.template.title);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    return TextField(
      controller: _controller,
      textAlign: TextAlign.right,
      style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      decoration: InputDecoration(
        isDense: true,
        hintText: c.l10n.t('editChartTitle'),
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) => c.renameTemplate(widget.template.id, value),
    );
  }
}

class _ItemRow extends StatefulWidget {
  const _ItemRow({required this.template, required this.item, required this.index});

  final ChartTemplate template;
  final ChartItem item;
  final int index;

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  late final TextEditingController _controller = TextEditingController(text: widget.item.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final l = c.l10n;
    final last = widget.index == widget.template.items.length - 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text('${widget.index + 1}',
                style: const TextStyle(fontSize: 14, color: AppColors.inkSoft)),
          ),
          Expanded(
            child: TextField(
              controller: _controller,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: const Color(0xFFF7F4FE),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                hintText: l.t('itemText'),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE9E3FA), width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.purple, width: 1.5),
                ),
              ),
              onChanged: (value) => c.setChartItemText(widget.template.id, widget.item.id, value),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.arrow_upward_rounded, size: 20),
            onPressed: widget.index == 0
                ? null
                : () => c.moveChartItem(widget.template.id, widget.index, -1),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.arrow_downward_rounded, size: 20),
            onPressed: last ? null : () => c.moveChartItem(widget.template.id, widget.index, 1),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.coral),
            onPressed: () => c.removeChartItem(widget.template.id, widget.item.id),
          ),
        ],
      ),
    );
  }
}
