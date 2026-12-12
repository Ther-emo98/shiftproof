"""
生成 App Store 截图（1320x2868）。
输入：/tmp/promo-*.png（模拟器原始截图，iPhone 16 Pro Max）
输出：docs/app-store/screenshots/*.png
"""
from PIL import Image, ImageDraw, ImageFont
import os

W, H = 1320, 2868
BAND = 300
BG = (11, 15, 20)
GREEN = (61, 220, 132)
WHITE = (245, 249, 252)


def font(size):
    for path in ["/System/Library/Fonts/SFNS.ttf",
                 "/System/Library/Fonts/Supplemental/Arial Bold.ttf"]:
        try:
            return ImageFont.truetype(path, size)
        except Exception:
            continue
    return ImageFont.load_default()


def wrap(draw, text, fnt, max_width):
    words, lines, current = text.split(), [], ""
    for w in words:
        trial = (current + " " + w).strip()
        if draw.textlength(trial, font=fnt) <= max_width:
            current = trial
        else:
            if current:
                lines.append(current)
            current = w
    if current:
        lines.append(current)
    return lines


def caption_band(canvas, text):
    d = ImageDraw.Draw(canvas)
    f = font(64)
    lines = wrap(d, text, f, W - 144)
    y = (BAND - len(lines) * 78) // 2 + 4
    for line in lines:
        d.text((72, y), line, font=f, fill=WHITE)
        y += 78
    d.rounded_rectangle([72, BAND - 34, 72 + 66, BAND - 28], radius=3, fill=GREEN)


def app_shot(src, caption, out):
    shot = Image.open(src).convert("RGB")
    if shot.width != W:
        shot = shot.resize((W, int(shot.height * W / shot.width)))
    shot = shot.crop((0, 0, W, H - BAND))
    canvas = Image.new("RGB", (W, H), BG)
    canvas.paste(shot, (0, BAND))
    caption_band(canvas, caption)
    canvas.save(out, quality=95)
    print("wrote", out)


def pdf_shot(pdf_png, caption, out):
    page = Image.open(pdf_png).convert("RGBA")
    white = Image.new("RGBA", page.size, (255, 255, 255, 255))
    page = Image.alpha_composite(white, page).convert("RGB")
    page = page.resize((1020, int(page.height * 1020 / page.width)), Image.LANCZOS)
    ImageDraw.Draw(page).rectangle([0, 0, page.width - 1, page.height - 1],
                                   outline=(210, 214, 220), width=1)
    canvas = Image.new("RGB", (W, H), BG)
    x = (W - page.width) // 2
    y = BAND + (H - BAND - page.height) // 2
    canvas.paste(page, (x, y))
    caption_band(canvas, caption)
    canvas.save(out, quality=95)
    print("wrote", out)


if __name__ == "__main__":
    out_dir = os.path.join(os.path.dirname(__file__), "..", "docs", "app-store", "screenshots")
    os.makedirs(out_dir, exist_ok=True)
    app_shot("/tmp/promo-hero.png", "Overtime, calculated the way the law says.",
             f"{out_dir}/01-overtime.png")
    app_shot("/tmp/promo-ca.png", "California daily overtime and double time, built in.",
             f"{out_dir}/02-california.png")
    app_shot("/tmp/promo-multi.png", "Two jobs. Two separate overtime rules. One total.",
             f"{out_dir}/03-multi-employer.png")
    pdf_shot("/tmp/promo-statement.png", "A pay statement you can hand to HR.",
             f"{out_dir}/04-pdf.png")
    app_shot("/tmp/promo-onboarding.png", "Free. Offline. No account, no cloud.",
             f"{out_dir}/05-privacy.png")
