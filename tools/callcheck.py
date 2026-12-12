#!/usr/bin/env python3
"""Статическая проверка вызовов методов у типизированных полей GDScript.

Идея: собираем по проекту все `class_name X` и список `func` внутри такого файла,
плюс списки методов встроенных классов Godot, которые реально используются в проекте
(их мы не проверяем). Затем для каждого скрипта находим объявления полей с явным типом
(`@export var Field:Type`, `var field:Type`, `var field := Something.new()`) и проверяем,
что `Field.Method(...)` существует у Type.

Запуск: python3 tools/callcheck.py [--verbose]
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

CALL_RE = re.compile(r"\b([A-Za-z_]\w*)\s*\.\s*([A-Za-z_]\w*)\s*\(")
CLASS_RE = re.compile(r"^class_name\s+([A-Za-z_]\w*)", re.M)
EXTENDS_RE = re.compile(r"^extends\s+([A-Za-z_]\w*)", re.M)
FUNC_RE = re.compile(r"^func\s+([A-Za-z_]\w*)\s*\(", re.M)
VAR_RE = re.compile(r"^\s*(?:@export[a-z_()\s\"\w,]*\s+)?var\s+([A-Za-z_]\w*)\s*:\s*([A-Za-z_]\w*)", re.M)

# встроенные типы Godot, для которых методов мы не собираем — просто пропускаем
ENGINE_TYPES = {
    "Node", "Node2D", "Control", "CanvasItem", "Object", "RefCounted", "Resource",
    "Label", "Panel", "PanelContainer", "TextureRect", "Sprite2D", "Area2D", "ColorRect",
    "Button", "ProgressBar", "VBoxContainer", "HBoxContainer", "GridContainer",
    "MarginContainer", "ScrollContainer", "TextureButton", "Line2D", "CollisionShape2D",
    "RigidBody2D", "StaticBody2D", "CharacterBody2D", "AnimationPlayer", "Timer",
    "AudioStreamPlayer", "PackedScene", "NodePath", "String", "StringName", "Array",
    "Dictionary", "Vector2", "Vector2i", "Rect2", "Color", "Transform2D", "Callable",
    "Signal", "InputEvent", "InputEventKey", "InputEventMouseButton", "Tween", "Camera2D",
    "Curve2D", "Polygon2D", "NinePatchRect", "RichTextLabel", "CheckBox", "OptionButton",
    "CompressedTexture2D", "Texture2D", "Image", "ImageTexture", "Font", "Theme",
    "StyleBoxFlat", "StyleBoxTexture", "BoxContainer", "Container", "BaseButton",
    "LineEdit", "TextEdit", "ItemList", "TabContainer", "PopupMenu", "Window", "Viewport",
    "SubViewport", "CanvasLayer", "ParallaxBackground", "Marker2D", "AnimatedSprite2D",
    "Shape2D", "Node3D", "float", "int", "bool", "void", "Variant",
}


def load_scripts():
    """class_name -> (path, set методов, родитель)"""
    classes = {}
    for path in ROOT.rglob("*.gd"):
        if any(part in {".git", ".godot"} for part in path.parts):
            continue
        try:
            text = path.read_text(encoding="utf-8", errors="ignore")
        except OSError:
            continue
        m = CLASS_RE.search(text)
        if not m:
            continue
        name = m.group(1)
        ext = EXTENDS_RE.search(text)
        classes[name] = {
            "path": path,
            "text": text,
            "funcs": set(FUNC_RE.findall(text)),
            "parent": ext.group(1) if ext else None,
        }
    return classes


def all_methods(name, classes, seen=None):
    """Методы класса вместе с унаследованными из других project-классов."""
    seen = seen or set()
    if name in seen or name not in classes:
        return set()
    seen.add(name)
    info = classes[name]
    methods = set(info["funcs"])
    if info["parent"]:
        methods |= all_methods(info["parent"], classes, seen)
    return methods


def has_engine_base(name, classes, seen=None):
    """Есть ли в цепочке наследования класс движка (его методы нам неизвестны)."""
    seen = seen or set()
    if name in seen:
        return True
    seen.add(name)
    info = classes.get(name)
    if not info:
        return True
    parent = info["parent"]
    if parent is None:
        return True  # extends не указан -> Node/RefCounted
    if parent not in classes:
        return True  # прямой наследник класса движка
    return has_engine_base(parent, classes, seen)


def declared_fields(text):
    """field -> Type (только явные аннотации project-классов)"""
    fields = {}
    for field, typ in VAR_RE.findall(text):
        fields[field] = typ
    return fields


def main():
    verbose = "--verbose" in sys.argv
    classes = load_scripts()
    known = set(classes)
    problems = []

    # методы движка: считаем таковыми всё, что вызывается у полей с типом не из проекта
    engine_methods = set()
    for name, info in classes.items():
        fields = declared_fields(info["text"])
        for obj, method in CALL_RE.findall(info["text"]):
            if obj in fields and fields[obj] not in known:
                engine_methods.add(method)

    for name, info in classes.items():
        fields = declared_fields(info["text"])
        for line_no, line in enumerate(info["text"].splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith("#"):
                continue
            for obj, method in CALL_RE.findall(line):
                if obj not in fields:
                    continue
                typ = fields[obj]
                if typ not in known:
                    continue  # встроенный тип - не проверяем
                methods = all_methods(typ, classes)
                if not methods:
                    continue
                if method in engine_methods:
                    continue  # унаследовано от класса движка (queue_redraw, get_parent, ...)
                if method not in methods:
                    # унаследованное от класса движка (queue_redraw, get_parent, ...) -
                    # проверить статически нельзя, помечаем мягко
                    soft = typ in classes and has_engine_base(typ, classes)
                    mark = "CHECK " if soft else "ERROR "
                    problems.append(
                        f"{mark}{info['path'].relative_to(ROOT)}:{line_no}: "
                        f"{obj}.{method}() - у {typ} нет такого метода"
                    )

    # === проверка обращений к автолоаду G (Global.gd) ===
    global_path = ROOT / "SCRIPTS" / "GLOBAL" / "Global.gd"
    global_fields = {}
    if global_path.exists():
        gtext = global_path.read_text(encoding="utf-8", errors="ignore")
        for m in re.finditer(r"^static\s+var\s+([A-Za-z_]\w*)\s*:\s*([A-Za-z_]\w*)", gtext, re.M):
            global_fields[m.group(1)] = m.group(2)

    for name, info in classes.items():
        if info["path"] == global_path:
            continue
        for line_no, line in enumerate(info["text"].splitlines(), 1):
            if line.strip().startswith("#"):
                continue
            for obj, method in CALL_RE.findall(line):
                if obj not in ("G", "Global"):
                    continue
                # G.Field(...) не бывает; ловим G.<X>.<method>(...) отдельным проходом
                pass
            for field, method in re.findall(r"\bG\s*\.\s*([A-Za-z_]\w*)\s*\.\s*([A-Za-z_]\w*)\s*\(", line):
                typ = global_fields.get(field)
                if not typ or typ not in known:
                    continue
                methods = all_methods(typ, classes)
                if not methods or method in methods:
                    continue
                if has_engine_base(typ, classes):
                    problems.append(
                        f"CHECK {info['path'].relative_to(ROOT)}:{line_no}: "
                        f"G.{field}.{method}() - у {typ} нет такого метода"
                    )
                else:
                    problems.append(
                        f"ERROR {info['path'].relative_to(ROOT)}:{line_no}: "
                        f"G.{field}.{method}() - у {typ} нет такого метода"
                    )

    if verbose:
        print(f"project-классов: {len(classes)}")
    errors = 0
    for p in sorted(set(problems)):
        print(p)
        if p.startswith("ERROR"):
            errors += 1
    print(f"\nжёстких ошибок: {errors}, мягких (методы движка): {len(set(problems)) - errors}")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
