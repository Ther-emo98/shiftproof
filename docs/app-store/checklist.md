# 提交流程 checklist

> 目标：账号一下来，2 小时内能提交。每一步都别跳。

## 0. 前置（现在就能做，不花钱）

- [x] 代码完成、13 个测试全绿
- [x] 首次引导页
- [x] 图标（1024×1024，无 alpha）
- [x] 5 张 6.9 英寸截图（1320×2868）
- [x] 英文文案、关键词、审核备注
- [x] 隐私政策 HTML
- [ ] 买域名 `shiftproof.app`（约 $12/年）
- [ ] 把 `privacy-policy.html` 传上 GitHub Pages / Vercel，拿到可访问的 URL
- [ ] 一个支持邮箱（`hello@shiftproof.app` 转发到自己邮箱即可）

## 1. 账号下来之后（$99 付完、审核通过）

- [ ] App Store Connect → My Apps → **+ New App**
- [ ] Platform: iOS；Name: `ShiftProof: Shift Pay`；Language: English (U.S.)
- [ ] Bundle ID: `app.shiftproof.ios`（必须和 Xcode 里一致）
- [ ] SKU: `shiftproof-ios-001`

## 2. App Information

- [ ] Primary Category: **Business**
- [ ] Secondary: **Productivity**
- [ ] Content Rights: 不包含第三方内容 → 选 "No"
- [ ] Age Rating: 全选 No → **4+**

## 3. Pricing and Availability

- [ ] Price: **Free**
- [ ] Availability: 选 **United States / Canada / United Kingdom / Australia**
- [ ] **取消勾选 China mainland**（没有 App 备案号，上不了；也别试）

## 4. App Privacy

- [ ] "Do you or your third-party partners collect data from this app?" → **No**
- [ ] 提交后显示 **Data Not Collected**

> 这条是产品优势，别为了"以后可能加统计"而乱勾。现在就是零采集。

## 5. 版本信息

- [ ] 复制 `listing.md` 里的名称、副标题、描述、关键词、推广文本
- [ ] Support URL、Privacy Policy URL 填可访问地址
- [ ] Screenshots：按 01→05 顺序上传 6.9" 那套
- [ ] App Review Notes：复制 `listing.md` 里的那段

## 6. 上传构建

```bash
# Xcode 里：Product → Archive → Distribute App → App Store Connect
# 或命令行（需要先配好签名）：
xcodebuild -project ShiftProofApp/ShiftProof.xcodeproj \
  -scheme ShiftProof -destination 'generic/platform=iOS' archive
```

- [ ] Export Compliance: **不使用加密**（只用系统自带 TLS，选 "No"）
- [ ] 上传后在 App Store Connect → TestFlight 等 10–30 分钟处理完成

## 7. 提交审核

- [ ] 选择刚上传的 build
- [ ] 回答 "Is this app made for kids?" → No
- [ ] Submit for Review
- [ ] 审核通常 24–48 小时

## 常见拒审原因（提前避开）

| 风险 | 我们怎么规避 |
|---|---|
| 4.2 功能过于简单 | 有规则引擎、PDF 导出、多雇主，不是壳子 |
| 5.1.1 隐私说明不清 | 零采集，隐私政策明说 |
| 2.1 崩溃 | 已在模拟器逐屏验证 |
| 3.1.1 支付 | v1 无内购，不涉及 |
| 4.3 重复应用 | 与任何现有 App 无关联 |
| 2.3 元数据不实 | 描述只写已实现的功能，没写"AI"之类 |

## 上架之后的第一周

- [ ] 把 App Store 链接发到 Reddit / Facebook 群
- [ ] 看 App Store Connect 的 **Impressions → Product Page Views → Downloads** 漏斗
- [ ] 前 20 个用户主动发邮件问一句"你怎么找到我们的"——这比任何分析工具都准
