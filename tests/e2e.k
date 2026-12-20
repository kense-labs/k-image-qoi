import std;
import image_qoi from "..";

fn main() {
    let raw = image_qoi::encode_solid_fixture(4, 3, 3, 10, 20, 30, false, true);
    let r = image_qoi::decode_qoi(raw[..]);
    assert(r.ok && r.rc == 0 && r.pixel_count == 12 && r.checksum == 12 * (10 + 20 + 30 + 255));

    let bad = image_qoi::encode_solid_fixture(4, 3, 3, 10, 20, 30, true, true);
    let e = image_qoi::decode_qoi(bad[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_qoi::qoi_diagnostic(e.rc) == "pixel_count_mismatch");

    let rgba = image_qoi::encode_solid_fixture(2, 2, 4, 1, 2, 3, false, true);
    let r2 = image_qoi::decode_qoi(rgba[..]);
    assert(r2.ok && r2.channels == 4 && r2.pixel_count == 4);
    print("E2E OK");
}
