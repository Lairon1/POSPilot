//! Embeds the POSPilot icon and version information in the executable.

fn main() {
    println!("cargo:rerun-if-changed=../../assets/pospilot.ico");
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }
    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../assets/pospilot.ico")
        .set("ProductName", "POSPilot")
        .set("FileDescription", "POSPilot command-line task manager")
        .set("CompanyName", "OXOGNET OÜ")
        .set(
            "LegalCopyright",
            "MIT licensed. See LICENSE for copyright notices. Maintained by OXOGNET OÜ, Estonia.",
        );
    res.compile().expect("embedding the Windows resources");
}
