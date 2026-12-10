#!/usr/bin/env python3
import argparse
import re
import subprocess
from pathlib import Path, PurePosixPath
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parent.parent
OUTPUT = "API.md"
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


def build_document(read, reference_names):
    version = read("VERSION").strip()
    if not re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+(?:[-+][0-9A-Za-z.-]+)*", version):
        raise ValueError("VERSION 应为形如 0.2.0 的版本号")

    entry = re.search(
        r"^##[ \t]+[^\n]+\n(.*?)(?=^##[ \t]+|\Z)",
        read("CHANGELOG.md"), re.MULTILINE | re.DOTALL,
    )
    if not entry or not entry[1].strip():
        raise ValueError("请在 CHANGELOG.md 的第一个二级标题下填写本次更新概要")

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

    contents = [
        "<!-- 由 python3 scripts/build_api_docs.py 生成。 -->",
        "# 心宝 API 接入参考",
        f"适用版本 `v{version}`。按能力查找模型 ID、请求体和任务结果。",
        "## 最近更新（Changelog）",
        entry[1].strip(),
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
