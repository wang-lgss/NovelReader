// Small crypto helpers required by the 2026-12 Fanqie request signer.
// The signer itself is adapted from MoYiC6/fanqie-desktop (MIT).

use base64::Engine as _;

pub fn md5(data: &[u8]) -> [u8; 16] {
    use md5::Digest as _;
    let mut h = md5::Md5::new();
    h.update(data);
    let out = h.finalize();
    let mut r = [0u8; 16];
    r.copy_from_slice(&out);
    r
}

pub fn sm3(data: &[u8]) -> [u8; 32] {
    use sm3::Digest as _;
    let mut h = sm3::Sm3::new();
    h.update(data);
    let out = h.finalize();
    let mut r = [0u8; 32];
    r.copy_from_slice(&out);
    r
}

pub fn base64_encode(data: &[u8]) -> String {
    base64::engine::general_purpose::STANDARD.encode(data)
}

pub fn base64_decode(data: &str) -> Result<Vec<u8>, base64::DecodeError> {
    base64::engine::general_purpose::STANDARD.decode(data)
}
