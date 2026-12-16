import 'package:flutter/material.dart';

import 'idea_workspace.dart';

const _directions = [
  ('reframe', Icons.crop_rotate, '保留构思，换个画法', '沿用人物动作和情境，改变机位、取景或空间关系。'),
  ('mood', Icons.tonality_outlined, '保留画面感觉', '延续光色、氛围或表现方式，换一个情境。'),
  ('keep', Icons.push_pin_outlined, '保留指定素材', '选一项或多项，让它们成为新画面的起点。'),
  ('bold', Icons.auto_awesome_outlined, '再大胆一点', '保留主题或情感，重新设计动作、场景或画面关系。'),
  ('fresh', Icons.casino_outlined, '保留角色重抽', '沿用原来的角色，重新抽素材和构思。'),
  ('recast', Icons.shuffle, '换人重抽', '从 OC 库重新选角，优先避开这批牌的其他人。'),
];

Future<IdeaRow?> chooseExploration(
  BuildContext context,
  IdeaRow card, {
  bool redraw = false,
}) {
  final hasCast = (card['cast'] as List? ?? []).isNotEmpty;
  final canSwap = hasCast && card['origin']?['randomGirls'] != null;
  var mode = redraw ? (canSwap ? 'recast' : 'fresh') : _directions.first.$1;
  final keep = <String>{};
  final materials = ideaRows(card['materials']).where((m) => m['id'] != null);
  final note = card['origin']?['note'] as String?;
  return showDialog<IdeaRow>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        scrollable: true,
        title: Text('再构思 · ${card['title']}'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('只改这张牌，保留预设、素材范围和你的要求。会调用抽牌模型，不会出图。'),
              Text(
                card['previousId'] == null
                    ? '可以在新旧两版之间切换。'
                    : '只保留最近两版，继续将替换较早的版本。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (note != null && note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '保留你的要求　$note',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const Divider(height: 20),
              RadioGroup<String>(
                groupValue: mode,
                onChanged: (value) => setState(() => mode = value!),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (id, icon, title, detail) in _directions)
                      if ((id != 'keep' || materials.isNotEmpty) &&
                          (id != 'recast' || canSwap)) ...[
                        RadioListTile<String>(
                          value: id,
                          selected: mode == id,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                          ),
                          controlAffinity: ListTileControlAffinity.trailing,
                          secondary: Icon(icon, size: 20),
                          title: Text(
                            id == 'fresh' && !hasCast ? '重新抽牌' : title,
                          ),
                          subtitle: Text(
                            id == 'fresh' && !hasCast
                                ? '按原条件重新抽素材和构思。'
                                : detail,
                          ),
                        ),
                        if (id == 'keep' && mode == id)
                          for (final m in materials)
                            CheckboxListTile(
                              dense: true,
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(m['label']),
                              value: keep.contains(m['id']),
                              onChanged: (value) => setState(() {
                                if (value == true) {
                                  keep.add(m['id']);
                                } else {
                                  keep.remove(m['id']);
                                }
                              }),
                            ),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: mode == 'keep' && keep.isEmpty
                ? null
                : () => Navigator.pop(context, <String, dynamic>{
                    'mode': mode,
                    if (mode == 'keep') 'keep': keep.toList(),
                  }),
            child: const Text('重新构思这张牌'),
          ),
        ],
      ),
    ),
  );
}
