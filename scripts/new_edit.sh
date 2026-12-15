#!/bin/bash
# 起一个剪辑工程：bash new_edit.sh <模板> <工程目录>
#   模板：huazi-916（B 网红花字口播，数据驱动）
#         lin-169（A 小林式解说）
#         reference/launch-169 · reference/tutorial-169 · reference/multihost-169（C / D / E 参考实现，按段重写 Scene）
set -e
# 模板以 templates.pack.md（zip 格式）随 skill 分发：SkillHub 单包最多 200 个文件、且只允许若干扩展名。
# 首次起工程时就地解压出 templates/，之后照常用。
SKILL_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ ! -d "$SKILL_ROOT/templates" ] && [ -f "$SKILL_ROOT/templates.pack.md" ]; then
  PYX=""; for p in python3 python; do command -v $p >/dev/null 2>&1 && PYX=$p && break; done
  "$PYX" -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$SKILL_ROOT/templates.pack.md" "$SKILL_ROOT"
fi
TPL="$1"; DST="$2"
[ -z "$TPL" ] || [ -z "$DST" ] && { echo "用法：bash new_edit.sh <模板> <工程目录>  （模板：huazi-916 / lin-169 / reference/launch-169 / reference/tutorial-169 / reference/multihost-169）"; exit 1; }
SRC="$(cd "$(dirname "$0")/.." && pwd)/templates/$TPL"
[ -d "$SRC" ] || { echo "没有模板 $TPL（可用：huazi-916、lin-169、reference/launch-169、reference/tutorial-169、reference/multihost-169）"; exit 1; }
[ -e "$DST/src" ] && { echo "$DST 里已经有 src/，不覆盖"; exit 1; }
mkdir -p "$DST" && cp -R "$SRC/." "$DST/"
# Noto emoji 素材只存一份（templates/packaging/public/emoji），huazi-916 工程从这里补回
if [ "$TPL" = "huazi-916" ] && [ ! -d "$DST/public/emoji" ]; then
  EMOJI_SRC="$(cd "$(dirname "$0")/.." && pwd)/templates/packaging/public/emoji"
  [ -d "$EMOJI_SRC" ] && { mkdir -p "$DST/public"; cp -R "$EMOJI_SRC" "$DST/public/"; }
fi
# 参考实现不带素材：音效和配乐从花字模板拿
if [ ! -f "$DST/public/sfx/pop.wav" ]; then mkdir -p "$DST/public" && (cp -R "$(dirname "$SRC")/../huazi-916/public/sfx" "$(dirname "$SRC")/../huazi-916/public/music" "$DST/public/" 2>/dev/null || cp -R "$(dirname "$SRC")/huazi-916/public/sfx" "$(dirname "$SRC")/huazi-916/public/music" "$DST/public/" 2>/dev/null || true); fi
# node_modules：npm 源常 SSL 失败，优先从本机已有的 Remotion 4.0.408 工程克隆（APFS 克隆不占空间）
for c in ${DH_NODE_MODULES_FROM:-} ~/Desktop/packaging-lab ~/Desktop/renoise-koubo/edit ~/Desktop/renoise-academy-ep3/film; do   # 本机已有 Remotion 工程就克隆它的 node_modules（可用 DH_NODE_MODULES_FROM 指定），否则 npm install
  if [ -d "$c/node_modules/remotion" ] && [ -d "$c/node_modules/lottie-web" ] && [ -d "$c/node_modules/d3-geo" ]; then cp -cR "$c/node_modules" "$DST/" 2>/dev/null || cp -R "$c/node_modules" "$DST/"; echo "node_modules ← $c"; break; fi
