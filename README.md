# Terminal Bench 评测任务设计样本集

[![verify](https://github.com/1ouxilisi/terminal-bench-eval-suite/actions/workflows/verify.yml/badge.svg)](https://github.com/1ouxilisi/terminal-bench-eval-suite/actions/workflows/verify.yml)

两个可直接复跑、可自动判分的 Terminal / Coding Agent 评测任务包，用来展示 **AI 评测任务设计** 的完整工程链路：题面、Docker 环境、带 bug 仓库、黄金解法、可见测试、隐藏测试、防作弊判卷器与难度校准。

> 这不是模型训练工程，而是“给 Coding Agent 出一套能自动判分的工程题”。

## 两个任务

| 任务 | 方向 | 可见测试 | 隐藏测试 | Baseline 失败 | Golden 分数 |
|---|---|---:|---:|---:|---:|
| [`tasks/tinyinfer`](tasks/tinyinfer) | CPU-only 推理管线：tokenizer、坏数据清洗、batching、准确率/吞吐指标 | 10 | 9 | 8/10 | 1.0 |
| [`tasks/torch`](tasks/torch) | CPU-only PyTorch 推理：checkpoint、masked pooling、确定性、partial batch、指标 | 13 | 10 | 10/13 | 1.0 |

两个任务互补：`tinyinfer` 偏纯 Python 评测工程，`torch` 补 PyTorch 推理生命周期、CPU-only 部署与模型序列化。

## 一键验证

```bash
./verify_all.sh
```

或者单独验证一个任务：

```bash
./tasks/tinyinfer/verify.sh
./tasks/torch/verify.sh
```

每个脚本会：复制带 bug 仓库到临时目录 → 应用 `solution.patch` → 跑可见测试 → 跑隐藏测试 → 调用判卷器输出 JSON 分数。要求 Python 3.11+；`torch` 任务需要本机已安装 `torch`（见 `tasks/torch/repo/requirements.txt`）。

## 每个任务包包含什么

```text
tasks/<task>/
├── prompt.md          # 给 Coding Agent 的题面
├── config.yaml        # 任务元数据、资源限制、判卷命令、难度校准
├── Dockerfile         # 可复现运行环境
├── solution.patch     # 黄金解法
├── repo/              # Agent 初始工作区（带 bug）
├── grader/
│   ├── grader.py      # 判卷器：可见 40% + 隐藏 60%，输出 JSON
│   ├── tests.sha256   # 可信测试哈希
│   └── hidden_tests/  # 隐藏测试
└── verify.sh          # 一键验证
```

## 判卷与防作弊

- **测试哈希校验**：Agent 改可见测试会直接失败。
- **隐藏测试**：覆盖空输入、全坏输入、无标签、batch 不变性、padding 不变性、重复推理、CLI 契约等边界。
- **隐藏数据**：硬编码样例输出过不了隐藏测试。
- **离线环境**：`config.yaml` 标注 `network: none`，镜像无外部网络依赖。
- **结构化输出**：判卷器返回 `passed`、`score`、`visible_passed`、`hidden_passed`、`reason` 与两段日志，便于批量统计。

> 注意：仓库为了展示，把 `grader/hidden_tests/` 一并放进了公开目录。真实投放时，隐藏测试和可信哈希应放在 Agent 工作区之外，只挂载给判卷器。

## 岗位映射

| 岗位要求 | 本样本集对应实现 |
|---|---|
| 设计模型训练/推理类评测任务 | 两个任务覆盖 tokenizer、坏数据、batching、指标、checkpoint、pooling、确定性推理 |
| 用 Docker 搭可复现环境 | 每任务独立 `Dockerfile`，CPU-only、`network: none` |
| 写黄金解法并验证 | `solution.patch` + 可复跑 `verify.sh` |
| 设计判卷器防作弊 | 可信测试哈希、隐藏测试、隐藏数据、JSON 判分 |
| 难度校准 | baseline 失败数、golden 全过、预计 20–40 步、30 分钟时间限制 |
| PyTorch / 推理生命周期 | `tasks/torch`：Embedding + masked mean pooling + checkpoint 加载 + CPU 推理 |

## 边界与不声称

- 两个任务都是小规模、合成数据、CPU-only 的评测样本，不是前沿模型能力榜单。
- 判卷器验证的是题目可判分、防作弊和难度校准是否成立，不代表模型真实生产表现。
- 原始独立仓库仍保留：
  [terminal-bench-tinyinfer](https://github.com/1ouxilisi/terminal-bench-tinyinfer) ·
  [terminal-bench-torch](https://github.com/1ouxilisi/terminal-bench-torch)。
