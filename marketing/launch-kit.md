# 发布作战包

> 目标不是"发广告"，是拿到 30 条"我被少算过工资"的真实回复 + 50 个邮箱。
> 所有英文文案可直接复制。

## 三条原则

1. **先问，后给。** 没人喜欢上来就贴链接的陌生人。
2. **必须承认你是作者。** 被扒出来是马甲，账号就废了；承认反而加分。
3. **一个版块一天只发一次。** 同一天跨版群发会被判 spam。

---

# 一、观察帖（不带链接，只问问题）

用途：收集痛点原话，这些原话就是后面 App Store 描述和广告素材。

## 1. r/nursing

**标题**
```
Does anyone else's pay stub never match the hours they actually worked?
```

**正文**
```
Third paycheck in a row where the math doesn't line up for me, and I'm starting to think I'm the problem.

I tracked my shifts in Notes for a month: four 12.5s and one 8, so 58 hours over two weeks. The stub came back with 46.5 regular hours and zero OT. I called payroll, got "that's how the system rounds" and a shrug.

Genuinely asking: how do the rest of you verify this? Do you keep your own log, or just trust it? Has anyone actually gotten payroll to fix a check, and if so, what did you bring them?
```

> **版规提醒**：r/nursing 明令禁止自我推广和未报备的问卷。**全程不提产品**。有人私信问"你是不是在做 App"，再如实说。

## 2. r/TalesFromYourServer

**标题**
```
Worked 52 hours last week. Check says 40. Is this normal or am I being robbed?
```

**正文**
```
Closing shifts, clopens, and a double on Saturday. Added it up: 52 hours. Stub says 40 regular, 0 OT.

Manager says "we go by the schedule." The schedule is not what I worked.

Before I make this a whole thing with the labor board — is this just how every restaurant runs, or is my spot especially creative about it?
```

## 3. r/KitchenConfidential

**标题**
```
How do you actually track your hours when the schedule app and the paycheck never agree?
```

**正文**
```
Our scheduling app says 41.5. The paycheck says 38. Nobody can explain the gap, and I'm the only one who seems bothered by it.

What do you use to keep your own record? Photos of the time clock? Notes app? Just vibes?
```

---

# 二、发布帖（带链接，明确署名）

用途：拿到第一批真实用户。

## 1. r/SideProject

**标题**
```
I built a free iOS app that checks whether your paycheck paid you correctly for overtime
```

**正文**
```
Every shift worker I know has a story about a check that didn't add up, and nobody ever verifies the math. I got tired of doing it in a spreadsheet, so I built ShiftProof.

You enter start/end times, unpaid breaks, hourly rate, shift differential, tips. It computes the regular rate (including bonuses — the part almost everyone gets wrong) and applies the actual rules:

- US Federal: 1.5× after 40 in a workweek
- California: 1.5× after 8/day, 2× after 12, plus the 7th consecutive day
- New York: 1.5× after 40

Two things I'm proud of: overtime is computed **per employer** (work 30h at one job and 20h at another and you have zero OT hours — pooling them is wrong), and it exports a one-page PDF statement you can hand to HR.

No account, no server, no analytics. Everything stays on the device.

App Store link (free): [LINK]
Would love feedback on the rules math more than the design — if it's wrong for your state, I want to know.

```

## 2. r/iosapps

**标题**
```
ShiftProof — offline overtime/paycheck calculator for shift workers (free, no account)
```

**正文**
```
Short version: enter your shifts, see what your check should have been, export a PDF.

Built for hourly workers — nursing, restaurants, warehouse, retail. Three rule sets (federal, California, New York), per-employer overtime, and it handles overnight shifts by splitting them at midnight.

No sign-up. No network calls. Data is a JSON file in the app's Documents folder.

[LINK]

Happy to answer anything about the rules engine — the California 7th-consecutive-day logic was the part that took the longest to get right.

```

## 3. r/indiehackers

**标题**
```
Launched a pay-calculator app with zero backend — here's the rules engine design
```

**正文**
```
Shipped ShiftProof this week: an iOS app that tells shift workers what their paycheck should have been.

The interesting engineering constraint was "no server". That means:
- All rules (FLSA, California daily OT, New York) are data, not code branches
- Every rule has a fixture test — 13 of them, including the $100-bonus-raises-your-regular-rate case
- Overnight shifts split at calendar midnight before overtime is applied
- PDF is rendered with UIGraphicsPDFRenderer, no dependency

Monetization plan is a subscription for multi-employer + PDF, but it's free during validation. Happy to share the test cases if anyone's building something similar.

[LINK]

```

