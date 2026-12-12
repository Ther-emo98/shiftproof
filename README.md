# ShiftProof

**你上了 58 小时的班，工资按 40 小时发的。**

ShiftProof 帮轮班工人核对工资：把班次和时薪填进去，算出"应该拿多少"，再和实发工资一比，告诉你少了多少、少在哪一天。

- 形态：iOS App，纯本地计算，无账号、无服务器、无追踪
- 市场：美国优先（FLSA + 加州 + 纽约），二期 UK / AU
- 商业模式：免费（1 个雇主 + 当月）→ 订阅 $3.99/月 或 $19.99/年 → 终身 $39.99
- 当前阶段：**MVP 骨架可运行，尚未上架**

![当前界面](assets/screenshot-federal.png)

## 现在有什么

| 模块 | 状态 | 位置 |
|---|---|---|
| 算薪规则引擎 | ✅ 10 个单元测试全绿 | `ShiftProofCore/` |
| SwiftUI 界面 | ✅ 模拟器可运行 | `ShiftProofApp/` |
| 验证落地页 | ✅ 待部署 | `landing/index.html` |
| 决策与合规记录 | ✅ | `docs/decisions.md` |
| 验证计划 | ✅ | `docs/week1-validation.md` |
| App Store 上架 | ⏳ 等账号（第 46 天） | — |

## 怎么跑

### 跑测试（最快，30 秒）

```bash
cd ShiftProofCore
swift test
```

10 个用例覆盖：联邦周加班、奖金抬高 regular rate、加州日加班/双倍/连续第 7 天、纽约无日加班、用餐扣除、短休计薪、班次津贴、差额计算。

### 跑 App

```bash
cd ShiftProofApp
xcodegen generate          # 生成 ShiftProof.xcodeproj
open ShiftProof.xcodeproj  # Xcode 里选模拟器，⌘R
```

命令行构建：

```bash
xcodebuild -project ShiftProofApp/ShiftProof.xcodeproj \
  -scheme ShiftProof \
  -destination 'generic/platform=iOS Simulator' build
```

> 不需要 Apple 开发者账号，模拟器免费跑。真机调试用免费 Apple ID 也行（7 天签名到期重连即可）。

## 仓库结构

```
ShiftProofCore/            规则引擎（Swift Package，可独立测试）
  Sources/ShiftProofCore/
    Models.swift           Shift / PayPeriod / PayResult
    PayRules.swift         FLSA / 加州 / 纽约规则（数据驱动）
    PayCalculator.swift    计算主逻辑
  Tests/                   10 个用例
ShiftProofApp/             SwiftUI 壳子（XcodeGen 生成工程）
landing/                   验证落地页
docs/                      决策、验证计划、规则规格
assets/                    截图
```

## 下一步

1. 部署落地页 → 收邮箱（D1）
2. Reddit / Facebook 社群验证（D2–D7）
3. 邮箱 ≥ 50 → 才开始做真实数据录入界面（D8+）
