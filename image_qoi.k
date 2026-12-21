namespace image_qoi;

import std;
import .internal.image_qoi_core;

struct QoiDecodeResult {
    ok:          bool = false,
    rc:          i64  = 0,
    width:       i64  = 0,
    height:      i64  = 0,
    channels:    i64  = 0,
    pixel_count: i64  = 0,
    checksum:    i64  = 0,
}

inline fn qoi_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_qoif_header"; }
    if rc == 2 { return "invalid_dimensions_or_channels"; }
    if rc == 3 { return "missing_end_marker"; }
    if rc == 4 { return "pixel_count_mismatch"; }
    return "unknown_error";
}

inline fn encode_solid_fixture(width: i64, height: i64, channels: i64, r: u8, g: u8, b: u8, short_run: bool, valid_end: bool) -> u8[>..] {
    return image_qoi_core::encode_solid_qoi(width, height, channels, r, g, b, short_run, valid_end);
}

inline fn decode_qoi(data: const u8[:]) -> QoiDecodeResult {
    if data.len < 22 || data[0] != 113 || data[1] != 111 || data[2] != 105 || data[3] != 102 {
        return QoiDecodeResult { ok: false, rc: 1, .. };
    }
    let w = image_qoi_core::u32_be(data, 4);
    let h = image_qoi_core::u32_be(data, 8);
    let ch = data[12] as i64;
    let cs = data[13] as i64;
    if w <= 0 || h <= 0 || w > 4096 || h > 4096 || (ch != 3 && ch != 4) || (cs != 0 && cs != 1) {
        return QoiDecodeResult { ok: false, rc: 2, .. };
    }
    let end_off = data.len - 8;
    var end_ok = data[data.len - 1] == 1;
    for i in 0..7 {
        if data[end_off + i] != 0 { end_ok = false; }
    }
    if !end_ok {
        return QoiDecodeResult { ok: false, rc: 3, .. };
    }
    let total_pixels = w * h;
    var pos:            i64 = 14;
    var decoded_pixels: i64 = 0;
    var r:              i64 = 0;
    var g:              i64 = 0;
    var b:              i64 = 0;
    var a:              i64 = 255;
    var csum:           i64 = 0;

    while pos < end_off && decoded_pixels < total_pixels {
        let tag = data[pos] as i64;
        pos += 1;
        if tag == 254 {
            if pos + 3 > end_off { return QoiDecodeResult { ok: false, rc: 4, .. }; }
            r = data[pos] as i64;
            g = data[pos + 1] as i64;
            b = data[pos + 2] as i64;
            pos += 3;
            decoded_pixels += 1;
            csum += r + g + b + a;
        } else if tag == 255 {
            if pos + 4 > end_off { return QoiDecodeResult { ok: false, rc: 4, .. }; }
            r = data[pos] as i64;
            g = data[pos + 1] as i64;
            b = data[pos + 2] as i64;
            a = data[pos + 3] as i64;
            pos += 4;
            decoded_pixels += 1;
            csum += r + g + b + a;
        } else if tag >= 192 {
            let run = (tag - 192) + 1;
            decoded_pixels += run;
            csum += run * (r + g + b + a);
        } else {
            decoded_pixels += 1;
            csum += r + g + b + a;
        }
    }

    if decoded_pixels != total_pixels {
        return QoiDecodeResult { ok: false, rc: 4, .. };
    }
    return QoiDecodeResult {
        ok:          true,
        rc:          0,
        width:       w,
        height:      h,
        channels:    ch,
        pixel_count: decoded_pixels,
        checksum:    csum,
    };
}
