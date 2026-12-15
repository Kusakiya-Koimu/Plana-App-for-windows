import 'dart:convert';

import 'package:flutter/material.dart';

import 'draw_setting_controls.dart';
import 'idea_rule_editor.dart';
import 'idea_workspace.dart';
import 'material_drill_menu.dart';
import 'rule_name_fields.dart';
import 'workshop_form.dart';
import 'workshop_select.dart';

const materialStatuses = {
  'common': '常用精选',
  'reviewed': '已审核',
  'pending': '待审核',
  'archived': '已归档',
};

String materialAvailability(String status, List<IdeaRow> selected) {
  if (selected.isNotEmpty &&
      selected.every((c) => c['randomizable'] == false)) {
    return '仅供查阅';
  }
  return switch (status) {
    'common' => '两种范围都可抽',
    'reviewed' => '仅「全部已审核」可抽',
    _ => '不参与抽取',
  };
}

class MaterialCategoryDialog extends StatefulWidget {
  const MaterialCategoryDialog({super.key, required this.categories});
  final List<IdeaRow> categories;

  @override
  State<MaterialCategoryDialog> createState() => _MaterialCategoryDialogState();
}

class _MaterialCategoryDialogState extends State<MaterialCategoryDialog> {
  String group = 'theme';
  final family = TextEditingController(), name = TextEditingController();

  @override
  void dispose() {
    family.dispose();
    name.dispose();
    super.dispose();
  }

  void create() {
    final parent = family.text.trim();
    Navigator.pop(context, <String, dynamic>{
      'group': group,
      'family': parent.isEmpty ? '其他' : parent,
      'name': name.text.trim(),
      'defaultEnabled': false,
    });
  }

  @override
  Widget build(BuildContext context) => WorkshopFormDialog(
    title: '新建素材分类',
    action: '创建',
    onSave: name.text.trim().isEmpty ? null : create,
    child: WorkshopFormCard(
      children: [
        WorkshopField(
          '归属分区',
          child: WorkshopSegments(
            value: group,
            choices: const {'theme': '内容', 'visual': '画面'},
            onChanged: (v) => setState(() => group = v),
          ),
        ),
        WorkshopInput(
          '大类',
          family,
          maxLength: 60,
          hint: '选择已有大类或输入新名称，留空归入「其他」',
          options: {
            for (final c in widget.categories)
              if (c['group'] == group) c['family'] as String? ?? '其他',
          },
          menuId: 'category-family',
          menuLabel: '选择已有大类',
        ),
        WorkshopInput(
          '小类名称',
          name,
          maxLength: 60,
          hint: '如「光影质感」「奇幻建筑」',
          onChanged: (_) => setState(() {}),
        ),
        const SettingHint('新分类默认不参与抽取。添加已审核素材后，在抽取规则中勾选这个小类即可。'),
      ],
    ),
  );
}

class MaterialEditorDialog extends StatefulWidget {
  const MaterialEditorDialog({
    super.key,
    required this.categories,
    this.initial,
    this.initialCategory,
  });
  final List<IdeaRow> categories;
  final IdeaRow? initial, initialCategory;

  @override
  State<MaterialEditorDialog> createState() => _MaterialEditorDialogState();
}

class _MaterialEditorDialogState extends State<MaterialEditorDialog> {
  late final name = TextEditingController(text: widget.initial?['label']);
  late final aliases = TextEditingController(
    text: (widget.initial?['aliases'] as List?)?.join('、'),
  );
  late final uses = TextEditingController(
    text: (widget.initial?['uses'] as List?)?.join('、'),
  );
  late bool freeCastOnly = widget.initial?['freeCastOnly'] == true;
  late final note = TextEditingController(text: widget.initial?['note']);
  late List<String> ids = List<String>.from(
    widget.initial?['categoryIds'] ??
        [if (widget.initialCategory != null) widget.initialCategory!['id']],
  );
  late int people = widget.initial?['minPeople'] ?? 1;
  late bool exactPeople = widget.initial?['exactPeople'] == true;
  late String review = widget.initial?['status'] ?? 'pending';
  String error = '';

  @override
  void dispose() {
    name.dispose();
    aliases.dispose();
    uses.dispose();
    note.dispose();
    super.dispose();
  }

