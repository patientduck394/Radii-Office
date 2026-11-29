fn main() {
    println!("cargo:rerun-if-env-changed=RADII_BUILD");
    tauri_build::build()
}
