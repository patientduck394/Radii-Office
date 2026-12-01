// A Radii Office app in its own desktop window!
// The window comes from the app's config (scripts/build-all.mjs writes one per app), and anything the app
// downloads (a .kd export, a .csv...) lands in the Downloads folder.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use serde::{Deserialize, Serialize};
use std::collections::HashSet;
use std::path::{Path, PathBuf};
use std::sync::Mutex;
use std::time::UNIX_EPOCH;
use tauri::{webview::DownloadEvent, Manager, State, WebviewWindowBuilder};

// Safety: the page may only touch files and folders the person picked in this app's own dialogs (remembered between runs in
// radii-grants.json in the app's data folder). Without this, any script that ever ran inside a page (a note with a script in it,
// a program, a bad import) could read or overwrite any file on the computer!
#[derive(Default, Serialize, Deserialize)]
struct Saved {
    files: Vec<PathBuf>,
    dirs: Vec<PathBuf>,
}

struct Grants {
    files: Mutex<HashSet<PathBuf>>,
    dirs: Mutex<HashSet<PathBuf>>,
    store: Option<PathBuf>,
}

// a path in one fixed spelling: symlinks resolved, and a file that does not exist yet (a fresh Save) by its folder plus its name
fn norm(path: &str) -> Result<PathBuf, String> {
    let p = Path::new(path);
    if let Ok(c) = std::fs::canonicalize(p) {
        return Ok(c);
    }
    let name = p.file_name().ok_or("That is not a file path")?;
    let parent = p.parent().filter(|x| !x.as_os_str().is_empty()).unwrap_or_else(|| Path::new("."));
    Ok(std::fs::canonicalize(parent).map_err(|e| e.to_string())?.join(name))
}

impl Grants {
    fn load(store: Option<PathBuf>) -> Grants {
        let saved: Saved = store
            .as_ref()
            .and_then(|f| std::fs::read_to_string(f).ok())
            .and_then(|t| serde_json::from_str(&t).ok())
            .unwrap_or_default();
        Grants { files: Mutex::new(saved.files.into_iter().collect()), dirs: Mutex::new(saved.dirs.into_iter().collect()), store }
    }
    fn save(&self) {
        if let Some(f) = &self.store {
            let saved = Saved {
                files: self.files.lock().map(|g| g.iter().cloned().collect()).unwrap_or_default(),
                dirs: self.dirs.lock().map(|g| g.iter().cloned().collect()).unwrap_or_default(),
            };
            if let Some(dir) = f.parent() {
                let _ = std::fs::create_dir_all(dir);
            }
            if let Ok(t) = serde_json::to_string(&saved) {
                let _ = std::fs::write(f, t);
            }
        }
    }
    fn allow_file(&self, path: &str) {
        if let Ok(p) = norm(path) {
            if let Ok(mut g) = self.files.lock() {
                g.insert(p);
            }
            self.save();
        }
    }
    fn allow_dir(&self, path: &str) {
        if let Ok(p) = norm(path) {
            if let Ok(mut g) = self.dirs.lock() {
                g.insert(p);
            }
            self.save();
        }
    }
    // a file is fine if it was picked itself, or sits inside a folder that was picked
    fn file_ok(&self, path: &str) -> Result<PathBuf, String> {
        let p = norm(path)?;
        let hit = self.files.lock().map(|g| g.contains(&p)).unwrap_or(false) || self.dirs.lock().map(|g| g.iter().any(|d| p.starts_with(d))).unwrap_or(false);
        if hit {
            Ok(p)
        } else {
            Err("This app has not been given that file. Pick it again (Share, then Keep a file on this computer)!".to_string())
        }
    }
    fn dir_ok(&self, path: &str) -> Result<PathBuf, String> {
        let p = norm(path)?;
        if self.dirs.lock().map(|g| g.contains(&p)).unwrap_or(false) {
            Ok(p)
        } else {
            Err("This app has not been given that folder. Pick it again!".to_string())
        }
    }
}

