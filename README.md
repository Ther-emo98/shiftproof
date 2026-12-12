# ShiftProof

**你上了 58 小时的班，工资按 40 小时发的。**

ShiftProof 帮轮班工人核对工资：把班次和时薪填进去，算出"应该拿多少"，再和实发工资一比，告诉你少了多少、少在哪一天。

- 形态：iOS App，**纯本地计算**，无账号、无服务器、无追踪
- 市场：美国优先（FLSA + 加州 + 纽约），二期 UK / AU
- 商业模式：免费（1 个雇主 + 当月）→ 订阅 $3.99/月 或 $19.99/年 → 终身 $39.99
- 当前阶段：**v0.3 MVP 功能完成，未上架**
- 图标：绿环 + 勾（"班次已被证明"），见 `assets/app-icon.png`

## 截图

| 本周汇总 | 多雇主 | PDF 对账单 |
|---|---|---|
| <img src="assets/screenshot-federal.png" width="230"> | <img src="assets/screenshot-multi-employer.png" width="230"> | <img src="assets/screenshot-pdf.png" width="230"> |

## 能做什么

- **记班次**：起止时间、不计薪用餐、时薪、班次津贴、小费
- **多雇主**：同一周打两份工，按雇主分别认定加班（法律要求，合并算是错的）
- **自动算**：日加班、周加班、双倍、连续第 7 天、regular rate（含奖金/津贴）
- **按周看**：左右切周，每周独立结算
- **对账**：每个雇主填实发工资，首页红字显示合计差额
- **导出 PDF**：一页 A4 对账单，逐日明细 + 合计 + 差额，直接发给 HR
- **换规则**：Federal / California / New York 一键切换
- **夜班**：跨零点的班次按自然日拆开
- **离线**：数据存本机 JSON，零网络请求
- **首次引导**：3 屏说明，可跳过，只出现一次

## 跑起来

### 测试（3 秒）

```bash
cd ShiftProofCore && swift test
```

13 个用例全绿：

| # | 场景 | 期望 |
|---|---|---|
| 1 | 联邦 45h @ $20 | $950.00 |
| 2 | 含 $100 奖金 | $1,055.56（regular rate 被抬高） |
| 3 | 加州 4 天 × 10h | $880.00 |
| 4 | 加州单日 13h | $320.00 |
| 5 | 加州连续第 7 天 | $1,280.00 |
| 6 | 纽约 5 天 × 10h | $1,100.00 |
| 7 | 8h 班次含 30 分钟用餐 | $150.00 |
| 8 | 短休必须计薪 | $160.00 |
| 9 | 班次津贴进基数 | $1,045.00 |
| 10 | 跨夜班拆分 | 2h + 6h |
| 11 | 多雇主不合并加班 | 50h 无加班，$1,000 |
| 12 | 合并后 regular rate 加权 | $25.00 |
| 13 | 差额计算 | $50.00 |

### App

```bash
cd ShiftProofApp
xcodegen generate
open ShiftProof.xcodeproj
```

Xcode 里选模拟器，⌘R。**不需要 Apple 开发者账号**。

命令行构建 / 回归 PDF：

```bash
xcodebuild -project ShiftProofApp/ShiftProof.xcodeproj \
  -scheme ShiftProof -destination 'generic/platform=iOS Simulator' build

# 生成一份 PDF 到 App 的 tmp 目录（DEBUG 构建才有）
xcrun simctl launch <udid> app.shiftproof.ios -exportPDF
```

## 仓库结构

```
ShiftProofCore/            规则引擎（Swift Package，可独立测试）
  Models.swift             Shift / PayPeriod / PayResult（含多周期合并）
  PayRules.swift           FLSA / 加州 / 纽约（数据驱动）
  PayCalculator.swift      按日拆分 + 加班判定 + regular rate
ShiftProofApp/             SwiftUI 界面
  AppState.swift           雇主、班次、按周设置、持久化
  ContentView.swift        周视图 + 汇总 + 分雇主 + 逐日 + 导出
  ShiftEditorView.swift    记/改/删班次，选雇主
  WeekSettingsView.swift   规则、雇主管理、奖金、实发工资
  PayStatementPDF.swift    UIGraphicsPDFRenderer 版式
  ShareSheet.swift         系统分享
  RootView.swift           首次引导的开关
  OnboardingView.swift     3 屏引导
landing/                   验证落地页（待部署）
docs/                      决策、验证计划、规则规格
docs/app-store/            上架素材包（文案、隐私政策、截图、checklist）
scripts/                   截图合成脚本
assets/                    截图
```

## 已知限制（诚实版）

| 限制 | 影响 | 计划 |
|---|---|---|
| 只有美国三个辖区 | 英/澳用户用不了 | 二期 |
| 小费不计入 regular rate | 加州要求计入，会低估 | 二期 |
| 只算税前 | 看不到到手金额 | 不做（税务做了就错） |
| 没有订阅/付费墙 | 还不能收钱 | 上架前接 StoreKit 2 |
| 未上架 | 还不能下载 | 第 46 天 |

## 落地页与发布物料

| 路径 | 内容 |
|---|---|
| `site/` | 可直接部署的静态站（首页 + 隐私政策） |
| `.github/workflows/pages.yml` | push 到 main 自动发布到 GitHub Pages |
| `marketing/launch-kit.md` | Reddit 帖子、Facebook 群、TikTok 脚本、回复话术、14 天排期 |
| `STATUS.md` | 一页纸：做到哪了、还差什么 |

## 上架素材（已备好）

见 [`docs/app-store/`](docs/app-store/README.md)：

- 英文文案、关键词、审核备注 → `listing.md`
- 隐私政策（可直接托管） → `privacy-policy.html`
- 逐项提交流程 → `checklist.md`
- 5 张 1320×2868 截图 → `screenshots/`

## 下一步

1. **账号下来后提交审核**（清单已备好，2 小时）
2. **StoreKit 2 订阅**（免费 1 个雇主，付费解锁多雇主 + PDF + 历史）
3. **落地页上线 + 社群验证**（最便宜也最重要的一步）
