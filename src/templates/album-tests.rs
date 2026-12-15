#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn every_plate_names_a_theme_and_a_file() {
        for a in &ALBUMS {
            assert!(!a.plates.is_empty(), "{} has no plate", a.id);
            for p in a.plates {
                assert!(crate::theme(p.theme).is_some(), "{}: no theme {}", p.id, p.theme);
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
