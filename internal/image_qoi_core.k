namespace image_qoi_core;

import std;

inline fn u32_be(b: const u8[:], off: i64) -> i64 {
    let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
}

inline fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v >> 24) & 255) as u8);
    out.push(((v >> 16) & 255) as u8);
    out.push(((v >> 8) & 255) as u8);
    out.push((v & 255) as u8);
}

inline fn encode_solid_qoi(width: i64, height: i64, channels: i64, r: u8, g: u8, b: u8, short_run: bool, valid_end: bool) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("qoif");
    push_u32_be(out, width);
    push_u32_be(out, height);
    out.push((channels & 255) as u8);
    out.push(0);
    let total = width * height;
    if total > 0 {
        out.push(254);
        out.push(r);
        out.push(g);
        out.push(b);
        var rem = total - 1;
        if short_run && rem > 0 {
            rem -= 1;
        }
        while rem > 0 {
            let step = if rem > 62 { 62 } else { rem };
            out.push((192 + step - 1) as u8);
            rem -= step;
        }
    }
    for _ in 0..7 { out.push(0); }
    out.push(if valid_end { 1 } else { 0 });
    return out;
}
