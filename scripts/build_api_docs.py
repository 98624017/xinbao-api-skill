#!/usr/bin/env python3
import argparse
import json
import re
import subprocess
from datetime import date
from pathlib import Path, PurePosixPath
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parent.parent
OUTPUT = "API.md"
SKILL_URL = "https://skills.sh/98624017/xinbao-api-skill/xinbao-api"
CHAPTER_ORDER = (
    "quickstart.md",
    "multimodal-chat.md",
    "image-models.md",
    "async-image-tasks.md",
    "async-openai-image-tasks.md",
    "async-tasks.md",
    "video-generation.md",
    "video-doubao.md",
    "comfyui.md",
)
HEADING = re.compile(r"^(#{1,5})[ \t]+(.+)$", re.MULTILINE)
FENCE = re.compile(r"(^```[^\n]*\n[\s\S]*?^```[ \t]*(?=\n|$))", re.MULTILINE)
LINK = re.compile(r"\[([^\]\n]+)\]\(([^\s)]+)\)")


def edit_prose(markdown, transform):
    # shortcut: 当前参考页使用三反引号围栏和行内链接。引入其他 Markdown 写法时扩展解析范围。
    segments = FENCE.split(markdown)
    for index in range(0, len(segments), 2):
        segments[index] = transform(segments[index])
    return "".join(segments)


def check_models(document, index):
    models = set()
    for group, spec in index.items():
        if group == "pricingCatalogRevision":
            continue
        if not isinstance(spec, dict) or not isinstance(spec.get("models"), dict):
            raise ValueError(f"references/models.json 中的 {group} 缺少模型表")
        if f'`POST {spec.get("path")}`' not in document:
            raise ValueError(f"接入入口未列出 {group} 的提交路径")
        for model in spec["models"]:
            if f"`{model}`" not in document or model in models:
                raise ValueError(f"模型 {model} 在文档中缺失或在索引中重复")
            models.add(model)

    for block in FENCE.finditer(document):
        if not block[0].startswith("```json\n"):
            continue
        try:
            example = json.loads(block[0].split("\n", 1)[1].rsplit("```", 1)[0])
        except json.JSONDecodeError as error:
            line = document.count("\n", 0, block.start()) + 1 + error.lineno
            raise ValueError(f"{OUTPUT} 第 {line} 行 JSON 无效，{error.msg}") from error
        if isinstance(example, dict) and "model" in example and example["model"] not in models:
            raise ValueError(f"references/models.json 未收录示例模型 {example['model']}")


