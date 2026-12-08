# macOS Vision OCR (Swift)

Small, fast command-line OCR tools written in **Swift** on Apple's **Vision** framework. I built them to read prices and labels off thousands of chart screenshots and video frames for my trading-video research pipeline, without installing Tesseract.

| File | What it does |
|---|---|
| `vision_ocr.swift` | Batch OCR at the accurate recognition level: reads a list of image paths and writes one JSON file per image with each recognized text line and its bounding box |
| `vision_batch.swift` | Same, with the recognition level switchable to fast by setting `OCR_FAST=1`, for large batches of video frames |
| `vision_ocr_fast.swift` | Always uses the fast recognition level for quick passes |

**Usage**

```bash
swift vision_ocr.swift inputs.txt output_dir
```

`inputs.txt` holds one image path per line. Requires macOS with Xcode command-line tools.


## About

Built by Jitheandra Subramaniam with AI coding agents, directed and reviewed by me. Part of my portfolio: [github.com/Jitheandra98](https://github.com/Jitheandra98).

© 2026 Jitheandra Subramaniam. All rights reserved. This code is shared for viewing; no license to copy, modify or redistribute it is granted.
