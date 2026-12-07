"""Package all static assets without Android's underscore-directory filtering."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image
from io import BytesIO
import sys, re
ROOT=Path(__file__).resolve().parents[2]
WEB=ROOT/"web"/"out"
APP=ROOT/"android-preview"/"app"/"src"/"main"
if len(sys.argv)>1 and sys.argv[1]=="verify":
    with ZipFile(ROOT/"dist"/"MechTruth-Mock-Preview.apk") as apk:
        with ZipFile(BytesIO(apk.read("assets/site.bundle"))) as site:
            expected={p.relative_to(WEB).as_posix():p for p in WEB.rglob("*") if p.is_file()}
            actual=set(site.namelist())
            assert actual==set(expected),f"Missing or extra assets: {set(expected)^actual}"
            for name,p in expected.items():
                assert site.read(name)==p.read_bytes(),name
            css=[x for x in actual if x.startswith("_next/") and x.endswith(".css")]
            js=[x for x in actual if x.startswith("_next/") and x.endswith(".js")]
            assert css and js, "Missing compiled CSS or JavaScript"
            for name in actual:
                if name.endswith(".html"):
                    for path in re.findall(r'(?:href|src)="(/_next/[^"?#]+)',site.read(name).decode()):
                        assert path.lstrip("/") in actual,(name,path)
            assert any("ic_mechtruth" in n for n in apk.namelist()),"Missing branded icon"
            print(f"APK contains every static file: {len(actual)} assets, {len(css)} CSS, {len(js)} JS.")
    sys.exit(0)
bundle=APP/"assets"/"site.bundle"
bundle.parent.mkdir(parents=True,exist_ok=True)
with ZipFile(bundle,"w",ZIP_DEFLATED) as z:
    for p in sorted(WEB.rglob("*")):
        if p.is_file(): z.write(p,p.relative_to(WEB).as_posix())
# Use the existing selected logo, not a new drawn mark. Crop the car/gear emblem above the text.
logo=Image.open(WEB/"brand"/"mechtruth.webp").convert("RGB")
w,h=logo.size
# Source is a tightly cropped approved lockup, with the wordmark beginning at ~64%.
symbol=logo.crop((round(w*.07),0,round(w*.93),round(h*.64)))
symbol.thumbnail((300,220),Image.Resampling.LANCZOS)
res=APP/"res"
for density,size in [("mdpi",48),("hdpi",72),("xhdpi",96),("xxhdpi",144),("xxxhdpi",192)]:
    target=res/("mipmap-"+density)
    target.mkdir(parents=True,exist_ok=True)
    tile=Image.new("RGB",(size,size),"white")
    crop=symbol.copy();crop.thumbnail((round(size*.88),round(size*.88)),Image.Resampling.LANCZOS)
    tile.paste(crop,((size-crop.width)//2,(size-crop.height)//2))
    tile.save(target/"ic_mechtruth.png")
target=res/"drawable-nodpi";target.mkdir(parents=True,exist_ok=True)
fg=Image.new("RGBA",(432,432),(0,0,0,0))
crop=symbol.convert("RGBA");crop.thumbnail((260,260),Image.Resampling.LANCZOS)
fg.paste(crop,((432-crop.width)//2,(432-crop.height)//2))
fg.save(target/"ic_mechtruth_foreground.png")
adaptive=res/"mipmap-anydpi-v26";adaptive.mkdir(parents=True,exist_ok=True)
(adaptive/"ic_mechtruth.xml").write_text('<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android"><background android:drawable="@android:color/white"/><foreground android:drawable="@drawable/ic_mechtruth_foreground"/></adaptive-icon>')
print("Bundled complete export and generated logo-derived launcher resources.")
