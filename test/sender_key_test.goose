import signal from "../";
import os;


fn encrypt_group_text(store: signal::SignalStore&, group: u8[:],
                      own: signal::JID, text: u8[:]) -> u8[>..] {
    let padded, pad_ok =
        signal::wa_pad_message(signal::wa_text_message_bytes(text));
    assert(pad_ok);
    let content, encrypt_ok =
        signal::sender_key_encrypt(store, group, own, padded);
    assert(encrypt_ok);
    return content;
}

fn decrypt_group_text(store: signal::SignalStore&, group: u8[:],
                      sender: signal::JID, content: u8[:])
    -> u8[>..], bool {
    let padded, decrypt_ok =
        signal::sender_key_decrypt(store, group, sender, content);
    if !decrypt_ok { return [], false; }
    let plaintext, unpad_ok = signal::wa_unpad_message(padded);
    assert(unpad_ok);
    return signal::wa_parse_text_message(plaintext);
}

fn main() {
    let group = "120363000000000000@g.us";
    let alice = signal::with_device(
        signal::new_jid("111111111111111", "lid"), 3);
    let bob = signal::with_device(
        signal::new_jid("222222222222222", "lid"), 0);
    var alice_store = signal::SignalStore {};
    var bob_store = signal::SignalStore {};

    let record = signal::sender_key_ensure_own(alice_store, group, alice);
    assert(record >= 0);
    let zeroth = encrypt_group_text(alice_store, group, alice, "nol");
    let distribution = signal::wa_sender_key_distribution_bytes(
        group,
        signal::sender_key_distribution_bytes(
            alice_store.sender_keys[record].states[0]));

    let axolotl, inside_group, distribution_ok =
        signal::wa_parse_sender_key_distribution(distribution);
    assert(distribution_ok && inside_group == group);
    assert(signal::sender_key_process_distribution(
        bob_store, group, alice, axolotl));

    let _, zeroth_ok = decrypt_group_text(bob_store, group, alice, zeroth);
    assert(!zeroth_ok);

    let first = encrypt_group_text(alice_store, group, alice, "satu");
    let first_text, first_ok =
        decrypt_group_text(bob_store, group, alice, first);
    assert(first_ok && first_text == "satu");

    let second = encrypt_group_text(alice_store, group, alice, "dua");
    let third = encrypt_group_text(alice_store, group, alice, "tiga");
    let third_text, third_ok =
        decrypt_group_text(bob_store, group, alice, third);
    assert(third_ok && third_text == "tiga");
    let second_text, second_ok =
        decrypt_group_text(bob_store, group, alice, second);
    assert(second_ok && second_text == "dua");
    let _, replay_ok = decrypt_group_text(bob_store, group, alice, second);
    assert(!replay_ok);

    let fourth = encrypt_group_text(alice_store, group, alice, "empat");
    var tampered: u8[>..] = [];
    tampered.append(fourth);
    tampered[tampered.len - 1] = tampered[tampered.len - 1] ^ 1;
    let _, tamper_ok = decrypt_group_text(bob_store, group, alice, tampered);
    assert(!tamper_ok);
    let fourth_text, fourth_ok =
        decrypt_group_text(bob_store, group, alice, fourth);
    assert(fourth_ok && fourth_text == "empat");

    let fifth = encrypt_group_text(alice_store, group, alice, "lima");
    let _, wrong_group_ok = decrypt_group_text(
        bob_store, "999@g.us", alice, fifth);
    assert(!wrong_group_ok);
    let _, wrong_sender_ok = decrypt_group_text(
        bob_store, group, bob, fifth);
    assert(!wrong_sender_ok);

    let bob_bytes = signal::signal_store_bytes(bob_store);
    var bob_reloaded = signal::SignalStore {};
    assert(signal::signal_store_from_bytes(bob_bytes, bob_reloaded));
    assert(bob_reloaded.sender_keys.len == 1);
    let fifth_text, fifth_ok =
        decrypt_group_text(bob_reloaded, group, alice, fifth);
    assert(fifth_ok && fifth_text == "lima");

    let alice_bytes = signal::signal_store_bytes(alice_store);
    var alice_reloaded = signal::SignalStore {};
    assert(signal::signal_store_from_bytes(alice_bytes, alice_reloaded));
    let sixth = encrypt_group_text(alice_reloaded, group, alice, "enam");
    let sixth_text, sixth_ok =
        decrypt_group_text(bob_reloaded, group, alice, sixth);
    assert(sixth_ok && sixth_text == "enam");

    let seventh = encrypt_group_text(alice_reloaded, group, alice, "tujuh");
    let eighth = encrypt_group_text(alice_reloaded, group, alice, "delapan");
    let eighth_text, eighth_ok =
        decrypt_group_text(bob_reloaded, group, alice, eighth);
    assert(eighth_ok && eighth_text == "delapan");
    var bob_again = signal::SignalStore {};
    assert(signal::signal_store_from_bytes(
        signal::signal_store_bytes(bob_reloaded), bob_again));
    let seventh_text, seventh_ok =
        decrypt_group_text(bob_again, group, alice, seventh);
    assert(seventh_ok && seventh_text == "tujuh");

    var v1: u8[>..] = [];
    v1.append("GWSG");
    v1.push(1);
    v1.append([0, 0, 0, 7]);
    v1.append([0, 0]);
    v1.append([0, 0]);
    v1.append([0, 0]);
    var legacy = signal::SignalStore {};
    assert(signal::signal_store_from_bytes(v1, legacy));
    assert(legacy.next_prekey_id == 7);
    assert(legacy.sender_keys.len == 0);
    let upgraded = signal::signal_store_bytes(legacy);
    assert(upgraded[4] == 3);
    var legacy_reloaded = signal::SignalStore {};
    assert(signal::signal_store_from_bytes(upgraded, legacy_reloaded));

}
