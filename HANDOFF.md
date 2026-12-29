# unwish 项目交接包

> 交接日期：2026-12-29 · 项目路径：`/workspace/unwish` · 当前版本：初始可用版（3 个提交，**已发布到 GitHub**：https://github.com/Kjiwoo-enmikseu/unwish ）

这份文档用于让项目所有者或接手人在**不依赖此前对话**的情况下，完整了解项目来龙去脉、当前状态、遗留事项与下一步操作。

---

## 一、背景与缘起

### 1.1 最初诉求

项目所有者希望做一个**自己用、并发布到 GitHub** 的项目，目标是帮助这样一类人：

> 有想法，但在表达需求、AI 技术、提示词工程、剖析需求、项目构建上卡住；停留在「许愿式编程」——对着 AI 说一句模糊的愿望，然后反复失望。

### 1.2 过程中的关键转向

最初曾直接动手搭骨架，被明确要求停下：**「不要自己乱构建，你的能力有限，可以搜索一下其他人的经验」**。于是先做了社区调研，再基于调研结果和所有者确认的方向落地，而不是凭空设计。

### 1.3 调研结论

| 维度 | 已验证的社区经验 |
|---|---|
| 许愿失败的根因 | 不是模型不行，而是**范围/边界未定义**、**验收标准缺失**、**上下文与状态散落在对话里** |
| 通用需求单 | 中文社区反复出现的五段式：**目标 / 输入 / 输出 / 边界 / 验收**，外加技术栈约束、项目约定引用、禁止改动范围 |
| 成熟 SDD 工具 | GitHub Spec Kit（Constitution→Specify→Clarify→Plan→Tasks→Implement）、OpenSpec（提案→应用→归档）、BMAD-METHOD（12+ 角色代理）、Amazon Kiro（EARS+Hooks）、LeanSpec（单文件起步、<2000 token） |
| 分层认知 | Thoughtworks 将 SDD 分为 Spec-First / Spec-Anchored / Spec-As-Source 三层，不建议盲从第三层 |
| 真正对口「不会表达」的 | Prompt Architect（每轮 1–3 问、附 2–4 个示例、先复述理解、禁止机制黑话）、Prompt Craftsman（每题附推荐答案、拒答时显式标 `PENDING`）、YPrompt（对话挖掘需求，但强依赖模型 API） |
| 上下文工程趋势 | Anthropic 2026 实践：少写死规则、渐进式披露、规格存仓库按需引用 |

### 1.4 定位与空白

现有 SDD 工具都假设用户**已经会写需求、会用 CLI 或 IDE**；访谈类 skill 解决了「问出来 → 写提示词」，但没把「一句话愿望 → 可验收规格 → 分阶段任务 → 每轮可复制提示词 → 跑偏后怎么纠偏」串成一条零门槛链路。

所以 `unwish` 定位为**「许愿者的入口层」**：不造新 SDD 框架，而是把已验证的方法论压缩成选择题式访谈 + 自动体检 + 可验收规格 + 分阶段提示词包，产物可喂给任何 AI 工具，也能作为 Spec Kit / OpenSpec 的前置澄清步骤。

### 1.5 已确认的方向（所有者拍板）

| 问题 | 决定 |
|---|---|
| 项目形态 | **AI Agent Skill**（纯 Markdown 指令，跑在用户已有的 Claude Code / Cursor 等工具里） |
| 覆盖范围 | **完整链路**（体检 → 访谈 → 规格 → 方案与任务 → 提示词包 → 迭代闭环） |
| API 依赖 | **完全离线零 Key**（确定性模板 + 题库 + 规则引擎，clone 即用、不产生费用、不泄露想法） |

---

## 二、项目现状

### 2.1 交付内容

