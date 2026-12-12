# 加班薪资规则规格（产品的护城河）

> 这个文件是 ShiftProof 真正的差异点。记工时谁都会做，**算对钱**才是门槛。
> 所有规则最终写进 `RulesEngine`，每条都要有对应 XCTest 用例。

## 1. 数据模型

```swift
struct Shift {
    let id: UUID
    let employerId: UUID
    let start: Date
    let end: Date
    let unpaidBreakMinutes: Int   // 用餐休息，≥30 分钟不计薪
    let baseRate: Decimal         // 时薪
    let tips: Decimal             // 小费（单独记账，不并入 regular rate）
    let differential: Decimal     // 夜班/班次津贴（计入 regular rate）
}

struct PayPeriod { let start: Date; let end: Date; let shifts: [Shift]; let bonus: Decimal }

struct PayResult {
    let regularHours: Decimal
    let otHours: Decimal
    let doubleHours: Decimal
    let regularPay: Decimal
    let otPay: Decimal
    let doublePay: Decimal
    let tips: Decimal
    let total: Decimal
    let notes: [String]     // 例如 "Day 7 premium applied", "Regular rate includes $100 bonus"
}
```

## 2. 美国联邦（FLSA）

- **周加班线**：一个 workweek（固定 168 小时区间）内 > 40 小时，超出部分 × 1.5
- **无日加班**（联邦层面）
- **Regular rate 不是时薪**：
  ```
  regularRate = (所有 straight-time 收入 + 非酌情奖金 + 班次津贴) / 总工时
  otPremium  = 加班工时 × regularRate × 0.5
  总薪 = straight-time 收入 + otPremium
  ```
- **休息**：< 20 分钟的短休计入工时；≥ 30 分钟的用餐不计薪（前提是完全脱离工作）
- **小费**：联邦 tip credit 复杂，MVP 阶段**只记录小费金额，不参与 OT 计算**，并在结果页注明"小费未纳入加班基数，部分州需纳入"

## 3. 加州（Cal. Labor Code §510）

| 场景 | 倍率 |
|---|---|
| 单日 > 8h 且 ≤ 12h | 1.5× |
| 单日 > 12h | 2× |
| 周 > 40h | 1.5× |
| 连续工作第 7 天，前 8h | 1.5× |
| 连续工作第 7 天，超 8h | 2× |

规则：**日加班与周加班不重复计算**（已按日计过 OT 的小时，不再计入周 OT 的 40 小时基数）。

## 4. 纽约

- 周 > 40h × 1.5，**无日加班**
- 餐饮/酒店业 **Spread of Hours**：当日首尾跨度 > 10 小时，额外补 1 小时最低工资
- 最低工资按当年州/市标准校验（NYC / 长岛 / 上州不同）

## 5. 英国（二期）

- **无强制加班倍率**，按合同
- 做的是另一件事：**最低工资合规校验**（NMW/NLW 按年龄段）
- 年假 5.6 周法定

## 6. 澳洲（二期）

- 按 Modern Award 的 penalty rate（零售/餐饮/医疗各不相同）
- 周末 1.25–1.5×，公共假日 2–2.5×，casual 另有 25% loading
- **规则必须做成 JSON 数据文件**，每年 7 月 1 日 Award 调整时更新，不要硬编码在代码里

## 7. 测试用例（直接转成 XCTest）

| # | 场景 | 输入 | 期望输出 |
|---|---|---|---|
| 1 | 联邦标准 | 45h @ $20 | 40×20 + 5×30 = **$950.00** |
| 2 | 含奖金 | 45h @ $20 + $100 非酌情奖金 | regularRate = 1000/45 = 22.2222；OT premium = 5×11.1111 = 55.56；合计 **$1,055.56** |
| 3 | 加州日加班 | 4 天 × 10h @ $20 | 32×20 + 8×30 = **$880.00** |
| 4 | 加州双倍 | 1 天 × 13h @ $20 | 8×20 + 4×30 + 1×40 = **$320.00** |
| 5 | 加州第 7 天 | 连续 7 天，第 7 天 8h @ $20 | 8×30 = **$240.00**（且不再重复计入周 40h） |
| 6 | 纽约无日加班 | 5 天 × 10h @ $20 | 40×20 + 10×30 = **$1,100.00** |
| 7 | 用餐扣除 | 8h 班次 - 30min 用餐 @ $20 | 7.5×20 = **$150.00** |
| 8 | 短休计入 | 8h 班次 + 2 次 10min 短休 @ $20 | **$160.00** |

> 用例 2 是最能打动用户的：**大多数人不知道奖金会推高加班费率**。把这个做成 App 里的"啊哈时刻"。

## 8. 结果页要回答的三个问题

1. 你应该拿多少（逐日明细）
2. 你实际拿了多少（用户输入）
3. **差在哪**（按"日加班未算 / 第 7 天未算 / 用餐被多扣 / 奖金未计入基数"分类，给出一句话解释）

第 3 点是付费点，也是分享点——用户会截图发到群里。
