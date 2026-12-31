use hbb_common::config;

/// Used for the service, folders and registry keys, whose commands do not quote it: no spaces.
const APP_NAME: &str = "eXpertToDesk";
const DISPLAY_NAME: &str = "eXpert to Desk";
const SERVER: &str = "vps77380.publiccloud.com.br";
/// Public key printed by the server installer.
const SERVER_KEY: &str = "XB0+0dULpNDJ1RmRefOLTGXpghhJrJ671XoczwRTOas=";

pub fn apply() {
    *config::APP_NAME.write().unwrap() = APP_NAME.to_owned();
    let mut settings = config::DEFAULT_SETTINGS.write().unwrap();
    settings.insert("custom-rendezvous-server".to_owned(), SERVER.to_owned());
    settings.insert("key".to_owned(), SERVER_KEY.to_owned());
    // Both need the API server of RustDesk Server Pro, which this server does not have.
    let mut hard = config::HARD_SETTINGS.write().unwrap();
    hard.insert("disable-account".to_owned(), "Y".to_owned());
    hard.insert("disable-ab".to_owned(), "Y".to_owned());
}

pub fn display_name() -> String {
    DISPLAY_NAME.to_owned()
}

#[cfg(test)]
mod tests {
    #[test]
    fn internal_name_is_safe_in_unquoted_commands() {
        assert!(super::APP_NAME.chars().all(|c| c.is_ascii_alphanumeric()));
    }
}
