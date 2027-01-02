use base::config::keys;
use hbb_common::config;

/// Used for the service, folders and registry keys, whose commands do not quote it: no spaces.
const APP_NAME: &str = "eXpertToDesk";
const DISPLAY_NAME: &str = "eXpert to Desk";
pub(crate) const SERVER: &str = "vps77380.publiccloud.com.br";
/// Public key printed by the server installer.
const SERVER_KEY: &str = "XB0+0dULpNDJ1RmRefOLTGXpghhJrJ671XoczwRTOas=";

/// Version of eXpert to Desk itself; crate::VERSION is the RustDesk base, which peers rely on.
/// The Windows workflow refuses to build when its EXPERT_VERSION differs.
pub const VERSION: &str = "1.4.0";
/// Holds versao.json and one folder per release, such as v1.4.0/.
pub(crate) const DOWNLOAD_URL: &str = "https://vps77380.publiccloud.com.br/expert/download/";

pub fn apply() {
    *config::APP_NAME.write().unwrap() = APP_NAME.to_owned();
    let mut settings = config::DEFAULT_SETTINGS.write().unwrap();
    settings.insert("custom-rendezvous-server".to_owned(), SERVER.to_owned());
    settings.insert("key".to_owned(), SERVER_KEY.to_owned());
    settings.insert(keys::OPTION_ALLOW_AUTO_UPDATE.to_owned(), "Y".to_owned());
    // Both need the API server of RustDesk Server Pro, which this server does not have.
    let mut hard = config::HARD_SETTINGS.write().unwrap();
    hard.insert("disable-account".to_owned(), "Y".to_owned());
    hard.insert("disable-ab".to_owned(), "Y".to_owned());
}

pub fn display_name() -> String {
    DISPLAY_NAME.to_owned()
}

/// Only the service can install without a UAC prompt, so the window asks it to look for the update.
#[cfg(all(target_os = "windows", feature = "flutter"))]
pub fn ask_service_to_update() {
    use hbb_common::{allow_err, log};

    let found = !crate::common::SOFTWARE_UPDATE_URL.lock().unwrap().is_empty();
    if found && crate::platform::is_installed() {
        allow_err!(crate::ipc::check_update());
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn internal_name_is_safe_in_unquoted_commands() {
        assert!(super::APP_NAME.chars().all(|c| c.is_ascii_alphanumeric()));
    }

    #[test]
    fn releases_are_served_by_the_expert_server() {
        let release_url = format!("{}v{}", super::DOWNLOAD_URL, super::VERSION);
        assert_eq!(
            crate::common::release_id_from_update_url(&release_url).unwrap(),
            format!("v{}", super::VERSION)
        );
    }
}
