# unwish · 把愿望翻译成规格

> 帮助「有想法，但说不清、不会拆、不知道怎么给 AI 下指令」的人，把一句许愿式的话，变成可验收的规格、分阶段任务和可以直接复制的提示词。

**零 API Key、零第三方依赖、不绑定 IDE。** 它是一套装进你现有 AI 编程工具（Claude Code / Cursor / Windsurf / ChatGPT 等）里的纯 Markdown  Skill。

## 为什么做这个

「许愿式编程」失败，通常不是模型能力不够，而是三件事没做：

1. **范围没定**——「做个像小红书一样的 App」，AI 只能替你决定做什么、不做什么；
2. **验收没写**——没有「怎么算做对了」，AI 会随便找个地方停下来说「已完成」；
3. **状态留在对话里**——第三轮开始失忆，改一处坏三处，最后反复重开对话。

但现有解法对「还没学会写需求」的人门槛偏高：GitHub Spec Kit 有 5 步和斜杠命令，BMAD 是多角色代理，Kiro 要换 IDE，OpenSpec 面向已有项目的变更治理。它们都很成熟，只是**起点在「已经会写需求」之后**。

`unwish` 补的是前面那一段：用选择题式访谈，陪用户把话说清楚，再产出一份谁都能直接用的规格与提示词包。

## 站在谁的肩膀上

这个项目没有重新发明方法论，而是把社区已验证的实践编成一套可执行的引导流程：