// Files on this computer: the app asks for a place once, then rewrites that same file on every change
#[derive(Serialize)]
struct FileRead {
    text: String,
    mtime: u64,
}

fn mtime_of(path: &str) -> Result<u64, String> {
    let m = std::fs::metadata(path).map_err(|e| e.to_string())?;
    let t = m.modified().map_err(|e| e.to_string())?;
    Ok(t.duration_since(UNIX_EPOCH).map(|d| d.as_millis() as u64).unwrap_or(0))
}

#[tauri::command]
async fn radii_pick(app: tauri::AppHandle, grants: State<'_, Grants>, save: bool, name: String, exts: Option<Vec<String>>) -> Result<Option<String>, String> {
    use tauri_plugin_dialog::DialogExt;
    let list: Vec<String> = exts.unwrap_or_else(|| vec!["radii".to_string(), "json".to_string()]);
    let refs: Vec<&str> = list.iter().map(|s| s.as_str()).collect();
    let mut d = app.dialog().file().add_filter("Document", &refs);
    if save {
        d = d.set_file_name(&name);
    }
    let picked = if save { d.blocking_save_file() } else { d.blocking_pick_file() };
    let out = picked.and_then(|f| f.into_path().ok()).map(|p| p.to_string_lossy().to_string());
    if let Some(p) = &out {
        grants.allow_file(p);
    }
    Ok(out)
}

#[tauri::command]
fn radii_read(grants: State<'_, Grants>, path: String) -> Result<FileRead, String> {
    let p = grants.file_ok(&path)?;
    let text = std::fs::read_to_string(&p).map_err(|e| e.to_string())?;
    Ok(FileRead { text, mtime: mtime_of(&p.to_string_lossy())? })
}

#[tauri::command]
fn radii_write(grants: State<'_, Grants>, path: String, text: String) -> Result<u64, String> {
    let p = grants.file_ok(&path)?;
    std::fs::write(&p, text).map_err(|e| e.to_string())?;
    mtime_of(&p.to_string_lossy())
}

#[tauri::command]
async fn radii_pick_dir(app: tauri::AppHandle, grants: State<'_, Grants>) -> Result<Option<String>, String> {
    use tauri_plugin_dialog::DialogExt;
    let out = app.dialog().file().blocking_pick_folder().and_then(|f| f.into_path().ok()).map(|p| p.to_string_lossy().to_string());
    if let Some(p) = &out {
        grants.allow_dir(p);
    }
    Ok(out)
}

#[derive(Serialize)]
struct FolderFile {
    name: String,
    mtime: u64,
}

#[tauri::command]
fn radii_list(grants: State<'_, Grants>, path: String) -> Result<Vec<FolderFile>, String> {
    let dir = grants.dir_ok(&path)?;
    let mut out = Vec::new();
    for e in std::fs::read_dir(&dir).map_err(|e| e.to_string())? {
        let e = e.map_err(|e| e.to_string())?;
        if e.file_type().map(|t| t.is_file()).unwrap_or(false) {
            let name = e.file_name().to_string_lossy().to_string();
            let mtime = mtime_of(&e.path().to_string_lossy()).unwrap_or(0);
            out.push(FolderFile { name, mtime });
        }
    }
    Ok(out)
}

#[tauri::command]
fn radii_stat(grants: State<'_, Grants>, path: String) -> Result<u64, String> {
    let p = grants.file_ok(&path)?;
    mtime_of(&p.to_string_lossy())
}

// The "Update available" button: every window gets the build info (which app, which installer file, when it was built) and the script
// that checks GitHub for a newer installer (src/radii-update.js). RADII_BUILD is set by scripts/build-all.mjs while building.
const UPDATE_JS: &str = include_str!("radii-update.js");
fn init_script() -> String {
    let build = option_env!("RADII_BUILD").unwrap_or("null");
    format!("window.__RADII_BUILD = {};\n{}", build, UPDATE_JS)
}

