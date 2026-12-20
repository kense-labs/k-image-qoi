namespace image_qoi_core;

import std;

fn u32_be(b: const u8[:], off: i64) -> i64 {
    return (b[off] as i64) * 16777216 + (b[off + 1] as i64) * 65536 + (b[off + 2] as i64) * 256 + (b[off + 3] as i64);
}

fn push_u32_be(out: u8[>..]&, v: i64) {
    out.push(((v / 16777216) % 256) as u8);
    out.push(((v / 65536) % 256) as u8);
    out.push(((v / 256) % 256) as u8);
    out.push((v % 256) as u8);
}

fn encode_solid_qoi(width: i64, height: i64, channels: i64, r: u8, g: u8, b: u8, short_run: bool, valid_end: bool) -> u8[>..] {
    var out: u8[>..] = [];
    out.append("qoif");
    push_u32_be(out, width);
    push_u32_be(out, height);
    out.push((channels % 256) as u8);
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
