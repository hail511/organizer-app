import json, os
from PIL import Image, ImageDraw

S = 1024
img = Image.new("RGB", (S, S), (13, 60, 110))
d = ImageDraw.Draw(img)
# gradient
for y in range(S):
    t = y / S
    d.line([(0, y), (S, y)], fill=(int(13 + 20 * t), int(60 + 60 * t), int(110 + 80 * t)))
# calendar card
d.rounded_rectangle([212, 240, 812, 844], 90, fill=(255, 255, 255))
d.rounded_rectangle([212, 240, 812, 430], 90, fill=(255, 140, 40))
d.rectangle([212, 360, 812, 430], fill=(255, 140, 40))
for x in (330, 694):
    d.rounded_rectangle([x - 26, 170, x + 26, 320], 26, fill=(230, 235, 245))
# checkmark
d.line([(360, 620), (470, 730), (680, 500)], fill=(20, 160, 90), width=64, joint="curve")
for p in [(360, 620), (470, 730), (680, 500)]:
    d.ellipse([p[0] - 32, p[1] - 32, p[0] + 32, p[1] + 32], fill=(20, 160, 90))

base = "OrganizerApp/Assets.xcassets/AppIcon.appiconset"
os.makedirs(base, exist_ok=True)
sizes = [(20, 2), (20, 3), (29, 2), (29, 3), (40, 2), (40, 3),
         (60, 2), (60, 3), (76, 1), (76, 2), (83.5, 2), (1024, 1)]
images = []
for pt, scale in sizes:
    px = int(pt * scale)
    name = f"icon-{pt:g}@{scale}x.png"
    img.resize((px, px), Image.LANCZOS).save(os.path.join(base, name))
    idiom = "ipad" if pt in (76, 83.5) else ("ios-marketing" if pt == 1024 else "iphone")
    images.append({"filename": name, "idiom": idiom,
                   "scale": f"{scale}x", "size": f"{pt:g}x{pt:g}"})
with open(os.path.join(base, "Contents.json"), "w") as f:
    json.dump({"images": images, "info": {"author": "xcode", "version": 1}}, f, indent=2)
with open("OrganizerApp/Assets.xcassets/Contents.json", "w") as f:
    json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)
print("icon set done")
