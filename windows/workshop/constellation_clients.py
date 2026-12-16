"""Local stdio clients for the launcher's chat model and MCP bridge."""
import json
import re
import subprocess
from concurrent.futures import Future
from itertools import count

HIDDEN = getattr(subprocess, 'CREATE_NO_WINDOW', 0)


def object_type(**props):
    return {'type': 'object', 'properties': props, 'required': list(props),
            'additionalProperties': False}


TEXT = {'type': 'string'}
INTEGER = {'type': 'integer'}


def array(item):
    return {'type': 'array', 'items': item}


class ImageInputDisabled(Exception):
    pass


class ModelReplyError(ValueError):
    def __init__(self, message, *, complete=None):
        super().__init__(message)
        self.complete = complete or {}


def reply_body(text):
    """Remove presentation around the answer, leaving JSON string contents intact."""
    text = text.strip().lstrip('\ufeff').strip()
    if text.startswith('<think>'):
        text = text.partition('</think>')[2].strip()
    if text.count('```') == 2:
        match = re.fullmatch(r'[^{}`]*```(?:json)?\s*(.*?)\s*```[^{}`]*', text, re.S | re.I)
        if match:
            return match[1].strip()
    if text.startswith('```') and '\n' in text:
        text = text.partition('\n')[2].removesuffix('```').strip()
    # Some chat routes wrap a single JSON object in a line of commentary.
    start = text.find('{')
    end = text.rfind('}')
    if 0 <= start < end:
        outside = text[:start] + text[end + 1:]
        if outside and not any(c in outside for c in '[]"`<>'):
            return text[start:end + 1]
    return text


def single_choice(text, schema):
    """A bare answer is unambiguous only for one branch and one enumerated field."""
    keys = []
    while schema['type'] == 'object' and len(schema['properties']) == 1:
        key, schema = next(iter(schema['properties'].items()))
        keys.append(key)
    if not keys or 'enum' not in schema:
        return None
    if keys[-1] == 'candidate':
        match = re.fullmatch(r'(?:我(?:选择|选)|选择|选)?\s*第?\s*([0-9]+)\s*组?[。.!！]?', text)
        if not match:
            return None
        value = int(match[1])
    elif keys[-1] == 'framing':
        word = text.strip('。').lower()
        value = {'横图':'landscape', '横版':'landscape', '竖图':'portrait', '竖版':'portrait',
                 '方图':'square', '方形':'square'}.get(word, word)
    else:
        return None
    if value not in schema['enum']:
        return None
    for key in reversed(keys):
        value = {key: value}
    return value


def writer_fields(pairs):
    # Some replies append a second, empty characters array after the actual cast.
    fields = {}
    for name, value in pairs:
        if name in fields and fields[name] != value:
            if name != 'characters' or [] not in (fields[name], value):
                raise ModelReplyError(f'写词回复中的 {name} 重复且内容不一致，请只填写一次。')
            value = fields[name] or value
        fields[name] = value
    return fields


def check_schema(value, schema, path='result', *, defer_fields=False):
    kind = schema['type']
    types = {'object': dict, 'array': list, 'string': str, 'integer': int, 'boolean': bool}
    if type(value) is not types[kind] or ('enum' in schema and value not in schema['enum']):
        raise ValueError(f'{path} 不符合 {kind} 的取值要求。')
    if kind == 'object':
        fields = schema['properties']
        if value.keys() != fields.keys():
            raise ValueError(f'{path} 应含字段 {", ".join(fields)}。')
        if not defer_fields:
            for key, spec in fields.items():
                check_schema(value[key], spec, f'{path}.{key}')
    elif kind == 'array':
        for index, item in enumerate(value):
            check_schema(item, schema['items'], f'{path}[{index}]')


def complete_model_fields(text, schema):
    """Keep only complete, delimited top-level members of a broken JSON object."""
    tail = text.lstrip()
    if not tail.startswith('{'):
        return {}
    tail = tail[1:].lstrip()
    decoder = json.JSONDecoder()
    fields = {}
    while tail.startswith('"'):
        try:
            key, end = decoder.raw_decode(tail)
            tail = tail[end:].lstrip()
            if key not in schema['properties'] or key in fields or not tail.startswith(':'):
                break
            tail = tail[1:].lstrip()
            value, end = decoder.raw_decode(tail)
            tail = tail[end:].lstrip()
            if not tail.startswith((',', '}')):
                break
            check_schema(value, schema['properties'][key], key)
        except ValueError:
            break
        fields[key] = value
        if tail.startswith('}'):
            break
        tail = tail[1:].lstrip()
    return fields


