import std;
import image_qoi from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let chs: i64[2] = [3, 5];
    for wi in 0..2 {
        for ci in 0..2 {
            for sr in 0..2 {
                for ve in 0..2 {
                    let w: i64 = if wi == 0 { 0 } else { 4 };
                    let h: i64 = 3;
                    let ch = chs[ci];
                    let buf = image_qoi::encode_solid_fixture(w, h, ch, 5, 10, 15, sr == 1, ve == 1);
                    let res = image_qoi::decode_qoi(buf[..]);
                    let exp = (w > 0) && (ch == 3 || ch == 4) && (sr == 0) && (ve == 1);
                    let post = if exp {
                        res.rc == 0 && res.pixel_count == w * h && res.checksum == w * h * 285
                    } else {
                        res.rc > 0 && res.pixel_count == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