def build_document(read, reference_names):
    version = read("VERSION").strip()
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+(?:[-+][0-9A-Za-z.-]+)*", version):
        raise ValueError("VERSION 应为形如 0.2.0 的版本号")

    changelog = read("CHANGELOG.md")
    entry = re.search(
        r"^##[ \t]+([^\n]+)\n(.*?)(?=^##[ \t]+|\Z)",
        changelog, re.MULTILINE | re.DOTALL,
    )
    if not entry or not entry[2].strip():
        raise ValueError("请在 CHANGELOG.md 的第一个二级标题下填写本次更新概要")

    draft = entry[1].strip() == "未发布"
    release = re.search(r"^## (\S+) - (\d{4}-\d{2}-\d{2})$", changelog, re.MULTILINE)
    if not release or release[1] != version:
        raise ValueError("CHANGELOG.md 的最新版本和日期应为 VERSION - YYYY-MM-DD")
    released_on = date.fromisoformat(release[2])

    if not reference_names:
        raise ValueError("references/ 需要至少一份 API 参考页")
    names = [name for name in CHAPTER_ORDER if name in reference_names]
    names.extend(sorted(set(reference_names) - set(names)))
    anchors = {}
    chapters = {}
    for name in names:
        source = read(f"references/{name}").strip()
        title = HEADING.match(source)
        if not title or title[1] != "#":
            raise ValueError(f"references/{name} 需要一级标题")

        def shift_heading(match):
            level, text = match.groups()
            slug = re.sub(r"[^\w-]", "", text.strip().lower().replace(" ", "-"))
            fragment = "" if level == "#" else slug
            key = (name, fragment)
            if key in anchors:
                raise ValueError(f"references/{name} 中的标题重复：{text}")
            anchor = PurePosixPath(name).stem + (f"-{fragment}" if fragment else "")
            anchors[key] = anchor
            return f'<a name="{anchor}"></a>\n\n#{level} {text}'

        body = edit_prose(source, lambda text: HEADING.sub(shift_heading, text))
        chapters[name] = (title[2], body)

    def changelog_link(match):
        label, url = match.groups()
        if not url.startswith(f"{OUTPUT}#"):
            return match[0]
        fragment = urlsplit(url).fragment
        if unquote(fragment) not in anchors.values():
            raise ValueError(f"CHANGELOG.md 的链接 {url} 没有对应章节")
        return f"[{label}](#{fragment})"

    version_label = "未发布草稿，基于" if draft else "版本"
    contents = [
        "<!-- 由 python3 scripts/build_api_docs.py 生成。 -->",
        "# 心宝 API 接入参考",
        f"{version_label} `v{version}` · `{released_on}` · [Skill (skills.sh)]({SKILL_URL})",
        "## 最近更新（Changelog）",
        edit_prose(entry[2].strip(), lambda text: LINK.sub(changelog_link, text)),
        "## 目录",
        "\n".join(f"- [{title}](#{anchors[name, '']})" for name, (title, _) in chapters.items()),
    ]

    for name, (_, body) in chapters.items():

        def resolve_link(match):
            label, url = match.groups()
            target = urlsplit(url)
            if target.scheme or target.netloc:
                return match[0]
            path = str(PurePosixPath(unquote(target.path))) if target.path else name
            key = (path, unquote(target.fragment))
            if target.query or key not in anchors:
                raise ValueError(f"references/{name} 的链接 {url} 无法在单文件中解析")
            if label == path:
                label = chapters[path][0]
            return f"[{label}](#{anchors[key]})"

        contents.append(edit_prose(body, lambda text: LINK.sub(resolve_link, text)))

    return "\n\n".join(contents) + "\n"


def main():
    parser = argparse.ArgumentParser(description="生成独立的心宝 API 接入参考")
    parser.add_argument("--check", action="store_true", help="校验 API.md 是否与源文档一致")
    parser.add_argument("--ref", help="与 --check 配合，校验指定 Git 提交")
    args = parser.parse_args()
    if args.ref and not args.check:
        parser.error("--ref 需要与 --check 配合")

    def git(*arguments):
        return subprocess.check_output(["git", *arguments], cwd=ROOT, encoding="utf-8")

    try:
        revision = None
        if args.ref:
            revision = git("rev-parse", "--verify", "--end-of-options", f"{args.ref}^{{commit}}").strip()
            entries = git("ls-tree", "-z", "--name-only", f"{revision}:references").split("\0")
            reference_names = [name for name in entries if name.endswith(".md")]
        else:
            reference_names = [page.name for page in (ROOT / "references").glob("*.md") if page.is_file()]

        def read(path):
            if revision:
                return git("cat-file", "blob", f"{revision}:{path}")
            return (ROOT / path).read_text(encoding="utf-8")

        expected = build_document(read, reference_names)
        if not revision or "models.json" in entries:
            check_models(expected, json.loads(read("references/models.json")))
        try:
            existing = read(OUTPUT)
        except (FileNotFoundError, subprocess.CalledProcessError):
            existing = None
        if existing == expected:
            print(f"{OUTPUT} 已同步")
        elif args.check:
            parser.exit(
                1, f"{OUTPUT} 需要更新。运行 python3 scripts/build_api_docs.py，并将生成文件与源文档一起提交。\n",
            )
        else:
            (ROOT / OUTPUT).write_bytes(expected.encode("utf-8"))
            print(f"已生成 {OUTPUT}")
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"生成文档失败。{error}\n")


if __name__ == "__main__":
    main()
