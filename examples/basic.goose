import signal from "../";

fn main() {
    print(signal::library_name(), " ", signal::library_version());
    let alice, alice_ok = signal::new_device_identity();
    let bob, bob_ok = signal::new_device_identity();
    assert(alice_ok && bob_ok);
    var alice_store = signal::SignalStore {};
    var bob_store = signal::SignalStore {};
    let generated, generated_ok =
        signal::signal_generate_prekeys(bob_store, 5);
    assert(generated_ok && generated == 5);
    var bundle = signal::empty_prekey_bundle();
    bundle.registration_id = bob.registration_id;
    bundle.signed_prekey_id = bob.signed_prekey_id;
    bundle.signed_prekey_pub = bob.signed_prekey.pub;
    bundle.signed_prekey_sig = bob.signed_prekey_sig;
    bundle.identity_pub = bob.identity.pub;
    bundle.has_prekey = true;
    bundle.prekey_id = bob_store.prekeys[0].id;
    bundle.prekey_pub = bob_store.prekeys[0].key_pair.pub;
    let bob_jid = signal::new_jid("222222222222222", "lid");
    let alice_jid = signal::new_jid("111111111111111", "lid");
    assert(signal::signal_process_bundle(
        alice_store, alice, bob_jid, bundle));
    let index = signal::signal_session_for_jid(alice_store, bob_jid);
    let padded, pad_ok = signal::wa_pad_message(
        signal::wa_text_message_bytes("halo dari signal"));
    assert(pad_ok);
    let content, is_prekey, encrypt_ok = signal::signal_encrypt(
        alice_store.sessions[index], alice, padded);
    assert(encrypt_ok && is_prekey);
    let decrypted, decrypt_ok = signal::decrypt_enc_node(
        bob_store, bob, alice_jid, "pkmsg", content);
    assert(decrypt_ok);
    let plaintext, unpad_ok = signal::wa_unpad_message(decrypted);
    assert(unpad_ok);
    let text, text_ok = signal::wa_parse_text_message(plaintext);
    assert(text_ok);
    print("decrypted: ", text);
}
