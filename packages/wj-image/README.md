# wj-image

General-purpose image decoding from byte slices. No file system access: pass bytes in, get pixels out. BMP is the only format so far.

- Decodes 24-bit uncompressed BMP (`BI_RGB`) with a `BITMAPINFOHEADER` or larger info header, stored bottom-up or top-down.
- Output is 8-bit sRGB, three bytes per pixel, row-major, top row first.
- Encodes an `Image` to a bottom-up 24-bit BMP; the output is deterministic.
- Width and height are limited to `MAX_DIMENSION` (16384) and the pixels to `MAX_PIXEL_BYTES` (256 MiB).
- Bad input returns a named error string; nothing panics.

## API

```windjammer
pub struct Image { pub width: int, pub height: int, pub rgb: Vec<u8> }

pub fn decode(bytes: Vec<u8>) -> Result<Image, string>
pub fn decode_bmp(bytes: Vec<u8>) -> Result<Image, string>
pub fn encode_bmp24(img: Image) -> Result<Vec<u8>, string>
```

- `decode` picks the format from the leading bytes (`BM` is BMP).

## Errors

| Error | Meaning |
|---|---|
| `unrecognized image format` | `decode` found no known signature |
| `not a BMP file` | `decode_bmp` found no `BM` signature |
| `truncated BMP file header` | shorter than the 14-byte file header |
| `truncated BMP info header` | the info header extends past the end of the input |
| `unsupported BMP header size` | info header shorter than 40 bytes |
| `zero width`, `negative width`, `zero height`, `negative height` | unusable dimensions (a BMP may store a negative height, meaning top-down) |
| `unsupported plane count` | the planes field is not 1 |
| `unsupported bit depth` | not 24 bits per pixel |
| `unsupported compression` | not `BI_RGB` |
| `image dimension too large` | width or height above `MAX_DIMENSION` |
| `image pixel data too large` | decoded pixels above `MAX_PIXEL_BYTES` |
| `pixel offset out of range` | the pixel offset points into the headers or past the end |
| `truncated BMP pixel data` | the rows, including their padding, do not fit in the input |
| `pixel buffer does not match dimensions` | `encode_bmp24`: `rgb` is not `width * height * 3` bytes |

## Test

```bash
wj test --interpret
```
