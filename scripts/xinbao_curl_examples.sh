#!/usr/bin/env bash
set -euo pipefail

MAIN_BASE="${MAIN_BASE:-https://api.xinbao-ai.com}"
ASYNC_BASE="${ASYNC_BASE:-https://async.xinbao-ai.com}"

usage() {
  cat <<'EOF'
Usage: XINBAO_API_KEY=... ./scripts/xinbao_curl_examples.sh <command> [args]

Commands:
  chat
  async-image-submit
  async-nb3-submit
  async-gpt-image-submit
  async-gpt-image-oai-submit
  async-sunburst-image-submit
  async-seedream-submit
  async-seedream-5-5-submit
  async-image-poll <task_id>
  async-image-batch-get <task_id> [task_id ...]  (1–100 IDs; requires jq)
  seedance-video
  sd-video
  minimax-video
  wan-video                   (Wan3.0)
  happywan-video              (HappyWan / Wan4.0)
  omni-video                  (O Flash 1.2)
  magi-video
  video-poll <task_id>
  comfyui

Environment: MAIN_BASE, ASYNC_BASE override the original API addresses.
Replace the example.com reference image in comfyui with a public image URL.
EOF
}

case "${1:---help}" in
  -h|--help) usage; exit 0 ;;
  chat|async-image-submit|async-nb3-submit|async-gpt-image-submit|async-gpt-image-oai-submit|\
  async-sunburst-image-submit|async-seedream-submit|async-seedream-5-5-submit|\
  async-image-poll|async-image-batch-get|seedance-video|sd-video|minimax-video|\
  wan-video|happywan-video|omni-video|magi-video|video-poll|comfyui) ;;
  *) printf 'Unknown command: %s\n' "$1" >&2; usage >&2; exit 2 ;;
esac

: "${XINBAO_API_KEY:?Set XINBAO_API_KEY first}"

auth_header() {
  printf 'Authorization: Bearer %s' "$XINBAO_API_KEY"
}

chat_completion() {
  curl -sS -N "${MAIN_BASE}/v1/chat/completions" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gemini-3-flash-c",
      "messages": [
        {
          "role": "user",
          "content": [
            { "type": "text", "text": "请只回复 OK" }
          ]
        }
      ],
      "max_tokens": 16,
      "temperature": 0.1,
      "stream": true
    }'
}

async_image_submit() {
  curl -sS "${ASYNC_BASE}/v1beta/models/gemini-3-pro-image-preview-vip:generateContent" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "contents": [
        {
          "role": "user",
          "parts": [
            { "text": "生成一张黄色香蕉产品图，纯色背景，棚拍光效。" }
          ]
        }
      ],
      "generationConfig": {
        "responseModalities": ["IMAGE"],
        "imageConfig": {
          "output": "url",
          "aspectRatio": "1:1",
          "imageSize": "2K"
        }
      }
    }'
}

async_nb3_submit() {
  curl -sS "${ASYNC_BASE}/v1beta/models/gemini-nano-banana-3:generateContent" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "contents": [{
        "role": "user",
        "parts": [{ "text": "生成一只白色咖啡杯，输出带 Alpha 通道的透明背景 PNG。" }]
      }],
      "generationConfig": {
        "responseModalities": ["IMAGE"],
        "imageConfig": {
          "output": "url",
          "aspectRatio": "1:1",
          "imageSize": "2K",
          "background": "TRANSPARENT"
        },
        "thinkingConfig": { "thinkingLevel": "MEDIUM" }
      }
    }'
}

async_gpt_image_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2.6",
      "prompt": "创建图片,一张黄色香蕉产品图，白底，简洁棚拍风格。",
      "size": "2048x1152",
      "response_format": "url"
    }'
}

async_gpt_image_oai_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2-oai",
      "prompt": "创建图片,一双鞋子的专业商业拍摄，背景干净，材质细节清晰。",
      "quality": "medium",
      "response_format": "url",
      "size": "2048x1152"
    }'
}

async_sunburst_image_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gpt-image-2.6-sunburst-max-oai",
      "prompt": "创建图片,一张精致的腕表广告，金属细节清晰，光线自然。",
      "quality": "xhigh",
      "size": "2048x1152",
      "response_format": "url"
    }'
}

async_seedream_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "doubao-seedream-5-0",
      "prompt": "一张简洁的咖啡产品海报，柔和自然光,1:1",
      "size": "2k",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_seedream_5_5_submit() {
  curl -sS "${ASYNC_BASE}/v1/images/generations" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedream-5.5",
      "prompt": "一张简洁的咖啡产品海报，柔和自然光,1:1",
      "size": "2K",
      "aspect_ratio": "1:1",
      "n": 1,
      "watermark": false,
      "response_format": "url"
    }'
}

