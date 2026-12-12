# ShiftProof

**你上了 58 小时的班，工资按 40 小时发的。**

ShiftProof 帮轮班工人核对工资：把班次和时薪填进去，算出"应该拿多少"，再和实发工资一比，告诉你少了多少、少在哪一天。

- 形态：iOS App，**纯本地计算**，无账号、无服务器、无追踪
- 市场：美国优先（FLSA + 加州 + 纽约），二期 UK / AU
- 商业模式：免费（1 个雇主 + 当月）→ 订阅 $3.99/月 或 $19.99/年 → 终身 $39.99
- 当前阶段：**MVP 可运行，未上架**

<p>
<img src="assets/screenshot-federal.png" width="260" alt="本周汇总">
<img src="assets/screenshot-california.png" width="260" alt="加州规则">
<img src="assets/screenshot-editor.png" width="260" alt="记班次">
</p>

## 现在能做什么

- **记班次**：开始/结束时间、不计薪用餐、时薪、班次津贴、小费
- **自动算**：日加班、周加班、双倍、连续第 7 天、regular rate
- **按周看**：左右切换周，每周独立结算
- **对账**：填上实发工资，首页直接显示"少了多少"
- **换规则**：Federal / California / New York 一键切换，数字立刻变
- **夜班**：跨零点的班次自动按自然日拆开，不少算也不多算
- **离线**：数据存本机 JSON，没有任何网络请求

## 跑起来

### 测试（30 秒）

```bash
cd ShiftProofCore && swift test
```

11 个用例全绿：联邦周加班、奖金抬高 regular rate、加州日加班/双倍/第 7 天、纽约无日加班、用餐扣除、短休计薪、班次津贴、跨夜拆分、差额计算。

### App

```bash
cd ShiftProofApp
xcodegen generate
open ShiftProof.xcodeproj
```

Xcode 里选模拟器，⌘R。**不需要 Apple 开发者账号**，模拟器免费跑；真机用免费 Apple ID 也行（7 天签名到期重连即可）。

命令行：

```bash
xcodebuild -project ShiftProofApp/ShiftProof.xcodeproj \
  -scheme ShiftProof \
  -destination 'generic/platform=iOS Simulator' build
```

## 仓库结构

```
ShiftProofCore/            规则引擎（Swift Package，可独立测试）
  Models.swift             Shift / PayPeriod / PayResult
  PayRules.swift           FLSA / 加州 / 纽约（数据驱动，方便每年更新）
  PayCalculator.swift      按日拆分 + 加班判定 + regular rate
ShiftProofApp/             SwiftUI 界面
  AppState.swift           记账、持久化、按周切分
  ContentView.swift        周视图 + 汇总 + 逐日明细
  ShiftEditorView.swift    记/改/删班次
  WeekSettingsView.swift   规则切换、奖金、实发工资
landing/                   验证落地页（待部署）
docs/                      决策、验证计划、规则规格
assets/                    截图
```

## 已知限制（诚实版）

| 限制 | 影响 | 计划 |
|---|---|---|
| 只有美国三个辖区 | 英/澳用户用不了 | 二期 |
| 小费不计入 regular rate | 部分州（如加州）要求计入，会低估 | 二期 |
| 没有多雇主 | 打两份工的人没法分开算 | 下一步 |
| 只算税前 | 用户看到的是税前应得 | 不打算做（税务太复杂，做了就错） |
| 没做 PDF 导出 | 没法拿去找 HR 对账 | 下一步 |
| 未上架 | 还不能下载 | 第 46 天 |

## 下一步

1. **多雇主**：同一周在两家店上班，分开算 overtime
2. **导出 PDF 工资单**：截图/打印，拿去和 HR 对账（也是付费点）
3. **落地页上线 + 社群验证**：拿邮箱，决定要不要继续投时间

> 前三步里，第 3 步最便宜也最重要——代码写得再好，没人要就是白写。
