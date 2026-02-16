# セットアップ & 実行ガイド（RTX 4090 向け）

## 前提条件

- NVIDIA RTX 4090（24GB VRAM）
- Windows 11
- CUDA Toolkit 12.6（`nvcc` がPATHに必要）
- Visual Studio 2022 + 「C++によるデスクトップ開発」ワークロード
- Python 3.10+

## 環境構築

### 1. UV のインストール（未導入の場合）

```bash
# PowerShell
irm https://astral.sh/uv/install.ps1 | iex
```

### 2. 依存関係のインストール

```bash
cd flux-stream-editor
uv sync
```

### 3. SageAttention2 のビルド（CUDA Toolkit + MSVC 必須）

```bash
# Developer Command Prompt for VS 2022 で実行するか、以下のバッチを実行：
build_sageattention.bat
```

> SageAttention2 は CUDA カーネルを含むため、nvcc + cl.exe（MSVC）が必要です。
> 通常の pip install では入らないため、ソースからビルドします。

### 4. torchao（FP8量子化用、pip で入る）

```bash
uv pip install torchao
```

## 実行方法

### 基本起動（オリジナルと同じ）

```bash
uv run -m realtime_editing_fast.realtime_img2img_server --host 127.0.0.1 --port 6006 --num-inference-steps 2
```

### Phase 1 最適化全部入り

```bash
uv run -m realtime_editing_fast.realtime_img2img_server \
  --host 127.0.0.1 \
  --port 6006 \
  --num-inference-steps 2 \
  --fp8 \
  --ssf
```

### オプション一覧

| フラグ | 説明 | 品質影響 |
|--------|------|----------|
| `--fp8` | FP8量子化を有効化（~1.5x高速、VRAM半減） | 微小 |
| `--ssf` | Stochastic Similarity Filter（類似フレームスキップ） | なし |
| `--ssf-threshold 0.98` | SSF の類似度閾値（高いほどスキップしにくい） | なし |
| `--ssf-max-skip 5` | SSF の最大連続スキップフレーム数 | なし |
| `--attention-backend sage` | アテンションバックエンド指定 | なし |

### 環境変数でも設定可

```bash
FLUX_FP8=1 FLUX_SSF=1 uv run -m realtime_editing_fast.realtime_img2img_server
```

## ブラウザで操作

1. サーバー起動後、ブラウザで `http://localhost:6006` を開く
2. 「Load Model」をクリック（初回はモデルDL + torch.compile で 1-2 分かかる）
3. 「Start」をクリックしてリアルタイム変換開始

## RTX 4090 での推定パフォーマンス

| 構成 | 推定 FPS |
|------|----------|
| オリジナル（SageAttention v1 + compile） | ~5 FPS |
| + SageAttention2 | ~8-10 FPS |
| + FP8量子化 | ~12-15 FPS |
| + SSF（静的シーン） | GPU負荷削減 |

## トラブルシューティング

### SageAttention2 ビルドエラー
- `CUDA_HOME` が設定されているか確認：`nvcc --version`
- `cl.exe` が見つかるか確認：Developer Command Prompt で `where cl`
- Visual Studio 2022 の「C++によるデスクトップ開発」がインストールされているか確認

### VRAM 不足
- `--fp8` を有効にして VRAM を半減させる
- 解像度を下げる（デフォルト 512x512）

### 初回起動が遅い
- モデルのダウンロード（~8GB）+ torch.compile のウォームアップ（~10秒）が初回のみ発生
