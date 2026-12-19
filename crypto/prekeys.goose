import std;

namespace signal;


let WANTED_PREKEY_COUNT: i64 = 50;
let MIN_PREKEY_COUNT: i64    = 5;

fn prekey_id_bytes(id: u32) -> u8[3] {
    return [(id >> 16) as! u8, (id >> 8) as! u8, id as! u8];
}

fn add_prekey_node(tree: BinaryNodeTree&, parent: i64, tag: u8[:],
                   id: u32, pub: u8[:], signature: u8[:]) {
    let node = binary_node_add(tree, parent, tag);
    let id_node = binary_node_add(tree, node, "id");
    binary_node_set_content(tree, id_node, prekey_id_bytes(id));
    let value_node = binary_node_add(tree, node, "value");
    binary_node_set_content(tree, value_node, pub);
    if signature.len > 0 {
        let signature_node = binary_node_add(tree, node, "signature");
        binary_node_set_content(tree, signature_node, signature);
    }
}

struct BundleResult {
    jid:    JID,
    bundle: PreKeyBundle,
    ok:     bool,
}

fn empty_prekey_bundle() -> PreKeyBundle {
    return PreKeyBundle {
        registration_id: 0, device_id: 0, has_prekey: false, prekey_id: 0,
        prekey_pub: [0; 32], signed_prekey_id: 0,
        signed_prekey_pub: [0; 32], signed_prekey_sig: [0; 64],
        identity_pub: [0; 32],
    };
}

fn parse_prekey_node(tree: BinaryNodeTree&, node: i64)
    -> u32, u8[32], u8[64], bool {
    var pub: u8[32]       = [0; 32];
    var signature: u8[64] = [0; 64];
    if node < 0 { return 0, pub, signature, false; }
    let id_node = node_child(tree, node, "id");
    let value_node = node_child(tree, node, "value");
    if id_node < 0 || value_node < 0 { return 0, pub, signature, false; }
    let id_bytes, id_ok = node_content(tree, id_node);
    let value, value_ok = node_content(tree, value_node);
    if !id_ok || id_bytes.len != 3 || !value_ok || value.len != 32 {
        return 0, pub, signature, false;
    }
    let id = ((id_bytes[0] as u32) << 16) | ((id_bytes[1] as u32) << 8) |
             id_bytes[2];
    for i in 32 { pub[i] = value[i]; }
    if node_tag(tree, node) == "skey" {
        let signature_node = node_child(tree, node, "signature");
        if signature_node < 0 { return 0, pub, signature, false; }
        let sig, sig_ok = node_content(tree, signature_node);
        if !sig_ok || sig.len != 64 { return 0, pub, signature, false; }
        for i in 64 { signature[i] = sig[i]; }
    }
    return id, pub, signature, true;
}

fn parse_prekey_bundle(tree: BinaryNodeTree&, user_node: i64,
                       device_id: u16) -> PreKeyBundle, bool {
    var bundle = empty_prekey_bundle();
    bundle.device_id = device_id;
    if node_child(tree, user_node, "error") >= 0 { return bundle, false; }
    let registration_node = node_child(tree, user_node, "registration");
    if registration_node < 0 { return bundle, false; }
    let registration, registration_ok =
        node_content(tree, registration_node);
    if !registration_ok || registration.len != 4 { return bundle, false; }
    bundle.registration_id =
        ((registration[0] as u32) << 24) |
        ((registration[1] as u32) << 16) |
        ((registration[2] as u32) << 8) | registration[3];
    var keys_node = node_child(tree, user_node, "keys");
    if keys_node < 0 { keys_node = user_node; }
    let identity_node = node_child(tree, keys_node, "identity");
    if identity_node < 0 { return bundle, false; }
    let identity, identity_ok = node_content(tree, identity_node);
    if !identity_ok || identity.len != 32 { return bundle, false; }
    for i in 32 { bundle.identity_pub[i] = identity[i]; }
    let prekey_node = node_child(tree, keys_node, "key");
    if prekey_node >= 0 {
        let prekey_id, prekey_pub, _, prekey_ok =
            parse_prekey_node(tree, prekey_node);
        if !prekey_ok { return bundle, false; }
        bundle.has_prekey = true;
        bundle.prekey_id = prekey_id;
        bundle.prekey_pub = prekey_pub;
    }
    let signed_node = node_child(tree, keys_node, "skey");
    let signed_id, signed_pub, signed_sig, signed_ok =
        parse_prekey_node(tree, signed_node);
    if !signed_ok { return bundle, false; }
    bundle.signed_prekey_id = signed_id;
    bundle.signed_prekey_pub = signed_pub;
    bundle.signed_prekey_sig = signed_sig;
    return bundle, true;
}

