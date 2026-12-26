//! The tools of the Strix design system.
//!
//!     strixui build                  writes design-system/ and a local preview under build/preview/
//!     strixui check                  contrast of every colour pair of every plate, dark and light
//!     strixui wallpapers [name ...]  remakes the plates of an album in src/wallpapers/
//!     strixui skies [plate ...]      remakes the drawing and the mask of the sky of a plate in src/skies/
//!     strixui logo FOLDER            takes the owl and its signs from a folder of drawings into src/logo/
//!     strixui pack REPO [--check]    a theme repository from its source.toml
//!     strixui render [name ...] [--scale N]
//!                                    PNG of every preview into build/renders/ (headless Chromium)
//!     strixui render-qml [album[:plate] ...] [--tokens FILE]
//!                                    the QML gallery of every album into build/renders/, fails on any QML error
//!
//! Every value comes from src/design/; nothing in design-system/ is edited by hand.

mod albums;
mod check;
mod colour;
mod logo;
mod pack;
mod py;
mod render;
mod site;
mod skies;
mod targets;
mod themes;
mod tokens;
mod tone;
mod wallpapers;

use serde_json::Value;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

/// Where the sources are: the repository, its src/ and tools/
pub struct Src {
    pub repo: PathBuf,
    pub root: PathBuf,
    pub tools: PathBuf,
}

pub fn read(path: &Path) -> String {
    fs::read_to_string(path).unwrap_or_else(|e| panic!("cannot read {}: {e}", path.display()))
}

pub fn read_json(path: &Path) -> Value {
    serde_json::from_str(&read(path))
        .unwrap_or_else(|e| panic!("{} is not JSON: {e}", path.display()))
}

pub fn write(path: &Path, text: &str) {
    if let Some(dir) = path.parent() {
        fs::create_dir_all(dir).unwrap_or_else(|e| panic!("cannot create {}: {e}", dir.display()));
    }
    fs::write(path, text).unwrap_or_else(|e| panic!("cannot write {}: {e}", path.display()));
}

/// The repository: STRIXUI, else the current folder when it is one, else the parent of tools/
fn repo() -> PathBuf {
    if let Some(dir) = std::env::var_os("STRIXUI") {
        return PathBuf::from(dir);
    }
    if let Ok(dir) = std::env::current_dir()
        && dir.join("src/design/albums.json").is_file()
    {
        return dir;
    }
    let manifest = PathBuf::from(env!("CARGO_MANIFEST_DIR"));
    manifest.parent().map(Path::to_path_buf).unwrap_or(manifest)
}

const USAGE: &str =
    "usage: strixui build | check | wallpapers [album ...] | skies [plate ...] | sheet | logo FOLDER | pack REPO [--check]
               | render [name ...] [--scale N] | render-qml [album[:plate] ...] [--tokens FILE]";

fn status(ok: bool) -> ExitCode {
    if ok {
        ExitCode::SUCCESS
    } else {
        ExitCode::FAILURE
    }
}

fn absolute(p: &str) -> PathBuf {
    std::path::absolute(p).unwrap_or_else(|e| panic!("{p}: {e}"))
}

/// The plain arguments and the value of one option
fn split_option(args: &[&str], option: &str) -> (Vec<String>, Option<String>) {
    let mut plain = Vec::new();
    let mut value = None;
    let mut it = args.iter();
    while let Some(a) = it.next() {
        if *a == option {
            value = Some(
                it.next()
                    .unwrap_or_else(|| panic!("{option} takes a value"))
                    .to_string(),
            );
        } else {
            plain.push(a.to_string());
        }
    }
    (plain, value)
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let repo = repo();
    let src = Src {
        root: repo.join("src"),
        tools: repo.join("tools"),
        repo: repo.clone(),
    };
    let palette = tokens::Palette::load(&read_json(&src.root.join("design/palette.json")));
    let albums = albums::Albums::load(&read_json(&src.root.join("design/albums.json")));
    match args
        .iter()
        .map(String::as_str)
        .collect::<Vec<_>>()
        .as_slice()
    {
        ["build"] => {
            site::build(&src, &repo.join("design-system"), &albums, &palette);
            ExitCode::SUCCESS
        }
        ["check"] => {
            let design = read_json(&src.root.join("design/tokens.json"));
            let tint = tokens::opacity(&design, "light-tint");
            let glow = tokens::opacity(&design, "light-glow");
            status(check::albums(&albums, &palette, tint, glow) == 0)
        }
        ["wallpapers", names @ ..] => {
            let names: Vec<String> = names.iter().map(|s| s.to_string()).collect();
            wallpapers::remake(&src, &albums, &names);
            ExitCode::SUCCESS
        }
        ["skies", names @ ..] => {
            let names: Vec<String> = names.iter().map(|s| s.to_string()).collect();
            skies::remake(&src, &albums, &names);
            ExitCode::SUCCESS
        }
        ["sheet"] => {
            wallpapers::sheet(&src, &albums, &repo.join("docs/renders/Albums.jpg"));
            ExitCode::SUCCESS
        }
        ["logo", folder] => {
            logo::take(&src, &absolute(folder));
            ExitCode::SUCCESS
        }
        ["pack", repo] => status(pack::build(&src, &palette, &absolute(repo), false)),
        ["pack", repo, "--check"] | ["pack", "--check", repo] => {
            status(pack::build(&src, &palette, &absolute(repo), true))
        }
        ["render", rest @ ..] => {
            let (names, scale) = split_option(rest, "--scale");
            let scale = scale
                .map(|s| s.parse().expect("--scale takes a number"))
                .unwrap_or(1.0);
            status(render::previews(&src, &names, scale))
        }
        ["render-qml", rest @ ..] => {
            let (shown, tokens) = split_option(rest, "--tokens");
            status(render::qml(
                &src,
                &albums,
                &shown,
                tokens.map(|t| absolute(&t)).as_deref(),
            ))
        }
        _ => {
            eprintln!("{}", USAGE);
            ExitCode::from(64)
        }
    }
}
