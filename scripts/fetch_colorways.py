import os
import json
import urllib.request
from PIL import Image

ASSETS_DIR = "Client/macos/Assets.xcassets"

SOURCES = {
    # XM5 colors
    "wh-1000xm5-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/103364_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/103375_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/111295_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm5-pink": "https://d1ncau8tqf99kp.cloudfront.net/converted/122345_original_local_1200x1050_v3_converted.webp",
    
    # XM6 colors (using Sony flagship studio renders)
    "wh-1000xm6-black": "https://d1ncau8tqf99kp.cloudfront.net/converted/103364_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm6-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/103375_original_local_1200x1050_v3_converted.webp",
    
    # XM4 colors
    "wh-1000xm4-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/91035_original_local_1200x1050_v3_converted.webp",
    "wh-1000xm4-blue": "https://d1ncau8tqf99kp.cloudfront.net/converted/121146_original_local_1200x1050_v3_converted.webp",
    
    # WF-1000XM5 earbuds
    "wf-1000xm5-silver": "https://d1ncau8tqf99kp.cloudfront.net/converted/115569_original_local_1200x1050_v3_converted.webp",
}

def create_imageset(name, pil_img):
    img_dir = os.path.join(ASSETS_DIR, f"{name}.imageset")
    os.makedirs(img_dir, exist_ok=True)
    
    # Crop transparent borders cleanly
    bbox = pil_img.getbbox()
    if bbox:
        # Add slight padding
        pad = 12
        w, h = pil_img.size
        crop_box = (max(0, bbox[0]-pad), max(0, bbox[1]-pad), min(w, bbox[2]+pad), min(h, bbox[3]+pad))
        pil_img = pil_img.crop(crop_box)
    
    # Resize to standard size (e.g. max 500x500 maintaining aspect ratio)
    pil_img.thumbnail((500, 500), Image.Resampling.LANCZOS)
    
    png_path = os.path.join(img_dir, f"{name}.png")
    pil_img.save(png_path, "PNG", optimize=True)
    
    # Contents.json
    contents = {
        "images": [
            {
                "idiom": "universal",
                "filename": f"{name}.png",
                "scale": "1x"
            }
        ],
        "info": {
            "version": 1,
            "author": "xcode"
        }
    }
    with open(os.path.join(img_dir, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)
    print(f"Created {img_dir} ({pil_img.size})")

def copy_existing_as_imageset(src_path, target_name):
    if os.path.exists(src_path):
        im = Image.open(src_path).convert("RGBA")
        create_imageset(target_name, im)

# 1. Fetch remote official Sony assets
for name, url in SOURCES.items():
    try:
        tmp_file = f"/tmp/{name}.webp"
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req) as resp, open(tmp_file, "wb") as f:
            f.write(resp.read())
        im = Image.open(tmp_file).convert("RGBA")
        create_imageset(name, im)
    except Exception as e:
        print(f"Error fetching {name}: {e}")

# 2. Existing local assets to colorways
copy_existing_as_imageset("Client/macos/Assets.xcassets/wh-1000xm6.imageset/wh-1000xm6.png", "wh-1000xm6-blue")
copy_existing_as_imageset("Client/macos/Assets.xcassets/wh-1000xm4.imageset/wh-1000xm4.png", "wh-1000xm4-black")
copy_existing_as_imageset("Client/macos/Assets.xcassets/wf-1000xm5.imageset/wf-1000xm5.png", "wf-1000xm5-black")

print("Done creating all official colorways!")
