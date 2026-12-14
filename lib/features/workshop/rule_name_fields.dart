import 'package:flutter/material.dart';
import 'idea_workspace.dart';
import 'rule_summary.dart';
import 'workshop_form.dart';

class RuleNameFields extends StatefulWidget {
  const RuleNameFields({
    super.key,
    this.initial = '',
    required this.rules,
    required this.onChanged,
    this.onSubmitted,
  });
  final String initial;
  final List<IdeaRow> rules;
  final ValueChanged<String> onChanged;
  final VoidCallback? onSubmitted;
  @override
  State<RuleNameFields> createState() => _RuleNameFieldsState();
}

class _RuleNameFieldsState extends State<RuleNameFields> {
  late final split = widget.initial.indexOf('·');
  late final group = TextEditingController(
    text: split > 0 ? widget.initial.substring(0, split).trim() : '',
  );
  late final name = TextEditingController(
    text: split > 0
        ? widget.initial.substring(split + 1).trim()
        : widget.initial,
  );

  @override
  void dispose() {
    name.dispose();
    group.dispose();
    super.dispose();
  }

  void changed(String _) {
    final prefix = group.text.trim(), title = name.text.trim();
    widget.onChanged(
      title.isEmpty || prefix.isEmpty ? title : '$prefix · $title',
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = {
      for (final r in widget.rules)
        if (r['name'].toString().contains('·')) ruleGroupName(r['name']),
    };
    return WorkshopPair(
      WorkshopInput(
        '名称',
        name,
        hint: '如「湖边散步」',
        autofocus: widget.onSubmitted != null,
        onChanged: changed,
        onSubmitted: widget.onSubmitted,
      ),
      WorkshopInput(
        '分组（可选）',
        group,
        hint: '选已有分组或输入新名称',
        options: groups,
        menuId: 'rule-name-group',
        menuLabel: '选择已有分组',
        onChanged: changed,
      ),
    );
  }
}
