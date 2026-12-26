//! The treatment of an album of paintings that keep their colours (`tone` in albums.json): one tone
//! curve, one measure of colour and one deep shadow for every plate, so that pictures of many hands
//! and centuries share a mood, and light text can lie on the brightest of them.

use image::RgbImage;
use serde_json::Value;

/// The values of an album; a plate that needs another one names it in a `tone` of its own
#[derive(Clone, Copy)]
pub struct Tone {
    /// How bright a plate is on average, 0 to 1. A picture that is darker is lifted a little at most
    pub depth: f64,
    /// The brightness that nothing passes: foam and suns bend towards it and keep their forms
    pub ceiling: f64,
    /// The grey of the scan that is the bare ink of a night sky, 0 to 1, and becomes the deepest
    /// shadow. Missing it is 0, for a painting that has its own black
    pub black: f64,
    /// Above 1 the darks fall away from the lights, for a pale sheet or a flat calm
    pub contrast: f64,
    /// How much of its colour the picture keeps, 0 to 1
    pub saturation: f64,
    /// The colour of the deepest shadow: varnish and printing ink both turn to it
    pub deep: [f64; 3],
    /// A fine even grain, as a share of the whole range: it ties scans of unlike sharpness together
    /// and keeps a dark gradient from showing steps
    pub grain: f64,
}

/// A picture that is dark by itself is not made brighter than this
const LIFT: f64 = 1.35;

impl Tone {
    /// The treatment of a plate: the values of its album with its own over them, none where the album
    /// has no `tone`
    pub fn load(album: &Value, plate: &Value) -> Option<Tone> {
        let of = |key: &str| {
            plate
                .get(key)
                .or_else(|| album.get(key))
                .unwrap_or_else(|| panic!("albums.json: a tone without {key}"))
        };
        let number = |key: &str| of(key).as_f64().expect("a number");
        album.is_object().then(|| Tone {
            black: plate
                .get("black")
                .or_else(|| album.get("black"))
                .map_or(0.0, |v| v.as_f64().expect("a number")),
            depth: number("depth"),
            ceiling: number("ceiling"),
            contrast: number("contrast"),
            saturation: number("saturation"),
            deep: crate::colour::hex2rgb(of("deep").as_str().expect("a colour"))
                .map(|v| f64::from(v) / 255.0),
            grain: number("grain"),
        })
    }

    /// The brightness `y` under `light`, bent below the ceiling
    fn curve(&self, y: f64, light: f64) -> f64 {
        let y = ((y - self.black) / (1.0 - self.black)).max(0.0);
        let lit = y.powf(self.contrast) * light;
        self.ceiling * (1.0 - (-lit / self.ceiling).exp())
    }

    /// The light under which these brightnesses come out at `depth` on average
    fn light(&self, ys: &[f64]) -> f64 {
        let (mut low, mut high) = (0.0, LIFT);
        for _ in 0..24 {
            let light = f64::midpoint(low, high);
            let mean = ys.iter().map(|y| self.curve(*y, light)).sum::<f64>() / ys.len() as f64;
            if mean < self.depth {
                low = light;
            } else {
                high = light;
            }
        }
        low
    }

    /// The picture in the tones of the album, each channel 0 to 1 and without the steps of eight bits
    pub fn develop(&self, img: &RgbImage) -> [Vec<f64>; 3] {
        let ys: Vec<f64> = img.pixels().map(|p| brightness(p.0.map(share))).collect();
        let light = self.light(&ys);
        [0, 1, 2].map(|k| {
            img.pixels()
                .zip(&ys)
                .map(|(p, y)| {
                    let pale = y + (share(p.0[k]) - y) * self.saturation;
                    let toned = pale * self.curve(*y, light) / y.max(1e-4);
                    self.deep[k] + toned.clamp(0.0, 1.0) * (1.0 - self.deep[k])
                })
                .collect()
        })
    }

    /// The grain at a point, the same in every build: the sum of two even chances, centred on 0
    pub fn grain_at(&self, x: u32, y: u32) -> f64 {
        (chance(x, y, 1) + chance(x, y, 2) - 1.0) * self.grain
    }
}

fn share(v: u8) -> f64 {
    f64::from(v) / 255.0
}

pub fn brightness(c: [f64; 3]) -> f64 {
    0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
}

/// An even chance from 0 to 1 for a point: a hash with good spread between neighbours
pub fn chance(x: u32, y: u32, salt: u32) -> f64 {
    let mut h = x
        .wrapping_mul(0x9E37_79B1)
        .wrapping_add(y.wrapping_mul(0x85EB_CA77))
        .wrapping_add(salt.wrapping_mul(0xC2B2_AE3D));
    h = (h ^ (h >> 15)).wrapping_mul(0x2C1B_3C6D);
    h = (h ^ (h >> 12)).wrapping_mul(0x297A_2D39);
    f64::from(h ^ (h >> 15)) / f64::from(u32::MAX)
}
