//! Where the app keeps its data: downloaded maps and settings.

use std::path::{Path, PathBuf};
use std::sync::LazyLock;

use directories::ProjectDirs;

const NAME: &str = "Kartavla";
/// The app's name up to 0.2.1. Its folders are taken over on first start,
/// so nobody has to download their maps again.
const OLD_NAME: &str = "ArtMapper";

/// Downloaded maps and map pictures.
pub fn cache_dir() -> PathBuf {
    static DIR: LazyLock<PathBuf> = LazyLock::new(|| {
        folder(|dirs| dirs.cache_dir().to_path_buf())
            .unwrap_or_else(|| std::env::temp_dir().join(NAME))
    });
    DIR.clone()
}

/// The settings, if the computer has a place for them.
pub fn config_dir() -> Option<PathBuf> {
    static DIR: LazyLock<Option<PathBuf>> =
        LazyLock::new(|| folder(|dirs| dirs.config_dir().to_path_buf()));
    DIR.clone()
}

fn folder(which: impl Fn(&ProjectDirs) -> PathBuf) -> Option<PathBuf> {
    let new = which(&ProjectDirs::from("", "", NAME)?);
    let old = which(&ProjectDirs::from("", "", OLD_NAME)?);
    // Tests only read the maps on this computer; they never move them.
    Some(take_over(new, old, !cfg!(test)))
}

/// Moves `old` to `new` unless `new` is already there, and returns the one
/// to use. That is `old` when it can't be moved now, for example because
/// the old app has a file open; the next start tries again.
fn take_over(new: PathBuf, old: PathBuf, may_move: bool) -> PathBuf {
    if new.exists() || !old.is_dir() {
        return new;
    }
    if !may_move {
        return old;
    }
    if let Some(parent) = new.parent() {
        let _ = std::fs::create_dir_all(parent);
    }
    if std::fs::rename(&old, &new).is_err() {
        return old;
    }
    // Windows keeps these in `ArtMapper\cache` and `ArtMapper\config`: tidy
    // away the outer folder, which this only does if it is empty.
    if let Some(parent) = old.parent().filter(|p| p.ends_with(Path::new(OLD_NAME))) {
        let _ = std::fs::remove_dir(parent);
    }
    new
}

#[cfg(test)]
mod tests {
    use super::*;

    fn scratch(name: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!("kartavla-dirs-{name}-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&dir);
        std::fs::create_dir_all(&dir).unwrap();
        dir
    }

    #[test]
    fn takes_over_the_old_folder_once() {
        let root = scratch("move");
        let old = root.join("ArtMapper").join("cache");
        let new = root.join("Kartavla").join("cache");
        std::fs::create_dir_all(&old).unwrap();
        std::fs::write(old.join("map"), "maps").unwrap();

        assert_eq!(take_over(new.clone(), old.clone(), false), old);
        assert!(old.join("map").exists(), "only looked at, not moved");

        assert_eq!(take_over(new.clone(), old.clone(), true), new);
        assert_eq!(std::fs::read_to_string(new.join("map")).unwrap(), "maps");
        assert!(!root.join("ArtMapper").exists());

        // An old folder that turns up later never replaces the new one.
        std::fs::create_dir_all(&old).unwrap();
        assert_eq!(take_over(new.clone(), old.clone(), true), new);
        assert!(new.join("map").exists() && old.exists());
        let _ = std::fs::remove_dir_all(root);
    }

    #[test]
    fn a_new_computer_gets_the_new_folder() {
        let root = scratch("new");
        let new = root.join("Kartavla");
        assert_eq!(take_over(new.clone(), root.join("ArtMapper"), true), new);
        let _ = std::fs::remove_dir_all(root);
    }
}
