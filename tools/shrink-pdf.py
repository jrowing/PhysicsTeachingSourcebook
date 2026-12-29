#!/usr/bin/env python3
"""Make a smaller copy of the book's PDF: pictures stored above 330 dpi come down to 300 dpi.

    python3 tools/shrink-pdf.py big.pdf small.pdf

Text and TikZ drawings aren't touched, and neither are the picture files in images/.
Needs PyMuPDF and Pillow (pip install pymupdf pillow).
"""
# Don't swap this for PyMuPDF's own rewrite_images(): it garbles some greyscale pictures.
import io, os, sys, zlib
import pymupdf
from PIL import Image

LIMIT, TARGET, QUALITY = 330, 300, 88

src, dst = sys.argv[1:3]
if os.path.abspath(src) == os.path.abspath(dst):
    sys.exit("Give the smaller copy a different name")
doc = pymupdf.open(src)

# lowest dpi each picture is printed at, in case it's used more than once
dpi = {}
for page in doc:
    for i in page.get_image_info(xrefs=True):
        a, b, c, d = i["transform"][:4]
        w, h = (a * a + b * b) ** 0.5, (c * c + d * d) ** 0.5
        if i["xref"] and w and h:
            r = min(i["width"] / w, i["height"] / h) * 72
            dpi[i["xref"]] = min(r, dpi.get(i["xref"], r))

done = 0
for x, r in dpi.items():
    if r <= LIMIT or doc.xref_get_key(x, "ImageMask")[1] == "true":
        continue
    if doc.xref_get_key(x, "Mask")[0] != "null" or doc.xref_get_key(x, "Decode")[0] != "null":
        continue
    pix = pymupdf.Pixmap(doc, x)
    if pix.alpha:
        pix = pymupdf.Pixmap(pix, 0)
    if pix.colorspace is None:
        continue
    # keep the picture's own colour profile, or its brightness can shift
    kind, space = doc.xref_get_key(x, "ColorSpace")
    text = doc.xref_object(int(space.split()[0])) if kind == "xref" else space
    keep = "/Indexed" not in text and pix.colorspace.n in (1, 3)
    if pix.colorspace.n not in (1, 3):
        pix = pymupdf.Pixmap(pymupdf.csRGB, pix)
    mode = "L" if pix.n == 1 else "RGB"
    im = Image.frombytes(mode, (pix.width, pix.height), pix.samples, "raw", mode, pix.stride)
    im = im.resize((max(1, round(im.width * TARGET / r)), max(1, round(im.height * TARGET / r))), Image.LANCZOS)
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=QUALITY, optimize=True, subsampling=0)
    jpg, flat = buf.getvalue(), zlib.compress(im.tobytes(), 9)
    lossless = len(flat) < 1.5 * len(jpg)      # line drawings stay crisp
    data = flat if lossless else jpg
    if len(data) >= len(doc.xref_stream_raw(x)):
        continue
    doc.update_stream(x, data, compress=False)
    for k, v in (("Width", im.width), ("Height", im.height), ("BitsPerComponent", 8),
                 ("ColorSpace", space if keep else "/DeviceGray" if mode == "L" else "/DeviceRGB"),
                 ("Filter", "/FlateDecode" if lossless else "/DCTDecode"), ("DecodeParms", "null")):
        doc.xref_set_key(x, k, str(v))
    done += 1

doc.save(dst, garbage=3, deflate=True, use_objstms=1)
print(f"{done} pictures, {os.path.getsize(src)/1e6:.1f} MB -> {os.path.getsize(dst)/1e6:.1f} MB")