class LauncherModel:
    def __init__(self, send):
        self.send = send
        self.serial = count(1)
        self.pending = {}

    def receive(self, frame):
        reply = self.pending.pop(frame['modelResponse'])
        if 'error' in frame:
            reply.set_exception(RuntimeError(frame['error']))
        elif frame['text'] is None:
            reply.set_exception(ImageInputDisabled('聊天模型未启用图片输入，已保留原图。'))
        else:
            reply.set_result(frame)

    def native(self, operation):
        ident=next(self.serial)
        reply=self.pending[ident]=Future()
        self.send({'modelRequest':ident,'native':operation})
        return json.loads(reply.result()['text'])

    def ask(self, instruction, data, schema, *, images=(), stage='planner', model='', stream=False, defer_fields=False, recover_fields=False, attempts=2, on_request=None, max_output=None, on_response=None):
        instruction += ('\n这是启动器的一次纯文本数据请求。当前只需填写给定 JSON 中的文字或选项。'
                        '请用文字描述画面、试排或提示词。实际生成图片由启动器单独处理。')
        for attempt in range(attempts):
            ident = next(self.serial)
            reply = self.pending[ident] = Future()
            self.send({'modelRequest': ident, 'stage':stage,'model':model, 'stream':stream, 'instruction': instruction, 'input': data,
                       'schema': schema, 'images': [str(p) for p in images],
                       **({'maxOutputTokens': max_output} if max_output else {})})
            if on_request:
                on_request()
            response = reply.result()
            if on_response:
                on_response(response)
            text = reply_body(response['text'])
            try:
                if not text:
                    raise ModelReplyError('聊天服务没有返回可用的回答正文。')
                if text.startswith('!['):
                    raise ModelReplyError('聊天模型给出了图片链接；当前步骤需要文字结果。')
                result = single_choice(text, schema) if not text.startswith('{') else None
                if result is None:
                    result = json.loads(text, object_pairs_hook=writer_fields if stage == 'writer' else None)
                check_schema(result, schema, defer_fields=defer_fields)
                return result
            except ValueError as err:
                partial = isinstance(err, json.JSONDecodeError) and err.msg != 'Extra data' and text.startswith('{')
                if recover_fields and partial:
                    fields = complete_model_fields(text, schema)
                    if fields.keys() != schema['properties'].keys():
                        return self._fill_missing(instruction, data, schema, images, fields, stage, model)
                if attempt + 1 == attempts:
                    if isinstance(err, ModelReplyError):
                        raise
                    if isinstance(err, json.JSONDecodeError):
                        if err.pos == 0 and not text.startswith(('{', '[')):
                            raise ModelReplyError(f'聊天模型返回了普通文本，未给出可识别的结果（{len(text)} 字符）。') from err
                        detail = '存在未闭合的字符串' if err.msg.startswith('Unterminated string') else '格式有误'
                        raise ModelReplyError(f'聊天模型的 JSON 回复{detail}（第 {err.lineno} 行，第 {err.colno} 列）。',
                                              complete=complete_model_fields(text, schema) if partial else {}) from err
                    raise ModelReplyError(f'聊天模型返回的结构不符合要求：{err}') from err
                instruction += f'\n上一次回复格式错误：{err} 请重新输出完整 JSON。'

    def _fill_missing(self, instruction, data, schema, images, fields, stage, model):
        for key, spec in schema['properties'].items():
            if key in fields:
                continue
            context = {'原任务': data, '已完成字段': dict(fields), '本次字段': key}
            note = instruction + f'\n当前仅补写字段 {key}。'
            try:
                if spec == TEXT:
                    part = self.ask(note + ' 将该字段写成 lines 字符串数组，每个元素一行简洁完整的提示词，'
                        '保留必要的标点和权重。可留空的字段用空数组。', context, object_type(lines=array(TEXT)), images=images,stage=stage,model=model)
                    fields[key] = '\n'.join(part['lines'])
                else:
                    part = self.ask(note, context, object_type(**{key:spec}), images=images,stage=stage,model=model)
                    fields[key] = part[key]
            except ModelReplyError as err:
                raise ModelReplyError(f'补写「{key}」失败：{err}') from err
        return fields