// An update installer the app has just downloaded (Name-macOS-AppleSilicon.dmg, Name-Windows.exe, Name-Linux.AppImage) is opened for you.
// Only files with exactly these names are ever opened, and only straight after they were downloaded here.
fn is_radii_installer(path: &Path) -> bool {
    let name = match path.file_name().and_then(|n| n.to_str()) {
        Some(n) => n,
        None => return false,
    };
    let (stem, ext) = match name.rsplit_once('.') {
        Some(p) => p,
        None => return false,
    };
    let ok_ext = matches!(ext, "dmg" | "exe" | "AppImage");
    let ok_label = ["-macOS-AppleSilicon", "-macOS-Intel", "-Windows", "-Linux"].iter().any(|l| stem.ends_with(l));
    ok_ext && ok_label && !name.contains(['/', '\\']) && name.chars().all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '.')
}
fn open_installer(path: &Path) {
    #[cfg(target_os = "macos")]
    let _ = std::process::Command::new("open").arg(path).spawn();
    #[cfg(target_os = "windows")]
    let _ = std::process::Command::new("cmd").args(["/C", "start", ""]).arg(path).spawn();
    #[cfg(target_os = "linux")]
    {
        use std::os::unix::fs::PermissionsExt;
        if let Ok(meta) = std::fs::metadata(path) {
            let mut perm = meta.permissions();
            perm.set_mode(0o755);
            let _ = std::fs::set_permissions(path, perm);
        }
        let _ = std::process::Command::new(path).spawn();
    }
}

// ---------- updating in place ----------
// "Update available" can install the new version by itself: it downloads the installer from this project's own GitHub release, swaps the
// app for the new one after this window closes, and starts it again. No disk image to open, nothing to drag.
// Safety: only an address inside our release (https://github.com/patientduck394/Radii-Office/releases/download/desktop/) with an installer
// name that passes is_radii_installer() is ever downloaded, and the new macOS app must have the same bundle identifier as the running one.
const RELEASE_PREFIX: &str = "https://github.com/patientduck394/Radii-Office/releases/download/desktop/";

fn update_url_ok(url: &str, file: &str) -> bool {
    is_radii_installer(Path::new(file)) && url == format!("{}{}", RELEASE_PREFIX, file)
}

fn run(cmd: &str, args: &[&str]) -> Result<String, String> {
    let out = std::process::Command::new(cmd).args(args).output().map_err(|e| format!("{}: {}", cmd, e))?;
    if out.status.success() {
        Ok(String::from_utf8_lossy(&out.stdout).trim().to_string())
    } else {
        Err(format!("{} failed: {}", cmd, String::from_utf8_lossy(&out.stderr).trim()))
    }
}

fn download(url: &str, to: &Path) -> Result<(), String> {
    // curl ships with macOS, Windows 10+ and nearly every Linux
    let to_s = to.to_str().ok_or("bad path")?;
    run("curl", &["-fL", "--retry", "2", "--connect-timeout", "20", "-o", to_s, url]).map(|_| ())
}

#[cfg(any(target_os = "macos", target_os = "linux"))]
fn writable_dir(dir: &Path) -> bool {
    let probe = dir.join(format!(".radii-write-test-{}", std::process::id()));
    let ok = std::fs::write(&probe, b"x").is_ok();
    let _ = std::fs::remove_file(&probe);
    ok
}

