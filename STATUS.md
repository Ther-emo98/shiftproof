# 现在到哪一步了

一句话：**App 做完了，上架素材做完了，发布物料做完了。剩下四件事必须用你的账号或你的钱。**

---

## 已经做完的

| 类别 | 内容 |
|---|---|
| 规则引擎 | 联邦 / 加州 / 纽约，13 个测试全绿 |
| App | 记班次、多雇主、按周、对账、PDF、引导页、图标 |
| 上架素材 | 英文文案、关键词、审核备注、隐私政策、5 张截图、提交流程 |
| 落地页 | `site/` 可直接部署，带邮箱收集 + 预售开关 |
| 发布物料 | Reddit 3 帖、Facebook 群、TikTok 3 个脚本、12 条回复话术、14 天排期 |
| **线上网站** | **https://ther-emo98.github.io/shiftproof/**（已上线） |
| **邮箱收集** | **已接通**：FormSubmit → qiangshengwang7@gmail.com |

---

## 只剩四件事（都是账号/付款问题，我做不到）

| # | 事项 | 花费 | 时间 |
|---|---|---|---|
| 1 | ~~买域名~~ → 已用 github.io | $0 | ✅ |
| 2 | ~~部署网站~~ | $0 | ✅ |
| 3 | ~~接邮箱收集~~ | $0 | ✅ |
| 4 | 注册 Apple 开发者账号 | $99/年 | 1–2 天审核 |
| 5 | 发 Reddit / Facebook 帖（要账号） | $0 | 30 分钟 |

### 第 2 步的具体操作

```bash
# 1) 在 GitHub 新建空仓库 shiftproof（不要勾 README）
# 2) 本地推上去
cd /Users/ther/Documents/GitHub/shiftproof
git remote add origin git@github.com:Ther-emo98/shiftproof.git
git push -u origin main

# 3) 仓库 Settings → Pages → Source 选 "GitHub Actions"
#    之后每次 push 到 main 会自动发布

# 4) 访问
#    https://ther-emo98.github.io/shiftproof/
```

> 仓库里有 `.github/workflows/pages.yml`，选完 Source 就自动生效，不用再手动构建。

### 第 3 步之后

编辑 `site/index.html`，把这一行换成你的 Formspree 端点：

```js
action="https://formspree.io/f/REPLACE_WITH_YOUR_FORM_ID"
```

---

## 上架那天

打开 `docs/app-store/checklist.md`，从第 1 步开始打勾，两小时能提交。

---

## 顺序建议

1. 今天：第 1–3 步（10 分钟，$0–12）
2. 今天：发 r/nursing 那个观察帖（`marketing/launch-kit.md` 第一节）
3. 一周后：看邮箱数决定要不要继续投时间
4. 有钱了：第 4 步，$99 开账号，提交