> **版规提醒**：r/SideProject 和 r/indiehackers 接受发布，但要求你在标题或正文里说清楚是"自己做的"。上面都写了。

---

# 三、Facebook 群（转化率最高的地方）

搜索并申请加入这些群，**先潜水两天、评论三条**，再发：

| 群 | 规模 | 发什么 |
|---|---|---|
| Travel Nurse Pay | 大 | 观察帖第 1 条 |
| CNA / Nursing Assistant | 中 | 观察帖第 1 条 |
| Server Life | 大 | 观察帖第 2 条 |
| Warehouse / Forklift Workers | 中 | "换工作后工资对不上"角度 |
| 本地 "Restaurant Workers [城市]" | 小 | 最容易互动 |

**发帖前先问管理员**：`Hi — I built a free tool for checking overtime pay. Is it okay to share it here if I disclose that I made it?` 被拒绝就只发问题帖。

---

# 四、TikTok / Reels（15 秒，拍 3 条不同开头）

**脚本 A**
```
画面：工资条特写，红笔圈出 "40.00"
字幕：POV: you worked 58 hours
字幕：your check says 40
字幕：nobody checks the math
字幕：so I built something
结尾：link in bio
```

**脚本 B（对着镜头说）**
```
"Your hourly rate is not what your overtime is worth.
If you got a $100 bonus last week, your regular rate went up — and so did every overtime hour.
Nobody recalculates it. That's $55 you never see."
```

**脚本 C（对比实验）**
```
左边：Excel 表格，手动算 45 小时
右边：App 三秒出结果
字幕：same math, different century
```

---

# 五、回复话术（直接抄）

**Q: Is it free?**
```
Free for one employer and the current week. The paid tier (when it exists) will be for multiple employers and the PDF export. Right now everything's unlocked during beta.
```

**Q: Does it work in Texas / Florida / my state?**
```
Federal rules apply in all 50 states, and that's what it defaults to. California and New York have their own rule sets. If your state has daily overtime (like Colorado or Nevada), it's not in yet — that's exactly the feedback I need.
```

**Q: How is this different from HoursTracker / Clockify?**
```
Those track time. This one answers "was I paid correctly" — it computes your regular rate including bonuses and compares the result to your actual check. Different question.
```

**Q: This is an ad.**
```
Fair. I built it because my own checks never matched, and I'm being upfront that it's mine. If it's not useful, ignore it — no hard feelings.
```

**Q: Can it handle two jobs?**
```
Yes, and this is the part I care most about: overtime is per employer. 30 hours at one and 20 at another is zero OT hours. Pooling them would tell you that you're owed money you aren't — which is worse than useless.
```

---

# 六、私信模板（有人留言"我会用"时）

**第一条（不要贴链接）**
```
Hey — saw your comment about the check not adding up. I'm the person who built that pay calculator. Want me to send you the link, or would you rather I just tell you how to check it by hand?
```

**对方说"发我"之后**
```
Here it is: [LINK]
It's free right now. If the math looks wrong for your state, tell me — that's the whole reason I'm doing this.
```

---

# 七、两周排期

| 天 | 动作 | 目标 |
|---|---|---|
| D1 | r/nursing 观察帖 | 10 条回复 |
| D2 | r/TalesFromYourServer 观察帖 | 8 条回复 |
| D3 | 部署落地页 + 上线 Formspree | 有链接 |
| D4 | r/SideProject 发布帖 | 20 个访问 |
| D5 | Facebook 群 ×2（先问管理员） | 10 个邮箱 |
| D6 | TikTok 脚本 A 发一条 | 500 播放 |
| D7 | 汇总：邮箱数、痛点原话 | 判断 GO/NO-GO |
| D8–14 | 回复所有评论 + 私信 + 再发 2 条短视频 | 累计 50 邮箱 |

---

# 八、判断标准

| 信号 | 含义 |
|---|---|
| 有人问"什么时候能下载" | 🟢 强需求 |
| 有人主动说"我上周被少算了 X 元" | 🟢 强需求，抄下来当素材 |
| 只有点赞，没有评论和私信 | 🟡 话题有共鸣，但没到痛 |
| 0 回复 | 🔴 这个人群不在 Reddit，换渠道（TikTok / 微信群 / 劳务市场） |

---

# 九、你需要准备的两样东西

1. **一个 Reddit 账号**，注册满 7 天、 karma ≥ 10，否则新号发帖会被自动删（先去 r/AskReddit 评论几天）
2. **一个 Formspree 端点**，替换 `site/index.html` 里的 `REPLACE_WITH_YOUR_FORM_ID`