| 来源 | 借鉴了什么 |
|---|---|
| [Prompt Architect](https://github.com/1434272506-netizen/prompt-architect) | 逐步访谈、每轮 1–3 问、用户可见文本禁止机制黑话 |
| [Prompt Craftsman](https://github.com/zyphraxns/prompt-craftsman) | 每题附推荐答案、拒绝回答时显式列假设并标 `PENDING` |
| [GitHub Spec Kit](https://github.com/github/spec-kit) / [OpenSpec](https://github.com/Fission-AI/OpenSpec) | 规格先行、明确的 Non-Goals、可追踪任务与验收门禁 |
| [Amazon Kiro](https://kiro.dev/) | EARS / Given-When-Then 结构化验收条件 |
| [LeanSpec](https://lean-spec.dev/zh-Hans/docs/guide/why-leanspec) | 轻量、低认知负荷、渐进式披露、上下文控制 |
| [Anthropic 上下文工程实践](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) | 状态外置到文件、减少重复约束、按需加载 |
| 中文社区「许愿式编程」实操总结 | 五段式需求单（目标/输入/输出/边界/验收）、先要方案后写代码、小步可验证循环 |

产物是标准 Markdown，可以喂给任何 AI 工具，也可以在此基础上再接入 Spec Kit / OpenSpec 走更正式的研发流程。

## 它做什么

```text
一句话愿望
   ↓ ① 体检：指出 AI 会替你猜哪些地方，给改写示范
   ↓ ② 访谈：每轮 1–3 个选择题，附「这会影响什么」与推荐选项
   ↓ ③ 规格：docs/SPEC.md（五段式需求单 + 可验收条件 + 明确不做清单）
   ↓ ④ 方案：docs/AGENTS.md + docs/PLAN.md + docs/TASKS.md
   ↓ ⑤ 提示词包：docs/prompts/*.md（启动契约 / 方案 / 单任务 / 报错 / 纠偏）
   ↓ ⑥ 迭代：docs/PROGRESS.md + 跑偏纠偏，直到跑通验收
```

**关键约束**：每一阶段都要你确认才进入下一阶段；按当前进度逐份生成提示词，不会一次甩出 20 份把你淹没。

## 安装

```bash
git clone https://github.com/Kjiwoo-enmikseu/unwish.git
cd unwish
```

| 工具 | 命令 | 落点 |
|---|---|---|
| Claude Code | `./install.sh claude` | `~/.claude/skills/unwish/` |
| Cursor | 在你的项目目录执行 `./install.sh cursor` | `.cursor/rules/unwish.mdc` |
| Windsurf | 在你的项目目录执行 `./install.sh windsurf` | `.windsurfrules` 追加引用 |
| 其他工具 | 在你的项目目录执行 `./install.sh generic` | `AGENTS.md` 追加引用 |
| 全部 | `./install.sh all` | 以上全部 |

也可以直接把 `SKILL.md` 和 `references/` 拷到任意支持自定义指令的 AI 工具里。安装时完整资料会同步到 `~/.unwish/` 作为细则与骨架的共享源，工具侧规则会内嵌完整流程、不写死本机绝对路径。重复执行不会覆盖已有文件、不会重复追加；升级 Skill 内容时请手动同步已存在的文件。

## 怎么用

在 Claude Code / Cursor 里直接说：

> 我有个想法：想做个能帮我整理读书笔记的工具，最好像 Notion 那样，但我说不清具体要什么。

它不会立刻掏代码，而是先告诉你哪几处没定、AI 会替你猜什么，然后一次问 2 个带选项的问题。你回字母就行。聊完，项目里会多出：

```text
docs/
├── answers.md              # 访谈记录与默认假设
├── SPEC.md                 # 做什么、不做什么、怎么算做对了
├── AGENTS.md               # 项目约定与硬性约束（给 AI 看）
├── PLAN.md                 # 技术选型、目录结构、验证策略
├── TASKS.md                # 按顺序可独立验证的任务卡
├── PROGRESS.md             # 迭代记录与假设变更
└── prompts/
    ├── 00-start.md         # 新对话第一条：先复述理解，别写代码
    ├── 01-proposal.md      # 先要方案，不要代码
    ├── 02-task.md          # 单任务实现
    ├── 03-bug.md           # 报错排查
    ├── 04-correct.md       # 跑偏纠偏
    └── 05-teach.md         # 零基础用户的「边做边教我」变体
```

完整走一遍的样子见 [references/examples/walkthrough.md](references/examples/walkthrough.md)。

## 六条纪律

1. 先写「不做什么」，再谈做什么
2. 验收标准先于实现，每条必须可验证
3. 第一轮只要方案与数据结构，不要代码
4. 一次只做一件事，单次改动控制在约 200 行内
5. 每轮结束必须有一次成功运行，报错原文回贴
6. 同一问题改 2–3 次仍没解决，立刻停手定位根因，别让 AI 在错误假设上打补丁

## 目录结构

```text
unwish/
├── SKILL.md                        # 主入口：触发条件、工作流、语言铁律
├── install.sh                      # 一键安装到各 AI 工具
├── references/
│   ├── diagnose.md                 # 愿望体检、需求形状、反模式清单
│   ├── interview.md                # 访谈机制、槽位表、题库与停止规则
│   ├── spec-template.md            # 可验收规格的写法与骨架
│   ├── plan-template.md            # 项目约定、技术方案、任务拆解
│   ├── prompt-templates.md         # 六类提示词模板与工具适配
│   ├── iteration.md                # 迭代闭环、诊断四象限、停止信号
│   └── examples/walkthrough.md     # 从一句许愿到交付的完整示范
└── templates/                      # 可直接复制到项目里的空白骨架
    ├── AGENTS.md
    ├── SPEC.md
    ├── PLAN.md
    ├── TASKS.md
    └── PROGRESS.md
```

## 适用边界

适合：从 0 到 1 的个人项目、小工具、脚本、原型、想不清边界的新想法。

不适合：强耦合遗留系统重构、安全关键或资金链路、需要严格合规治理的团队项目——那些请直接使用 [Spec Kit](https://github.com/github/spec-kit)、[OpenSpec](https://github.com/Fission-AI/OpenSpec) 或 [BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD)，本 Skill 可以作为它们前面的需求澄清入口。

## 贡献

欢迎补充新的失败模式、访谈问题、行业案例和真实走通记录，见 [CONTRIBUTING.md](CONTRIBUTING.md)。

## 许可

MIT · 见 [LICENSE](LICENSE)