- **主入口** `SKILL.md`：触发条件、六步工作流、语言铁律（用户可见文本不出现机制黑话）
- **方法论参考** `references/`：诊断、访谈、规格模板、方案模板、提示词模板、迭代闭环、完整走通示范
- **项目骨架** `templates/`：`AGENTS.md`、`SPEC.md`、`PLAN.md`、`TASKS.md`、`PROGRESS.md`
- **安装脚本** `install.sh`：支持 `claude` / `cursor` / `windsurf` / `generic` / `all`
- **仓库文档** `README.md`、`CONTRIBUTING.md`、`LICENSE`（MIT）、`.gitignore`、`HANDOFF.md`

### 2.2 核心工作流

```text
一句话愿望
  ↓ ① 体检：指出 AI 会替你猜哪些地方，给改写示范
  ↓ ② 访谈：每轮 1–3 个选择题，附「这会影响什么」与推荐选项
  ↓ ③ 规格：docs/SPEC.md（五段式需求单 + 可验收条件 + 明确不做清单）
  ↓ ④ 方案：docs/AGENTS.md + docs/PLAN.md + docs/TASKS.md
  ↓ ⑤ 提示词包：docs/prompts/（00-start / 01-proposal / 02-task / 03-bug / 04-correct / 05-teach）
  ↓ ⑥ 迭代：docs/PROGRESS.md 状态外置 + 跑偏纠偏，直到跑通验收
```

**六条纪律**：先写「不做什么」；验收先于实现且可验证；第一轮只要方案不要代码；一次只做一件事（约 200 行内）；每轮必须有一次成功运行、报错原文回贴；同一问题改 2–3 次仍没解决立刻停手定位根因。

### 2.3 已完成验证

| 检查项 | 结果 |
|---|---|
| 安装脚本隔离目录测试 | 通过，`install.sh all` 正常落盘 |
| 安装脚本重复执行 | 幂等，不覆盖已有文件、不重复追加 |
| `bash -n install.sh` | 通过 |
| 全部 Markdown 内部链接 | 无断链 |
| Git 仓库 | 已初始化，工作树干净 |

### 2.4 Git 提交

```text
d04b6eb docs: set GitHub username in clone URL
31cae6e feat: initial unwish skill - from wish to verifiable spec
```

`README.md` 中的 clone 地址已改为 `https://github.com/Kjiwoo-enmikseu/unwish.git`。

---

## 三、交代事项（重要）

### 3.1 GitHub 发布状态：已完成

**已于 2026-12-29 23:20 推送成功**：`main` 分支 3 个提交全部上线，线上公开仓库 https://github.com/Kjiwoo-enmikseu/unwish 可正常访问，远端 HEAD 与本地一致。

以下为发布前走过的弯路，保留作为排查记录，避免重复踩坑：

1. 本地 `github-connector` 返回的 OAuth 令牌 `ghu_sOoK...ABJW` 已被 GitHub 判为 `401 Bad credentials`，Git HTTPS 推送报 `Invalid username or token`；
2. 多次「重新连接 GitHub」后，连接器网关缓存的仍是同一枚失效令牌，未刷新；
3. 所有者提供了 GitHub 账号密码，用浏览器成功通过密码校验，但 GitHub 触发**新设备验证**，验证码发送到账号绑定邮箱 `b*******@agent.qq.com`；
4. 该邮箱是 WorkBuddy 的 Agent 邮箱（`@agent.qq.com`），**与个人 QQ 邮箱完全隔离，不能用 QQ 邮箱 App 登录**；仅支持微信扫码登录 `agent.qq.com` 或「Agent Mail」小程序；
5. 沙箱侧无 Agent Mail CLI 授权与邮件读取 API，扫码登录尝试未等到确认；随后所有者决定改为把项目流转到本机处理。

**最终解决方式**：项目所有者新建空仓库 `unwish`，生成 Fine-grained Personal Access Token 并补齐 `Only select repositories → unwish` 与 `Repository permissions → Contents: Read and write` 后，用该令牌一次性完成推送；本地 `.git/config` 中的令牌已清除。

**结论：不要再在沙箱里反复重试连接器令牌或登录。后续更新直接用本机凭据或新令牌推送即可。**