async_image_poll() {
  local task_id="${1:?usage: async_image_poll <task_id>}"
  curl -sS "${ASYNC_BASE}/v1/tasks/${task_id}" \
    -H "$(auth_header)"
}

async_image_batch_get() {
  if (( $# < 1 || $# > 100 )); then
    echo "usage: async-image-batch-get <task_id> [task_id ...] (1–100 IDs)" >&2
    return 2
  fi

  local payload
  payload="$(jq -cn --args '{ids: $ARGS.positional}' -- "$@")"

  curl -sS "${ASYNC_BASE}/v1/tasks/batch-get" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d "${payload}"
}

seedance_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "seedance-2.0-fast-720p",
      "prompt": "海边日出，镜头平稳向前推进，柔和的浪声。",
      "duration": 10,
      "ratio": "16:9",
      "generate_audio": true,
      "content": [
        {"type": "text", "text": "海边日出，镜头平稳向前推进，柔和的浪声。"}
      ]
    }'
}

sd_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "ty25-seedance-2.5-480p",
      "prompt": "生成一段产品短视频：镜头环绕、光线柔和、背景简洁。",
      "duration": 5,
      "aspect_ratio": "9:16",
      "resolution": "480p",
      "audio": true
    }'
}

minimax_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "ty-minimaxh3",
      "prompt": "清晨的森林，镜头缓慢穿过树木，阳光洒落。",
      "duration": 6,
      "aspect_ratio": "16:9",
      "resolution": "2K"
    }'
}

wan_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "tyw3-wan3.0-1080p",
      "prompt": "生成一段产品广告短视频，镜头缓慢环绕，配以自然环境音。",
      "duration": 10,
      "aspect_ratio": "16:9",
      "resolution": "1080p",
      "audio": true
    }'
}

happywan_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "tyw3-wan4.0-480p",
      "prompt": "海边日出，镜头平稳向前推进，配以自然浪声。",
      "duration": 5,
      "aspect_ratio": "16:9",
      "resolution": "480p",
      "audio": true
    }'
}

omni_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "tyom-gemini-omni-1.2-flash-1080p",
      "prompt": "海边日出，镜头平稳向前推进，暖色自然光。",
      "duration": 8,
      "resolution": "1080p",
      "aspect_ratio": "9:16",
      "audio": true
    }'
}

magi_video_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "ty-magi2c-1080p",
      "prompt": "海边日出，镜头平稳向前推进，暖色自然光。",
      "duration": 10,
      "resolution": "1080p",
      "aspect_ratio": "16:9",
      "audio": true
    }'
}

video_poll() {
  local task_id="${1:?usage: video_poll <task_id>}"
  curl -sS "${MAIN_BASE}/v1/videos/${task_id}" \
    -H "$(auth_header)"
}

comfyui_task_create() {
  curl -sS "${MAIN_BASE}/v1/videos" \
    -H "$(auth_header)" \
    -H 'Content-Type: application/json' \
    -d '{
      "model": "gqfd",
      "prompt": ".",
      "instanceType": "plus",
      "nodeInfoList": [
        {
          "nodeId": "308",
          "fieldName": "image",
          "fieldValue": "https://example.com/reference.jpg",
          "description": "upload image"
        },
        {
          "nodeId": "306",
          "fieldName": "value",
          "fieldValue": "false",
          "description": "4K output"
        }
      ]
    }'
}

case "${1:-}" in
  chat) chat_completion ;;
  async-image-submit) async_image_submit ;;
  async-nb3-submit) async_nb3_submit ;;
  async-gpt-image-submit) async_gpt_image_submit ;;
  async-gpt-image-oai-submit) async_gpt_image_oai_submit ;;
  async-sunburst-image-submit) async_sunburst_image_submit ;;
  async-seedream-submit) async_seedream_submit ;;
  async-seedream-5-5-submit) async_seedream_5_5_submit ;;
  async-image-poll) async_image_poll "${2:-}" ;;
  async-image-batch-get) shift; async_image_batch_get "$@" ;;
  seedance-video) seedance_video_create ;;
  sd-video) sd_video_create ;;
  minimax-video) minimax_video_create ;;
  wan-video) wan_video_create ;;
  happywan-video) happywan_video_create ;;
  omni-video) omni_video_create ;;
  magi-video) magi_video_create ;;
  video-poll) video_poll "${2:-}" ;;
  comfyui) comfyui_task_create ;;
esac
