# tianya-digital-human-koubo

[![skills.sh](https://skills.sh/b/316285964/tianya-digital-human-koubo)](https://skills.sh/316285964/tianya-digital-human-koubo)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE.md)

用固定的数字人形象做口播视频。本地 ComfyUI 路线不花积分；云端 Renoise 路线先报价等确认。

## 快速开始

### 1. 准备形象和声音

本技能不随包附带任何人的肖像或声音。首次使用前自备：
- 一张正脸、光线均匀的人物照片（数字人照片或自己的生活照）
- 12–20 秒干声录音 + 逐字文本

按 `references/new-avatar.md` 做形象，填入 `persona.json` → `comfy.hosts.<你的主播名>`。

### 2. 检查环境

```bash
# 本地 ComfyUI 路线（默认，不花积分）
curl -s -m 5 http://127.0.0.1:8188/system_stats
# 需要 ComfyUI + Qwen3-TTS 节点包 + MiniMax H3 ref2va 模型 + 4 步 Lightning LoRA

# 云端 Renoise 路线（花积分）
# 需要 Renoise MCP 连接
```

### 3. 写稿 → 生成 → 剪辑

按 `SKILL.md` 的流程走：写稿 → 审核 → 素材收集 → 切段 → 生成 → 剪辑 → 封面 → 物料包。

## 目录结构

```
tianya-digital-human-koubo/
├── SKILL.md              # 主流程（形象/声音/提示词/切段规则固定在这里）
├── persona.json          # 主播配置模板
├── README.md             # 本文件
├── LICENSE.md            # MIT
├── UPSTREAM_NOTICE.md    # 上游技能署名声明
├── THIRD_PARTY.md        # 第三方组件许可
├── references/           # 详细参考（风格菜单/包装/封面/新形象…）
├── scripts/              # 可执行脚本（生成/剪辑/封面/检查…）
├── templates/            # Remotion 剪辑模板（5 种风格）
├── comfy/                # ComfyUI 工作流 JSON
└── assets/               # 预留素材目录（用户自备形象/声音放这里）
```

## 依赖

- Python 3.10+（PyAV、mediapipe、playwright）
- ComfyUI（本地路线）with Qwen3-TTS + MiniMax H3
- Node.js + Remotion（剪辑模板）
- ffmpeg / ffprobe

详见 `references/install.md`。

## 许可

MIT。详见 `LICENSE.md`。上游技能署名见 `UPSTREAM_NOTICE.md`。第三方组件许可见 `THIRD_PARTY.md`。