  void save() {
    if (name.text.trim().isEmpty || ids.isEmpty) {
      setState(
        () => error = name.text.trim().isEmpty ? '请输入名称' : '请至少选择一个素材分类',
      );
      return;
    }
    List<String> terms(TextEditingController field) => field.text
        .split('、')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    Navigator.pop(context, <String, dynamic>{
      'material': <String, dynamic>{
        ...?widget.initial,
        'label': name.text.trim(),
        'categoryIds': ids.toSet().toList(),
        'minPeople': people,
        'exactPeople': exactPeople,
        'aliases': terms(aliases),
        'uses': terms(uses),
        'freeCastOnly': freeCastOnly,
        'note': note.text,
      },
      'status': review,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    final selected = widget.categories
        .where((c) => ids.contains(c['id']))
        .toList();
    return WorkshopFormDialog(
      title: widget.initial == null ? '添加素材' : '编辑素材',
      onSave: save,
      error: error,
      child: WorkshopFormCard(
        children: [
          WorkshopInput('名称', name, hint: '输入素材名称，如「透明玻璃雨伞」'),
          WorkshopField(
            '素材分类',
            trailing: const Text('可多选'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                MaterialDrillMenu.multiple(
                  categories: widget.categories,
                  selectedIds: ids,
                  onConfirm: (next) => setState(() => ids = next),
                ),
                if (selected.isNotEmpty)
                  Wrap(
                    spacing: 5,
                    runSpacing: 5,
                    children: [
                      for (final c in selected)
                        Chip(
                          label: Text(materialCategoryPath(c)),
                          labelStyle: theme.textTheme.bodySmall?.copyWith(
                            color: cs.primary,
                          ),
                          backgroundColor: cs.primary.withValues(alpha: .065),
                          side: BorderSide(
                            color: cs.primary.withValues(alpha: .22),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(7),
                          ),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          deleteIcon: const Icon(Icons.close, size: 15),
                          deleteIconColor: cs.primary,
                          deleteButtonTooltipMessage: '移除${c['name']}',
                          onDeleted: () => setState(() => ids.remove(c['id'])),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          WorkshopInput('别名（用顿号隔开）', aliases, hint: '如「雨伞、clear umbrella」'),
          WorkshopInput(
            '素材用途（用顿号隔开）',
            uses,
            hint: '与抽取规则中的用途名称对应，如「日常主衣、设计主衣」',
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            visualDensity: VisualDensity.compact,
            title: const Text('仅在不使用 OC 时抽取'),
            value: freeCastOnly,
            onChanged: (v) => setState(() => freeCastOnly = v!),
          ),
          WorkshopPair(
            WorkshopField(
              exactPeople ? '固定人数' : '最低人数',
              child: Column(
                children: [
                  WorkshopSelect<int>(
                    id: 'material-minimum-people',
                    label: exactPeople ? '固定人数' : '最低人数',
                    value: people,
                    choices: {for (var i = 1; i <= 6; i++) i: '$i 人'},
                    onChanged: (v) => setState(() => people = v),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    title: const Text('仅限该人数'),
                    value: exactPeople,
                    onChanged: (v) => setState(() => exactPeople = v!),
                  ),
                ],
              ),
            ),
            WorkshopField(
              '审核状态',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  WorkshopSelect<String>(
                    id: 'material-review',
                    label: '审核状态',
                    value: review,
                    choices: materialStatuses,
                    onChanged: (v) => setState(() => review = v),
                  ),
                  Text(
                    materialAvailability(review, selected),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            breakpoint: 320,
            crossAxisAlignment: WrapCrossAlignment.start,
          ),
          WorkshopInput(
            '备注',
            note,
            minLines: 3,
            maxLines: 8,
            hint: '选填，可记录素材用法或适用画面',
          ),
        ],
      ),
    );
  }
}

class RuleEditorDialog extends StatefulWidget {
  const RuleEditorDialog({
    super.key,
    required this.categories,
    required this.rules,
    this.initial,
  });
  final List<IdeaRow> categories, rules;
  final IdeaRow? initial;

  @override
  State<RuleEditorDialog> createState() => _RuleEditorDialogState();
}

class _RuleEditorDialogState extends State<RuleEditorDialog> {
  late String name = widget.initial?['name'] ?? '';
  late final settings = initialSettings();
  late final direction = TextEditingController(text: settings['direction']);
  String error = '';

  IdeaRow initialSettings() {
    if (widget.initial != null) {
      return jsonDecode(jsonEncode(widget.initial!['settings'])) as IdeaRow;
    }
    const excluded = {'clothing', 'events', 'format'};
    return {
      'mode': 'mixed',
      'themeCount': 2,
      'visualCount': 2,
      'distinctCategories': false,
      'count': 1,
      'useOC': true,
      'categories': <String, dynamic>{
        for (final c in widget.categories)
          c['id'] as String: <String, dynamic>{
            'enabled':
                c['defaultEnabled'] != false &&
                c['randomizable'] != false &&
                !excluded.contains(c['id']),
            'weight': 1,
            'count': 1,
          },
      },
    };
  }

  @override
  void dispose() {
    direction.dispose();
    super.dispose();
  }

  void save() {
    if (name.trim().isEmpty || name.length > 80) {
      setState(
        () => error = name.trim().isEmpty ? '请输入名称' : '名称和分组合计不能超过 80 个字',
      );
      return;
    }
    Navigator.pop(context, <String, dynamic>{
      'preset': <String, dynamic>{
        ...?widget.initial,
        'name': name.trim(),
        'settings': settings,
      },
    });
  }

  @override
  Widget build(BuildContext context) => WorkshopFormDialog(
    title: widget.initial == null ? '添加抽取规则' : '编辑抽取规则',
    width: 680,
    onSave: save,
    error: error,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        WorkshopFormCard(
          children: [
            RuleNameFields(
              initial: widget.initial?['name'] ?? '',
              rules: widget.rules,
              onChanged: (v) => name = v,
            ),
            WorkshopInput(
              '创作思路（可选）',
              direction,
              hint: '一句话说明抽到的素材可以怎样画在一起',
              minLines: 2,
              maxLines: 4,
              maxLength: 160,
              onChanged: (v) => settings['direction'] = v.trim(),
            ),
          ],
        ),
        IdeaRuleEditor(settings: settings, categories: widget.categories),
      ],
    ),
  );
}

class ExportTemplateDialog extends StatefulWidget {
  const ExportTemplateDialog({super.key, this.initial});
  final IdeaRow? initial;

  @override
  State<ExportTemplateDialog> createState() => _ExportTemplateDialogState();
}

class _ExportTemplateDialogState extends State<ExportTemplateDialog> {
  // Keep in sync with validate_preset and exportText in the workshop worker.
  static const variables = {
    'scene': '场景概述',
    'themes': '内容素材',
    'visuals': '画面素材',
    'count': '画面人数',
    'characters': '角色姓名',
    'character_prompts': '角色提示词',
    'note': '补充要求',
  };
  late final name = TextEditingController(text: widget.initial?['name']);
  late final body = TextEditingController(text: widget.initial?['template']);
  final focus = FocusNode();
  String error = '';

  @override
  void dispose() {
    name.dispose();
    body.dispose();
    focus.dispose();
    super.dispose();
  }

  void insert(String variable) {
    final text = body.text, selection = body.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final token = '{$variable}';
    body.value = TextEditingValue(
      text: text.replaceRange(start, end, token),
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    focus.requestFocus();
  }

  void save() {
    if (name.text.trim().isEmpty || body.text.trim().isEmpty) {
      setState(() => error = name.text.trim().isEmpty ? '请输入模板名称' : '请填写模板正文');
      return;
    }
    Navigator.pop(context, <String, dynamic>{
      'preset': <String, dynamic>{
        ...?widget.initial,
        'name': name.text.trim(),
        'template': body.text,
      },
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), cs = theme.colorScheme;
    return WorkshopFormDialog(
      title: widget.initial == null ? '添加导出模板' : '编辑导出模板',
      onSave: save,
      error: error,
      child: WorkshopFormCard(
        children: [
          WorkshopInput('模板名称', name, hint: '如「标准插画委托」「极简标签清单」'),
          WorkshopField(
            '快捷插入变量',
            trailing: const Text('插入到光标处'),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final e in variables.entries)
                  OutlinedButton.icon(
                    key: ValueKey('insert-${e.key}'),
                    onPressed: () => insert(e.key),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: cs.primary.withValues(alpha: .045),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      side: BorderSide(color: cs.outlineVariant),
                      minimumSize: const Size(0, 29),
                      visualDensity: VisualDensity.standard,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      textStyle: theme.textTheme.labelMedium,
                    ),
                    icon: const Icon(Icons.add, size: 14),
                    label: Text(e.value),
                  ),
              ],
            ),
          ),
          WorkshopInput(
            '导出模板',
            body,
            focusNode: focus,
            hint: '编写委托文字，点击上方按钮插入素材或角色。',
            minLines: 9,
            maxLines: 14,
            count: true,
          ),
          Text(
            '用于手动抽取的委托文字、复制和发送给助手。素材联想会自动附在正文后。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
