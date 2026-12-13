//! POSPilot's app icon, shared by the window, tray, About page and Windows icon.

use image::RgbaImage;
use image::imageops::FilterType;
use std::sync::OnceLock;

const PNG: &[u8] = include_bytes!("../../../assets/pospilot-app-icon.png");

fn source() -> &'static RgbaImage {
    static SOURCE: OnceLock<RgbaImage> = OnceLock::new();
    SOURCE.get_or_init(|| {
        image::load_from_memory(PNG)
            .expect("POSPilot app icon must be a valid PNG")
            .resize_exact(256, 256, FilterType::Lanczos3)
            .into_rgba8()
    })
}

/// Resize the product icon for the window and notification area.
pub fn rgba(size: u32) -> Vec<u8> {
    image::imageops::resize(source(), size, size, FilterType::Lanczos3).into_raw()
}

/// A Windows `.ico` file holding the logo at the usual sizes (32-bit BMP).
/// The ignored asset test writes the committed file used by the executables.
#[cfg(test)]
pub fn ico() -> Vec<u8> {
    const SIZES: [u32; 9] = [16, 20, 24, 32, 48, 64, 96, 128, 256];
    let images: Vec<Vec<u8>> = SIZES.iter().map(|&s| bmp(s)).collect();
    let mut out = Vec::new();
    out.extend(0u16.to_le_bytes());
    out.extend(1u16.to_le_bytes());
    out.extend((SIZES.len() as u16).to_le_bytes());
    let mut offset = 6 + 16 * SIZES.len() as u32;
    for (s, img) in SIZES.iter().zip(&images) {
        let dim = if *s >= 256 { 0 } else { *s as u8 };
        out.extend([dim, dim, 0, 0]);
        out.extend(1u16.to_le_bytes());
        out.extend(32u16.to_le_bytes());
        out.extend((img.len() as u32).to_le_bytes());
        out.extend(offset.to_le_bytes());
        offset += img.len() as u32;
    }
    for img in images {
        out.extend(img);
    }
    out
}

/// One icon image: BITMAPINFOHEADER, bottom-up BGRA pixels, AND mask.
#[cfg(test)]
fn bmp(size: u32) -> Vec<u8> {
    let rgba = rgba(size);
    let mask_row = size.div_ceil(32) * 4;
    let mut out = Vec::new();
    out.extend(40u32.to_le_bytes());
    out.extend((size as i32).to_le_bytes());
    out.extend((size as i32 * 2).to_le_bytes());
    out.extend(1u16.to_le_bytes());
    out.extend(32u16.to_le_bytes());
    out.extend([0u8; 24]);
    for row in (0..size).rev() {
        for col in 0..size {
            let i = ((row * size + col) * 4) as usize;
            out.extend([rgba[i + 2], rgba[i + 1], rgba[i], rgba[i + 3]]);
        }
    }
    out.extend(std::iter::repeat_n(0u8, (mask_row * size) as usize));
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pixel(img: &[u8], size: u32, x: u32, y: u32) -> [u8; 4] {
        let i = ((y * size + x) * 4) as usize;
        [img[i], img[i + 1], img[i + 2], img[i + 3]]
    }

    #[test]
    fn renders_the_embedded_pospilot_icon() {
        let size = 64;
        let img = rgba(size);
        assert_eq!(img.len(), (size * size * 4) as usize);
        assert_eq!(pixel(&img, size, 0, 0)[3], 0);
        assert!(
            img.as_chunks::<4>()
                .0
                .iter()
                .any(|p| p[3] > 128 && p[0] < 60 && p[1] > 100 && p[2] > 70),
            "teal brand color missing"
        );
    }

    #[test]
    fn ico_has_every_size() {
        let ico = ico();
        assert_eq!(&ico[0..4], &[0, 0, 1, 0]);
        assert_eq!(u16::from_le_bytes([ico[4], ico[5]]), 9);
        assert_eq!(ico[6 + 16 * 8], 0);
        let last_size =
            u32::from_le_bytes(ico[6 + 16 * 8 + 8..6 + 16 * 8 + 12].try_into().unwrap());
        assert_eq!(last_size, 40 + 256 * 256 * 4 + 32 * 256);
    }

    #[test]
    fn executable_embeds_the_product_icon() {
        let path = std::env::current_exe().unwrap();
        let icon =
            pospilot_core::small_icon(&path.to_string_lossy()).expect("executable icon resource");
        assert!(
            icon.rgba
                .as_chunks::<4>()
                .0
                .iter()
                .any(|p| { p[3] > 128 && p[0] < 60 && p[1] > 100 && p[2] > 70 }),
            "teal brand color missing"
        );
    }

    /// Regenerate the committed icon with `cargo test -p pospilot-gui write_assets -- --ignored`.
    #[test]
    fn committed_icon_is_up_to_date() {
        let root = concat!(env!("CARGO_MANIFEST_DIR"), "/../../assets");
        assert_eq!(
            std::fs::read(format!("{root}/pospilot.ico")).unwrap(),
            ico(),
            "Regenerate the multi-size icon with the write_assets test"
        );
    }

    #[test]
    #[ignore = "regenerates the committed Windows icon"]
    fn write_assets() {
        let root = concat!(env!("CARGO_MANIFEST_DIR"), "/../../assets");
        std::fs::write(format!("{root}/pospilot.ico"), ico()).unwrap();
    }
}