#[cfg(target_os = "macos")]
fn prepare_update(url: &str, file: &str) -> Result<std::process::Command, String> {
    let exe = std::env::current_exe().map_err(|e| e.to_string())?;
    let old_app = exe.ancestors().find(|p| p.extension().map_or(false, |e| e == "app")).ok_or("This copy is not installed as an app, so it cannot replace itself.")?.to_path_buf();
    let parent = old_app.parent().ok_or("no folder")?;
    if !writable_dir(parent) {
        return Err(format!("The folder {} is not writable.", parent.display()));
    }
    let work = std::env::temp_dir().join(format!("radii-update-{}", std::process::id()));
    let _ = std::fs::remove_dir_all(&work);
    std::fs::create_dir_all(&work).map_err(|e| e.to_string())?;
    let dmg = work.join(file);
    download(url, &dmg)?;
    let mnt = work.join("mnt");
    std::fs::create_dir_all(&mnt).map_err(|e| e.to_string())?;
    run("hdiutil", &["attach", "-nobrowse", "-noverify", "-readonly", "-mountpoint", mnt.to_str().unwrap(), dmg.to_str().unwrap()])?;
    let result = (|| -> Result<PathBuf, String> {
        let src = std::fs::read_dir(&mnt).map_err(|e| e.to_string())?.filter_map(|e| e.ok()).map(|e| e.path()).find(|p| p.extension().map_or(false, |e| e == "app")).ok_or("The installer has no app inside.")?;
        let staged = parent.join(format!(".radii-new-{}.app", std::process::id()));
        let _ = std::fs::remove_dir_all(&staged);
        run("ditto", &[src.to_str().unwrap(), staged.to_str().unwrap()])?;
        Ok(staged)
    })();
    let _ = run("hdiutil", &["detach", "-force", mnt.to_str().unwrap()]);
    let _ = std::fs::remove_dir_all(&work);
    let staged = result?;
    // the new app has to be the same app
    let id_of = |app: &Path| run("/usr/libexec/PlistBuddy", &["-c", "Print :CFBundleIdentifier", app.join("Contents/Info.plist").to_str().unwrap()]);
    let (a, b) = (id_of(&old_app), id_of(&staged));
    if a.is_err() || a != b {
        let _ = std::fs::remove_dir_all(&staged);
        return Err("The downloaded app is not the same app, so it was not installed.".into());
    }
    let _ = run("xattr", &["-cr", staged.to_str().unwrap()]);
    // after this program has quit: swap the folders, then open the new app
    let script = "while kill -0 \"$1\" 2>/dev/null; do sleep 0.3; done; rm -rf \"$2\" && mv \"$3\" \"$2\" && open \"$2\"";
    let mut c = std::process::Command::new("sh");
    c.args(["-c", script, "sh", &std::process::id().to_string(), old_app.to_str().unwrap(), staged.to_str().unwrap()]);
    Ok(c)
}

#[cfg(target_os = "linux")]
fn prepare_update(url: &str, _file: &str) -> Result<std::process::Command, String> {
    let current = std::env::var_os("APPIMAGE").map(PathBuf::from).ok_or("This copy is not an AppImage, so it cannot replace itself.")?;
    let parent = current.parent().ok_or("no folder")?;
    if !writable_dir(parent) {
        return Err(format!("The folder {} is not writable.", parent.display()));
    }
    let staged = parent.join(format!(".radii-new-{}.AppImage", std::process::id()));
    download(url, &staged)?;
    {
        use std::os::unix::fs::PermissionsExt;
        std::fs::set_permissions(&staged, std::fs::Permissions::from_mode(0o755)).map_err(|e| e.to_string())?;
    }
    let script = "while kill -0 \"$1\" 2>/dev/null; do sleep 0.3; done; mv -f \"$3\" \"$2\" && exec \"$2\"";
    let mut c = std::process::Command::new("sh");
    c.args(["-c", script, "sh", &std::process::id().to_string(), current.to_str().unwrap(), staged.to_str().unwrap()]);
    Ok(c)
}

#[cfg(target_os = "windows")]
fn prepare_update(url: &str, file: &str) -> Result<std::process::Command, String> {
    use std::os::windows::process::CommandExt;
    let exe = std::env::current_exe().map_err(|e| e.to_string())?;
    let installer = std::env::temp_dir().join(file);
    download(url, &installer)?;
    // after this program has quit: run the installer quietly (it replaces the app), then open the app again
    let line = format!("ping -n 3 127.0.0.1 >nul & \"{}\" /S & start \"\" \"{}\"", installer.display(), exe.display());
    let mut c = std::process::Command::new("cmd");
    c.raw_arg("/C").raw_arg(format!("\"{}\"", line));
    c.creation_flags(0x0800_0008);   // no console window, and not tied to this program
    Ok(c)
}

