namespace signal;

fn decrypt_enc_node(store: SignalStore&, device: DeviceIdentity,
                    sender: JID, enc_type: u8[:], content: u8[:])
    -> u8[>..], bool {
    var out: u8[>..] = [];
    let index = signal_session_for_jid(store, sender);
    let previous = store.sessions[index];
    if enc_type == "pkmsg" {
        let parsed, parsed_ok = signal_parse_prekey_message(content);
        if !parsed_ok { return out, false; }
        let same_session = previous.established &&
            previous.sender_base_pub == parsed.base_pub &&
            previous.remote_identity_pub == parsed.identity_pub;
        var consumed_prekey: i64 = -1;
        if !same_session {
            let consumed, process_ok = signal_process_prekey_message(
                store, device, sender, parsed.identity_pub, parsed.base_pub,
                parsed.signed_prekey_id, parsed.has_prekey,
                parsed.prekey_id, parsed.registration_id);
            if !process_ok {
                store.sessions[index] = previous;
                return out, false;
            }
            consumed_prekey = consumed;
        }
        var inner = ParsedSignalMessage {
            ratchet_pub: [0; 32], counter: 0, previous_counter: 0,
            ciphertext:  [], mac: [0; 8], without_mac: [],
        };
        let inner_ok = signal_parse_message(parsed.message, inner);
        if !inner_ok {
            store.sessions[index] = previous;
            return out, false;
        }
        let plaintext, decrypt_ok = signal_decrypt_message(
            store.sessions[index], device, inner);
        if !decrypt_ok {
            store.sessions[index] = previous;
            return out, false;
        }
        if consumed_prekey >= 0 {
            signal_remove_prekey(store, consumed_prekey as u32);
        }
        out.append(plaintext);
        return out, true;
    }
    if enc_type == "msg" {
        if !previous.established { return out, false; }
        var parsed = ParsedSignalMessage {
            ratchet_pub: [0; 32], counter: 0, previous_counter: 0,
            ciphertext:  [], mac: [0; 8], without_mac: [],
        };
        let parsed_ok = signal_parse_message(content, parsed);
        if !parsed_ok { return out, false; }
        let plaintext, decrypt_ok = signal_decrypt_message(
            store.sessions[index], device, parsed);
        if !decrypt_ok { return out, false; }
        out.append(plaintext);
        return out, true;
    }
    return out, false;
}
