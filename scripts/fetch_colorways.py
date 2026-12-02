from collections import deque
import json
import os
import urllib.request
from PIL import Image

ASSETS_DIR = "Client/macos/Assets.xcassets"

# Official Sony stock studio renders verified directly on electronics.sony.com,
# sony.co.uk (Scene7 png-alpha), and sony.jp (official white-backdrop studio shots).
SOURCES = {
    # --- WH-1000XM6 ---
    "wh-1000xm6-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/152005_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/128962_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/128978_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/152001_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-sandstone": "https://d1ncau8tqf99kp.cloudfront.net/converted/153731_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-olive-gray": "https://d1ncau8tqf99kp.cloudfront.net/converted/156314_original_local_1200x1050_v3_converted.webp",

    # --- WH-1000XM5 ---
    "wh-1000xm5-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/103364_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/103375_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/111295_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/122345_original_local_1200x1050_v3_converted.webp",

    # --- WH-1000XM4 ---
    "wh-1000xm4-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/74739_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm4-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/74748_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm4-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/106682_original_local_1200x1050_v3_converted.webp",

    # --- WH-1000XM4C (M4 2nd Gen) ---
    "wh-1000xm4c-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/157771_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm4c-lavender": "https://d1ncau8tqf99kp.cloudfront.net/converted/157786_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm4c-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/158936_original_local_1200x1050_v3_converted.webp",

    # --- WH-1000XM3 ---
    "wh-1000xm3-silver": "https://www.sony.jp/products/picture/WH-1000XM3_S_01.jpg",

    # --- WH-1000XM2 ---
    "wh-1000xm2-gold": "https://www.sony.jp/products/picture/WH-1000XM2_N.jpg",

    # --- WH-CH730N ---
    "wh-ch730n-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/157899_original_local_1200x1050_v3_converted.webp",
    "wh-ch730n-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/157912_original_local_1200x1050_v3_converted.webp",
    "wh-ch730n-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/157951_original_local_1200x1050_v3_converted.webp",
    "wh-ch730n-beige": "https://d1ncau8tqf99kp.cloudfront.net/converted/157925_original_local_1200x1050_v3_converted.webp",
    "wh-ch730n-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/157938_original_local_1200x1050_v3_converted.webp",

    # --- WH-CH720N ---
    "wh-ch720n-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/110696_original_local_1200x1050_v3_converted.webp",
    "wh-ch720n-blue": "https://sony.scene7.com/is/image/sonyglobalsolutions/wh-ch720_Primary_image_blue?$primaryshotPreset$&fmt=png-alpha",
    "wh-ch720n-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/110671_original_local_1200x1050_v3_converted.webp",
    "wh-ch720n-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/124375_original_local_1200x1050_v3_converted.webp",

    # --- WH-CH530 ---
    "wh-ch530-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/157816_original_local_1200x1050_v3_converted.webp",
    "wh-ch530-cobalt": "https://d1ncau8tqf99kp.cloudfront.net/converted/157830_original_local_1200x1050_v3_converted.webp",
    "wh-ch530-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/157883_original_local_1200x1050_v3_converted.webp",
    "wh-ch530-coral": "https://d1ncau8tqf99kp.cloudfront.net/converted/157843_original_local_1200x1050_v3_converted.webp",
    "wh-ch530-mint": "https://d1ncau8tqf99kp.cloudfront.net/converted/157856_original_local_1200x1050_v3_converted.webp",
    "wh-ch530-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/157870_original_local_1200x1050_v3_converted.webp",

    # --- WH-CH520 ---
    "wh-ch520-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/110590_original_local_1200x1050_v3_converted.webp",
    "wh-ch520-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/110596_original_local_1200x1050_v3_converted.webp",
    "wh-ch520-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/110602_original_local_1200x1050_v3_converted.webp",
    "wh-ch520-cappuccino": "https://d1ncau8tqf99kp.cloudfront.net/converted/122195_original_local_1200x1050_v3_converted.webp",
    "wh-ch520-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/124388_original_local_1200x1050_v3_converted.webp",
    "wh-ch520-yellow": "https://d1ncau8tqf99kp.cloudfront.net/converted/124407_original_local_1200x1050_v3_converted.webp",

    # --- WH-ULT900N (ULT WEAR) ---
    "wh-ult900n-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/119266_original_local_1200x1050_v3_converted.webp",
    "wh-ult900n-forest-gray": "https://d1ncau8tqf99kp.cloudfront.net/converted/119308_original_local_1200x1050_v3_converted.webp",
    "wh-ult900n-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/119302_original_local_1200x1050_v3_converted.webp",

    # --- WH-XB910N ---
    "wh-xb910n-blue": "https://www.sony.jp/products/picture/WH-XB910N_L_01.jpg",

    # --- WH-XB900N ---
    "wh-xb900n-blue": "https://www.sony.jp/products/picture/WH-XB900N_BL_01.jpg",

    # --- MDR-XB950BT ---
    "mdr-xb950bt-gray": "https://www.sony.jp/products/picture/MDR-XB950BT_H.jpg",

    # --- WF-1000XM6 ---
    "wf-1000xm6-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/151997_original_local_1200x1050_v3_converted.webp",
    "wf-1000xm6-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/151994_original_local_1200x1050_v3_converted.webp",

    # --- WF-1000XM5 ---
    "wf-1000xm5-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/115577_original_local_1200x1050_v3_converted.webp",
    "wf-1000xm5-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/115569_original_local_1200x1050_v3_converted.webp",
    "wf-1000xm5-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/122327_original_local_1200x1050_v3_converted.webp",

    # --- WF-1000XM4 ---
    "wf-1000xm4-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/91791_original_local_1200x1050_v3_converted.webp",
    "wf-1000xm4-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/84668_original_local_1200x1050_v3_converted.webp",

    # --- LinkBuds S (WF-LS900N) ---
    "linkbuds-s-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/103642_original_local_1200x1050_v3_converted.webp",
    "linkbuds-s-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/103632_original_local_1200x1050_v3_converted.webp",
    "linkbuds-s-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/108046_original_local_1200x1050_v3_converted.webp",
    "linkbuds-s-ecru": "https://www.sony.jp/products/picture/LinkBudsS_C_01.jpg",

    # --- LinkBuds (WF-L900) ---
    "linkbuds-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/101276_original_local_1200x1050_v3_converted.webp",
    "linkbuds-gray": "https://d1ncau8tqf99kp.cloudfront.net/converted/101465_original_local_1200x1050_v3_converted.webp",

    # --- LinkBuds Open (WF-L910) ---
    "linkbuds-open-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/122426_original_local_1200x1050_v3_converted.webp",
    "linkbuds-open-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/122441_original_local_1200x1050_v3_converted.webp",

    # --- LinkBuds Fit (WF-LS910N) ---
    "linkbuds-fit-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/122566_original_local_1200x1050_v3_converted.webp",
    "linkbuds-fit-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/122590_original_local_1200x1050_v3_converted.webp",
    "linkbuds-fit-green": "https://d1ncau8tqf99kp.cloudfront.net/converted/122578_original_local_1200x1050_v3_converted.webp",
    "linkbuds-fit-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/129588_original_local_1200x1050_v3_converted.webp",

    # --- LinkBuds Clip (WF-LC900) ---
    "linkbuds-clip-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/151080_original_local_1200x1050_v3_converted.webp",
    "linkbuds-clip-green": "https://d1ncau8tqf99kp.cloudfront.net/converted/151050_original_local_1200x1050_v3_converted.webp",
    "linkbuds-clip-greige": "https://d1ncau8tqf99kp.cloudfront.net/converted/151044_original_local_1200x1050_v3_converted.webp",
    "linkbuds-clip-lavender": "https://d1ncau8tqf99kp.cloudfront.net/converted/151057_original_local_1200x1050_v3_converted.webp",

    # --- WF-C710N ---
    "wf-c710n-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/125216_original_local_1200x1050_v3_converted.webp",
    "wf-c710n-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/125231_original_local_1200x1050_v3_converted.webp",
    "wf-c710n-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/125226_original_local_1200x1050_v3_converted.webp",
    "wf-c710n-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/125221_original_local_1200x1050_v3_converted.webp",

    # --- WF-C700N ---
    "wf-c700n-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/111226_original_local_1200x1050_v3_converted.webp",
    "wf-c700n-white": "https://d1ncau8tqf99kp.cloudfront.net/converted/111283_original_local_1200x1050_v3_converted.webp",
    "wf-c700n-lavender": "https://d1ncau8tqf99kp.cloudfront.net/converted/111258_original_local_1200x1050_v3_converted.webp",
    "wf-c700n-sage-green": "https://sony.scene7.com/is/image/sonyglobalsolutions/WF-C700N_Primary_1200x1200_sage-green?$primaryshotPreset$&fmt=png-alpha",
}