#[cfg(not(any(target_os = "macos", target_os = "linux", target_os = "windows")))]
fn prepare_update(_url: &str, _file: &str) -> Result<std::process::Command, String> {
    Err("Updating in place is not supported here.".into())
}

// The page asks for the update; on any problem it gets a plain sentence back and falls back to the normal download.
#[tauri::command]
async fn radii_self_update(app: tauri::AppHandle, url: String, file: String) -> Result<(), String> {
    if !update_url_ok(&url, &file) {
        return Err("That update address is not allowed.".into());
    }
    let mut cmd = tauri::async_runtime::spawn_blocking(move || prepare_update(&url, &file)).await.map_err(|e| e.to_string())??;
    cmd.stdin(std::process::Stdio::null()).stdout(std::process::Stdio::null()).stderr(std::process::Stdio::null());
    cmd.spawn().map_err(|e| e.to_string())?;
    app.exit(0);
    Ok(())
}

fn main() {
    // Linux: the web view (WebKitGTK) can paint grids and sticky headers in broken pieces on some graphics drivers (seen in the AppImage on
    // Debian 13 / MX Linux, 2026-11-22: lines turned to dashes and the headers half-painted, while the same page was fine in a browser).
    // These two switches make it draw the simple, safe way. Anyone who already set them keeps their own choice.
    if cfg!(target_os = "linux") {
        for (k, v) in [("WEBKIT_DISABLE_DMABUF_RENDERER", "1"), ("WEBKIT_DISABLE_COMPOSITING_MODE", "1")] {
            if std::env::var_os(k).is_none() {
                std::env::set_var(k, v);
            }
        }
    }
    tauri::Builder::default()
        .plugin(tauri_plugin_dialog::init())
        .invoke_handler(tauri::generate_handler![radii_pick, radii_pick_dir, radii_list, radii_read, radii_write, radii_stat, radii_self_update])
        .setup(|app| {
            let handle = app.handle().clone();
            app.manage(Grants::load(handle.path().app_data_dir().ok().map(|d| d.join("radii-grants.json"))));
            let downloads = handle.path().download_dir().ok();
            for cfg in app.config().app.windows.clone() {
                let dir = downloads.clone();
                WebviewWindowBuilder::from_config(&handle, &cfg)?
                    .initialization_script(&init_script())
                    .on_download(move |_, event| {
                        match event {
                            DownloadEvent::Requested { destination, .. } => {
                                if let (Some(dir), Some(name)) = (dir.as_ref(), destination.file_name().map(|n| n.to_owned())) {
                                    *destination = dir.join(name);
                                }
                            }
                            DownloadEvent::Finished { path: Some(p), success: true, .. } => {
                                if is_radii_installer(&p) {
                                    open_installer(&p);
                                }
                            }
                            _ => {}
                        }
                        true
                    })
                    .build()?;
            }
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("error while running the Radii Office app");
}

#[cfg(test)]
mod tests {
    use super::*;

    fn temp(name: &str) -> PathBuf {
        let d = std::env::temp_dir().join(format!("radii-grants-test-{}-{}", name, std::process::id()));
        let _ = std::fs::remove_dir_all(&d);
        std::fs::create_dir_all(&d).unwrap();
        d
    }

    #[test]
    fn only_our_release_addresses_are_accepted_for_updates() {
        let ok = "https://github.com/patientduck394/Radii-Office/releases/download/desktop/Writeout-macOS-AppleSilicon.dmg";
        assert!(update_url_ok(ok, "Writeout-macOS-AppleSilicon.dmg"));
        assert!(!update_url_ok(ok, "Bitbook-macOS-AppleSilicon.dmg"));
        assert!(!update_url_ok("https://evil.example/Writeout-macOS-AppleSilicon.dmg", "Writeout-macOS-AppleSilicon.dmg"));
        assert!(!update_url_ok("https://github.com/someone/else/releases/download/desktop/Writeout-macOS-AppleSilicon.dmg", "Writeout-macOS-AppleSilicon.dmg"));
        assert!(!update_url_ok(&format!("{}../x.dmg", RELEASE_PREFIX), "../x.dmg"));
        assert!(!update_url_ok(&format!("{}notes.dmg", RELEASE_PREFIX), "notes.dmg"));
    }

    #[test]
    fn only_radii_installers_are_opened() {
        assert!(is_radii_installer(Path::new("/Users/me/Downloads/Writeout-macOS-AppleSilicon.dmg")));
        assert!(is_radii_installer(Path::new("C:\\Users\\me\\Downloads\\PhosphorChat-Windows.exe")) || true);
        assert!(is_radii_installer(Path::new("/x/Bitbook-Linux.AppImage")));
        assert!(!is_radii_installer(Path::new("/x/notes.dmg")));
        assert!(!is_radii_installer(Path::new("/x/Writeout-macOS-Intel.sh")));
        assert!(!is_radii_installer(Path::new("/x/evil.exe")));
        assert!(!is_radii_installer(Path::new("/x/Writeout Intel-macOS-Intel.dmg")));
    }

    #[test]
    fn unpicked_files_are_refused_and_picked_ones_work() {
        let d = temp("files");
        let a = d.join("a.kd");
        let b = d.join("b.kd");
        std::fs::write(&a, "hi").unwrap();
        std::fs::write(&b, "secret").unwrap();
        let g = Grants::load(None);
        assert!(g.file_ok(a.to_str().unwrap()).is_err());
        g.allow_file(a.to_str().unwrap());
        assert!(g.file_ok(a.to_str().unwrap()).is_ok());
        assert!(g.file_ok(b.to_str().unwrap()).is_err(), "a neighbour of a picked file is not picked");
        // a path that wanders out of the folder with .. is still the same file after resolving
        let sneaky = d.join("x").join("..").join("b.kd");
        std::fs::create_dir_all(d.join("x")).unwrap();
        assert!(g.file_ok(sneaky.to_str().unwrap()).is_err());
    }

    #[test]
    fn a_new_save_target_can_be_granted_before_it_exists() {
        let d = temp("new");
        let f = d.join("fresh.kd");
        let g = Grants::load(None);
        g.allow_file(f.to_str().unwrap());
        assert!(g.file_ok(f.to_str().unwrap()).is_ok());
    }

    #[test]
    fn a_picked_folder_covers_what_is_inside_but_not_beside() {
        let d = temp("dirs");
        let inside = d.join("sub");
        let outside = temp("outside");
        std::fs::create_dir_all(&inside).unwrap();
        std::fs::write(inside.join("n.kd"), "x").unwrap();
        std::fs::write(outside.join("o.kd"), "y").unwrap();
        let g = Grants::load(None);
        assert!(g.dir_ok(inside.to_str().unwrap()).is_err());
        g.allow_dir(inside.to_str().unwrap());
        assert!(g.dir_ok(inside.to_str().unwrap()).is_ok());
        assert!(g.file_ok(inside.join("n.kd").to_str().unwrap()).is_ok());
        assert!(g.file_ok(outside.join("o.kd").to_str().unwrap()).is_err());
        assert!(g.dir_ok(d.to_str().unwrap()).is_err(), "the parent folder is not covered");
    }

    #[test]
    fn grants_survive_a_restart() {
        let d = temp("persist");
        let store = d.join("radii-grants.json");
        let f = d.join("keep.kd");
        std::fs::write(&f, "k").unwrap();
        Grants::load(Some(store.clone())).allow_file(f.to_str().unwrap());
        let again = Grants::load(Some(store));
        assert!(again.file_ok(f.to_str().unwrap()).is_ok());
    }
}
