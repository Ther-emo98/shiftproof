# 第 1 周：验证执行清单（不写代码）

> 目标不是"做出 App"，是用 7 天和 ¥800 验证一件事：**有没有人愿意为"核对工资"付钱**。

## GO / NO-GO 标准

| 信号 | 判定 |
|---|---|
| 邮箱 ≥ 50 **且** 痛点回复 ≥ 20 | 🟢 **GO** — 第 8 天开始写 SwiftUI |
| 邮箱 20–50 或 回复 10–20 | 🟡 **延长 7 天**，换渠道再试一轮 |
| 邮箱 < 20 **且** 回复 < 10 | 🔴 **NO-GO** — 换选题，别硬做 |

> 为什么是 50 而不是 100：冷启动第一周靠纯自然流量，50 个邮箱已经代表真实需求；100 个是成熟渠道的数字。

---

## D0：今天（约 1 小时）

- [ ] 注册 Apple 个人开发者：https://developer.apple.com/programs/enroll/ → Individual → $99
- [ ] 买域名：`shiftproof.app`（Namecheap / Cloudflare Registrar，约 $12/年）
- [ ] 注册 Formspree 免费账号：https://formspree.io → 拿到一个 `https://formspree.io/f/xxxxxxx` 端点
- [ ] 建一个个人邮箱（不要用公司邮箱）用于所有注册

## D1：上线落地页（约 2 小时）

- [ ] 把 `landing/index.html` 里的 `REPLACE_WITH_YOUR_FORM_ID` 换成 Formspree 的 ID
- [ ] 部署（二选一，都免费）：
  - Vercel：`npx vercel` → 选 `landing` 目录 → 得到 `xxx.vercel.app`
  - Cloudflare Pages：拖拽 `landing` 文件夹上传
- [ ] 绑域名（可选，先有链接就行）
- [ ] 用手机打开，确认表单能提交、能收到邮件

## D2–D4：渠道投放（重点，别偷懒）

**原则：不要一上来发广告。** 先在社群里"问问题"，被追问了再给链接。

### Reddit（3 帖，分 3 天发，别同一天）

| 版块 | 帖子标题（英文，直接复制） |
|---|---|
| r/nursing | "Has anyone here actually checked whether their paystub math is right?" |
| r/TalesFromYourServer | "Worked 52 hours last week. Check came in at 40. Is this normal or am I being robbed?" |
| r/KitchenConfidential | "How do you track your hours when the schedule app and the paycheck never match?" |

**正文模板**（不要提产品，只讲事实 + 问问题）：
> Been tracking my shifts in a notes app for a month and the numbers never line up. Overtime gets rounded down, breaks get auto-deducted even when I didn't take one.
> Curious if this is just my spot or if everyone deals with it. How do you guys verify your check?

**被问"你怎么算的"再回复**：贴落地页链接，说"我在做个工具算这个，可以先留个邮箱"。

### Facebook 群（2 个）
- Travel Nurse Pay / CNA Life / Server Life 类群组，发同样的问题贴

### TikTok（1 条，15 秒）
脚本：
> 画面：工资条特写，红笔圈出 "40.00"
> 字幕：POV: you worked 58 hours
> 字幕：your check says 40
> 字幕：nobody checks the math
> 结尾：link in bio

## D5–D7：收数据

- [ ] 每天记录：访问量、邮箱数、评论数、私信数（建个简单表格）
- [ ] 把"被少算工资"的具体故事截图存下来 — 这些是后面 App 首页和 ASO 文案的素材
- [ ] D7 晚上做 GO / NO-GO 判定

---

## 常见坑

1. **Reddit 封号**：新号直接发链接会被删。先评论别人 3–5 条，再发帖。
2. **标题党反噬**：不要写"我做了个 App 帮你维权"，会被当广告。用提问体。
3. **Formspree 收不到邮件**：免费版 50 条/月，够用；确认邮箱验证过。
4. **别急着写代码**：这一周你唯一的产出是"数据"，代码是第 8 天的事。