# Existing clean transparent black cutouts from Client/resources/devices
LOCAL_BLACK_SOURCES = {
    "wh-1000xm3-black": "Client/resources/devices/wh-1000xm3.png",
    "wh-1000xm2-black": "Client/resources/devices/wh-1000xm2.png",
    "wh-xb910n-black": "Client/resources/devices/wh-xb910n.png",
    "wh-xb900n-black": "Client/resources/devices/wh-xb900n.png",
    "mdr-xb950bt-black": "Client/resources/devices/mdr-xb950bt.png",
}


def strip_white_background(pil_img, white_min=245, chroma_max=14):
    """Flood-fills opaque near-white background connected to image borders."""
    im = pil_img.convert("RGBA")
    w, h = im.size
    px = im.load()

    # Skip if image already has transparent borders
    corners = [px[0, 0][3], px[w - 1, 0][3], px[0, h - 1][3], px[w - 1, h - 1][3]]
    if any(a < 250 for a in corners):
        return im

    def is_bg(r, g, b, a):
        if a < 250:
            return True
        mn = min(r, g, b)
        mx = max(r, g, b)
        return mn >= white_min and (mx - mn) <= chroma_max

    visited = [[False] * w for _ in range(h)]
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            r, g, b, a = px[x, y]
            if is_bg(r, g, b, a):
                visited[y][x] = True
                q.append((x, y))
    for y in range(1, h - 1):
        for x in (0, w - 1):
            r, g, b, a = px[x, y]
            if is_bg(r, g, b, a):
                visited[y][x] = True
                q.append((x, y))

    while q:
        x, y = q.popleft()
        px[x, y] = (255, 255, 255, 0)
        for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                r, g, b, a = px[nx, ny]
                if is_bg(r, g, b, a):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    # Soften 1px fringe bordering cleared background so dark edges don't show a bright rim
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            touches_bg = (
                px[x - 1, y][3] == 0
                or px[x + 1, y][3] == 0
                or px[x, y - 1][3] == 0
                or px[x, y + 1][3] == 0
            )
            if touches_bg and min(r, g, b) >= 205 and (max(r, g, b) - min(r, g, b)) <= 24:
                lum = (r + g + b) / 3.0
                new_a = max(0, min(255, int(255 * (250.0 - lum) / 45.0)))
                px[x, y] = (r, g, b, min(a, new_a))

    return im


