.PHONY: test build run screenshots deploy clean

# 跑规则引擎测试
test:
	cd ShiftProofCore && swift test

# 构建 App（模拟器）
build:
	cd ShiftProofApp && xcodegen generate && \
	xcodebuild -project ShiftProof.xcodeproj -scheme ShiftProof \
	  -destination 'generic/platform=iOS Simulator' build

# 在 Xcode 里打开
run:
	cd ShiftProofApp && xcodegen generate && open ShiftProof.xcodeproj

# 重新合成 App Store 截图（需要先把模拟器截图放到 /tmp/promo-*.png）
screenshots:
	python3 scripts/make_screenshots.py

# 发布落地页到 GitHub Pages
deploy:
	./scripts/deploy.sh

clean:
	rm -rf ShiftProofCore/.build