### 3.2 凭据与安全（务必处理）

- 所有者的 GitHub 账号密码与临时推送令牌都曾在对话中明文出现。**请确认临时令牌已在 GitHub 令牌列表 Delete/Revoke，并尽快修改 GitHub 密码、开启两步验证**（GitHub 已要求 2027-02-11 前启用 2FA）。
- 连接器网关中仍缓存失效令牌，可在 WorkBuddy 桌面端「专家·技能·连接器 → 连接器 → GitHub」先断开再重新授权，或直接使用本机凭据。
- 交接包及仓库文档中**不含任何明文密码或有效令牌**。

### 3.3 后续推送方式

线上仓库已存在。后续在本机更新后：

```bash
cd unwish
git pull --rebase origin main
git push origin main
```

若从零重新推送一份本地副本，remote 已指向 `https://github.com/Kjiwoo-enmikseu/unwish.git`，直接 `git push -u origin main`（使用本机已配置的凭据或临时令牌）。

建议在 GitHub 仓库页补上 Description、Topics（如 `ai-agent`、`prompt-engineering`、`spec-driven-development`、`skill`），方便被发现。

### 3.4 本机使用方式

```bash
./install.sh claude    # 或 cursor / windsurf / generic / all
```

安装后，在 AI 工具里直接说「我有个想法……但说不清具体要什么」即可触发。完整走通示范见 `references/examples/walkthrough.md`。

---

## 四、后续可选增强（非阻塞）

按优先级排列，均未纳入第一版：

1. **补充行业访谈题库**：按 Web 工具 / 数据分析 / 自动化脚本 / 内容类等场景沉淀高频问题与典型错误假设
2. **真实走通案例集**：收集用户从愿望到验收的真实记录，替换/补充 walkthrough
3. **导出适配**：产出物一键映射到 Spec Kit `/speckit.specify` 或 OpenSpec 提案格式
4. **多语言版本**：英文 SKILL.md 与 references（当前全中文）
5. **轻量自检脚本**：纯本地检查 `SPEC.md` 是否缺验收条件、是否存在模糊词，作为可选门禁
6. **GitHub Action**：校验 PR 中的 SKILL.md frontmatter 与本地链接（可参考 `Kjiwoo-enmikseu/skill-tuner` 的 ST01–ST13 静态检查）

---

## 五、适用边界与风险提示

| 适用 | 不适用 |
|---|---|
| 从 0 到 1 的个人项目、小工具、脚本、原型、边界尚不清晰的新想法 | 强耦合遗留系统重构、安全关键或资金链路、需严格合规治理的团队项目 |

不适用的场景请直接使用 GitHub Spec Kit / OpenSpec / BMAD-METHOD；`unwish` 可作为它们前面的需求澄清入口。

其他注意：

- 项目是纯 Markdown 指令，效果取决于所搭载的 AI 工具是否可靠遵循指令；遇到不遵循时可把 `SKILL.md` 的约束前移或改为项目级 `AGENTS.md`
- 安装脚本只做追加/复制，不覆盖已有文件；若需升级 Skill 内容，需手动同步 `~/.unwish/` 与工具侧落点
- 保持「每阶段需用户确认」的门禁，不要为了省事跳过体检与访谈直接生成代码

---

## 六、交接检查清单

- [ ] 下载并解压 `unwish-handoff.zip`，确认 `HANDOFF.md`、`SKILL.md`、`install.sh`、`references/`、`templates/` 齐全
- [x] 在 GitHub 新建空仓库 `unwish` 并推送 3 个提交，线上公开可访问
- [ ] 撤销临时 Fine-grained token（`unwish-push`）
- [ ] 修改 GitHub 密码并开启两步验证
- [ ] 在本机项目目录执行 `./install.sh claude`（或对应工具），确认落点正确
- [ ] 用 `references/examples/walkthrough.md` 中的例子跑一遍，验证触发与六步流程
- [ ] 给仓库补 Description / Topics / Release 标签