done
[ -d "$DST/node_modules" ] || (cd "$DST" && npm install)
# Linux：Remotion 下载 Chrome Headless Shell 后的解压在新版 Node 上会静默失败（只解出 LICENSE，渲染报 No browser found）。
# 第一次下载后用 Python 解压并缓存到 ~/.cache/dh-remotion，之后的工程直接复用（硬链接，不占空间）。
if [ "$(uname -s)" = Linux ]; then
  HSC=~/.cache/dh-remotion/chrome-headless-shell; HSD="$DST/node_modules/.remotion/chrome-headless-shell"
  BIN=linux64/chrome-headless-shell-linux64/chrome-headless-shell
  if [ ! -x "$HSD/$BIN" ]; then
    if [ -x "$HSC/$BIN" ]; then mkdir -p "$(dirname "$HSD")" && rm -rf "$HSD" && (cp -al "$HSC" "$HSD" 2>/dev/null || { rm -rf "$HSD"; cp -R "$HSC" "$HSD"; })
    else
      (cd "$DST" && npx remotion browser ensure >/dev/null 2>&1) || true
      if [ ! -x "$HSD/$BIN" ] && [ -f "$HSD/chrome-headless-shell-linux64.zip" ]; then
        python3 -c "import zipfile,os,sys; z=zipfile.ZipFile(sys.argv[1]); [os.chmod(z.extract(i,sys.argv[2]),(i.external_attr>>16)&0o777 or 0o644) for i in z.infolist()]" "$HSD/chrome-headless-shell-linux64.zip" "$HSD/linux64"
      fi
      [ -x "$HSD/$BIN" ] && mkdir -p "$(dirname "$HSC")" && rm -rf "$HSC" && cp -R "$HSD" "$HSC" && rm -f "$HSC/chrome-headless-shell-linux64.zip"
    fi
    [ -x "$HSD/$BIN" ] && echo "✓ Chrome Headless Shell 就绪" || echo "⚠ Chrome Headless Shell 没装好：渲染报 No browser found 时，进工程跑 npx remotion browser ensure 后再跑一次本脚本"
  fi
fi
# 音效 / 占位配乐：仓库里不带第三方音频，缺了就用代码合成一套（无版权）
if [ ! -f "$DST/public/sfx/pop.wav" ] || [ ! -f "$DST/public/music/bgm.mp3" ]; then
  PY=""; for p in python3 python3.14 python3.13 python3.12 python3.11 python; do command -v $p >/dev/null 2>&1 && $p -c "import numpy" 2>/dev/null && PY=$p && break; done
  [ -n "$PY" ] && "$PY" "$(dirname "$0")/make_assets.py" "$DST/public" || echo "⚠ 没找到装了 numpy 的 Python，音效没生成：python3 -m pip install numpy 后跑 python3 $(dirname "$0")/make_assets.py $DST/public"
fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ "$TPL" = "lin-169" ]; then
  echo "✓ $DST 已就绪（小林式）。放入 public/main.mp4（cut/joined.mp4）、public/broll/、public/stickers/、public/cut/*.webm；然后："
  echo "  python3 $ROOT/scripts/lin_subs.py script.json --tl $DST/src/tl.json --out $DST/src/cues.json --disp disp.txt"
  echo "  python3 $ROOT/scripts/lin_scenes.py plan.json --tl $DST/src/tl.json --out $DST/src/scenes.json --face   （plan 写法见 $DST/plan.example.json）"
  echo "  python3 $ROOT/scripts/lin_sfx.py $DST/src/scenes.json --out audio && python3 $ROOT/scripts/lin_mix.py --voice cut/joined.mov --bgm 曲子 --sfx audio/sfx_bus.wav --out $DST/public/mix.wav"
elif [ "$TPL" = "huazi-916" ]; then
  echo "✓ $DST 已就绪。放入 public/main.mp4、public/voice.wav、src/tl.json，改 src/edit.json，然后："
  echo "  python3 $ROOT/scripts/check_edit.py $DST/src"
else
  echo "✓ $DST 已就绪（参考实现）。换 src 里的时间轴，按本期稿子重写 Scene；素材路径看代码里的 staticFile(…)"
fi
