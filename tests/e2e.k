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
    assert(image_qoi::qoi_diagnostic(0) == "ok");
    assert(image_qoi::qoi_diagnostic(1) == "invalid_qoif_header");
    assert(image_qoi::qoi_diagnostic(2) == "invalid_dimensions_or_channels");
    assert(image_qoi::qoi_diagnostic(3) == "missing_end_marker");
    assert(image_qoi::qoi_diagnostic(4) == "pixel_count_mismatch");
    assert(image_qoi::qoi_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_qoi::decode_qoi("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_z = image_qoi::encode_solid_fixture(0, 2, 3, 1, 2, 3, false, true);
    let cov_e2 = image_qoi::decode_qoi(cov_z[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    let cov_ne = image_qoi::encode_solid_fixture(2, 2, 3, 1, 2, 3, false, false);
    let cov_e3 = image_qoi::decode_qoi(cov_ne[..]);
    assert(!cov_e3.ok && cov_e3.rc == 3);
    var cov_q: u8[>..] = [];
    cov_q.append("qoif");
    cov_q.push(0); cov_q.push(0); cov_q.push(0); cov_q.push(2);
    cov_q.push(0); cov_q.push(0); cov_q.push(0); cov_q.push(1);
    cov_q.push(4); cov_q.push(0);
    cov_q.push(255); cov_q.push(10); cov_q.push(20); cov_q.push(30); cov_q.push(200);
    cov_q.push(0);
    for _ in 0..7 { cov_q.push(0); }
    cov_q.push(1);
    let cov_rq = image_qoi::decode_qoi(cov_q[..]);
    assert(cov_rq.ok && cov_rq.pixel_count == 2 && cov_rq.checksum == 520);
    print("E2E OK");
}