def create_imageset(name, pil_img):
    img_dir = os.path.join(ASSETS_DIR, f"{name}.imageset")
    os.makedirs(img_dir, exist_ok=True)

    pil_img = strip_white_background(pil_img)

    # Crop transparent borders cleanly
    bbox = pil_img.getbbox()
    if bbox:
        pad = 12
        w, h = pil_img.size
        crop_box = (
            max(0, bbox[0] - pad),
            max(0, bbox[1] - pad),
            min(w, bbox[2] + pad),
            min(h, bbox[3] + pad),
        )
        pil_img = pil_img.crop(crop_box)

    pil_img.thumbnail((500, 500), Image.Resampling.LANCZOS)

    png_path = os.path.join(img_dir, f"{name}.png")
    pil_img.save(png_path, "PNG", optimize=True)

    contents = {
        "images": [
            {
                "idiom": "universal",
                "filename": f"{name}.png",
                "scale": "1x",
            }
        ],
        "info": {
            "version": 1,
            "author": "xcode",
        },
    }
    with open(os.path.join(img_dir, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
    print(f"Created {img_dir} ({pil_img.size})")


def main():
    for name, url in SOURCES.items():
        try:
            ext = ".jpg" if url.lower().endswith(".jpg") else ".img"
            tmp_file = f"/tmp/{name}{ext}"
            req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(req, timeout=30) as resp, open(tmp_file, "wb") as f:
                f.write(resp.read())
            im = Image.open(tmp_file).convert("RGBA")
            create_imageset(name, im)
        except Exception as e:
            print(f"ERROR fetching {name} ({url}): {e}")

    for name, src_path in LOCAL_BLACK_SOURCES.items():
        if os.path.exists(src_path):
            im = Image.open(src_path).convert("RGBA")
            create_imageset(name, im)
        else:
            print(f"WARNING missing local asset {src_path}")

    print("Done creating all official colorways!")


if __name__ == "__main__":
    main()
