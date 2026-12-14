import 'package:flutter/material.dart';

class ManualBriefDialog extends StatefulWidget {
  const ManualBriefDialog({
    super.key,
    required this.template,
    required this.custom,
    required this.canSend,
    required this.save,
  });
  final String template;
  final String? custom;
  final bool canSend;
  final Future<void> Function(String?) save;
  @override
  State<ManualBriefDialog> createState() => _ManualBriefDialogState();
}

class _ManualBriefDialogState extends State<ManualBriefDialog> {
  late final controller = TextEditingController(
    text: widget.custom ?? widget.template,
  );
  bool saving = false;
  String error = '';
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish(String action) async {
    final text = controller.text;
    setState(() {
      saving = true;
      error = '';
    });
    try {
      await widget.save(text == widget.template ? null : text);
      if (mounted) Navigator.pop(context, (action: action, text: text));
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      title: const Text('编辑本卡委托'),
      content: SizedBox(
        width: 650,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('复制或发送时会保存修改。发送给助手时，角色只带名字，省略自动附加的角色提示词。'),
            const SizedBox(height: 12),
            Flexible(
              child: TextField(
                controller: controller,
                readOnly: saving,
                minLines: 3,
                maxLines: 13,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: '委托正文',
                  alignLabelWithHint: true,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            TextButton.icon(
              onPressed: saving || controller.text == widget.template
                  ? null
                  : () {
                      setState(() => controller.text = widget.template);
                    },
              icon: const Icon(Icons.restore, size: 16),
              label: const Text('恢复模板文字'),
            ),
            if (error.isNotEmpty)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        OutlinedButton(
          onPressed: saving || controller.text.trim().isEmpty
              ? null
              : () => finish('copy'),
          child: const Text('复制'),
        ),
        if (widget.canSend)
          FilledButton.icon(
            onPressed: saving || controller.text.trim().isEmpty
                ? null
                : () => finish('assistant'),
            icon: const Icon(Icons.send_outlined, size: 17),
            label: const Text('发送给助手'),
          ),
      ],
    );
  }
}
