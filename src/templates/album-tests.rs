#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_album_is_a_theme_and_every_plate_has_a_file() {
        for a in &ALBUMS {
            assert!(!a.plates.is_empty(), "{} has no plate", a.id);
            let theme = crate::theme(a.id).expect("a theme of the same id");
            assert_eq!(theme.colors.accent, a.plates[0].accent, "{}", a.id);
            for p in a.plates {
                assert!(p.accent.contrast(theme.colors.background) >= 3.0, "{}: the accent", p.id);
                assert!(p.second.contrast(theme.colors.background) >= 3.0, "{}: the second", p.id);
                assert_ne!(p.accent, p.second, "{}", p.id);
                assert!(p.file.ends_with(".jpg"), "{}", p.file);
                assert!((0.0..=1.0).contains(&p.lens.0) && (0.0..=1.0).contains(&p.lens.1));
            }
        }
    }

    #[test]
    fn ids_are_unique() {
        for (i, a) in ALBUMS.iter().enumerate() {
            assert!(ALBUMS[..i].iter().all(|b| b.id != a.id), "album {} twice", a.id);
            for (j, p) in a.plates.iter().enumerate() {
                assert!(a.plates[..j].iter().all(|q| q.id != p.id), "plate {} twice in {}", p.id, a.id);
            }
        }
        assert_eq!(album(default_album().id), Some(default_album()));
        assert_eq!(default_album().plate(default_album().plates[0].id), Some(&default_album().plates[0]));
    }
}
