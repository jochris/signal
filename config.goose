namespace signal;

let SIGNAL_NAME = "signal";
let SIGNAL_VERSION = "0.1.0";
let SIGNAL_VERSION_MAJOR: i64 = 0;
let SIGNAL_VERSION_MINOR: i64 = 1;
let SIGNAL_VERSION_PATCH: i64 = 0;

let DEFAULT_STORE_PATH = "signal-store.bin";
let DEFAULT_PREKEY_WANTED: i64 = 50;
let DEFAULT_PREKEY_MIN:    i64 = 5;

struct Config {
    store_path:    u8[..512] = DEFAULT_STORE_PATH,
    prekey_wanted: i64       = DEFAULT_PREKEY_WANTED,
    prekey_min:    i64       = DEFAULT_PREKEY_MIN,
}

fn library_name() -> u8[:] {
    return SIGNAL_NAME;
}

fn library_version() -> u8[:] {
    return SIGNAL_VERSION;
}

fn default_config() -> Config {
    return Config {};
}

fn config_normalize(config: Config) -> Config {
    var out = config;
    if out.store_path.len == 0 {
        out.store_path = DEFAULT_STORE_PATH;
    }
    if out.prekey_wanted <= 0 {
        out.prekey_wanted = DEFAULT_PREKEY_WANTED;
    }
    if out.prekey_min < 0 {
        out.prekey_min = DEFAULT_PREKEY_MIN;
    }
    if out.prekey_min > out.prekey_wanted {
        out.prekey_min = out.prekey_wanted;
    }
    return out;
}

fn config_is_valid(config: Config) -> bool {
    if config.store_path.len == 0 { return false; }
    if config.prekey_wanted <= 0 { return false; }
    if config.prekey_min < 0 { return false; }
    if config.prekey_min > config.prekey_wanted { return false; }
    return true;
}
