# signal

A Signal protocol implementation in the
[Goose](https://github.com/aardappel/goose) language, extracted from
[goose-wa](https://github.com/jochris/goose-wa) as a standalone library.
Its namespace is `signal`, with no WhatsApp transport dependencies: what
remains is pure cryptography, sessions, sender keys, prekey bundles, and
the store.

## Features

| Feature | Description |
| --- | --- |
| X25519, XEdDSA | Key pairs, signing, verification |
| AES-GCM, AES-CBC, AES-CTR | Symmetric encryption |
| HKDF, PBKDF2, SHA | Key derivation and hashing |
| Signal sessions | X3DH via prekey bundles, double ratchet |
| Prekey messages | `pkmsg` and `msg`, including out-of-order delivery and tamper rejection |
| Sender keys | Group encryption, distribution, replay rejection |
| Prekeys | Generation, parsing bundles from binary nodes |
| Store | Sessions, prekeys, sender keys, privacy tokens, save and load to file |
| Device identity | Identity, noise, signed prekey |

## Installation

Goose does not have a package manager yet, so use this repository as a
local dependency: clone the repository, then import its folder from your
Goose program using a relative path to the `signal` folder.

- Example: `examples/basic.goose`
- Implementation: `signal.goose`

## Quickstart

1. Create a device identity for each party.
   - Implementation: `store/identity.goose` line 36
2. Generate the recipient's prekeys and assemble their prekey bundle.
   - Implementation: `crypto/signal_session.goose` line 335
3. Process the bundle on the sender's side to open a session.
   - Implementation: `crypto/signal_session.goose` line 221
4. Encrypt the first message; the result is a prekey message.
   - Implementation: `crypto/signal_message.goose` line 157
5. Decrypt on the recipient's side via the `pkmsg` path; subsequent
   messages use `msg`.
   - Implementation: `crypto/decrypt.goose` line 3

A complete runnable example is in `examples/basic.goose`: two identities,
a bundle, encryption, decryption, and the decrypted text printed out.

## API reference

### Config and version

- `library_name`, `library_version`: the library name and version.
  - Implementation: `config.goose`
- `default_config`, `config_normalize`, `config_is_valid`: the default
  store path and prekey count.
  - Implementation: `config.goose`

### Crypto

- `new_key_pair`: a new X25519 key pair.
  - Implementation: `crypto/crypto.goose` line 81
- `xeddsa_sign`, `xeddsa_verify`: XEdDSA signatures.
  - Implementation: `crypto/crypto.goose` line 423
- `aes_gcm_encrypt`, `aes_gcm_decrypt`, `aes_cbc_encrypt`,
  `aes_cbc_decrypt`, `aes_ctr_xor`: symmetric encryption.
  - Implementation: `crypto/crypto.goose`
- `hkdf_sha`, `pbkdf`, `sha`: key derivation and hashing.
  - Implementation: `crypto/crypto.goose`

### Sessions and messages

- `signal_process_bundle`: open a session from the other party's prekey
  bundle.
  - Implementation: `crypto/signal_session.goose` line 221
- `signal_generate_prekeys`: generate prekeys into the store.
  - Implementation: `crypto/signal_session.goose` line 335
- `signal_encrypt`: encrypt to an already open session.
  - Implementation: `crypto/signal_message.goose` line 157
- `decrypt_enc_node`: decrypt `pkmsg` and `msg`; the previous session is
  restored if decryption fails.
  - Implementation: `crypto/decrypt.goose` line 3
- `wa_pad_message`, `wa_unpad_message`, `wa_text_message_bytes`,
  `wa_parse_text_message`: WhatsApp-style padding and text wrapping.
  - Implementation: `crypto/signal_message.goose`

### Sender keys

- `sender_key_ensure_own`: prepare your own sender key for a group.
  - Implementation: `crypto/sender_key.goose`
- `sender_key_encrypt`: encrypt a group message.
  - Implementation: `crypto/sender_key.goose` line 251
- `sender_key_decrypt`: decrypt a group message; replays are rejected.
  - Implementation: `crypto/sender_key.goose` line 369
- `sender_key_process_distribution`: receive a sender key distribution.
  - Implementation: `crypto/sender_key.goose`

### Prekey bundles

- `empty_prekey_bundle`: an empty bundle to fill in manually.
  - Implementation: `crypto/prekeys.goose`
- `add_prekey_node`: write a prekey node into a binary node tree.
  - Implementation: `crypto/prekeys.goose`
- `parse_prekey_bundle`: read a bundle from a binary node tree.
  - Implementation: `crypto/prekeys.goose` line 67

### Store

- `new_device_identity`: a new device identity.
  - Implementation: `store/identity.goose` line 36
- `save_signal_store`, `load_signal_store`: save and load the store.
  - Implementation: `store/signal_store.goose` line 307
- `signal_store_bytes`, `signal_store_from_bytes`: store serialization;
  the old format remains readable.
  - Implementation: `store/signal_store.goose`
- `store_has_session`, `store_delete_session`,
  `store_prekey_count`, `store_sender_key_count`: manage store contents.
  - Implementation: `store/session.goose`, `store/prekey.goose`,
    `store/sender_key.goose`

### Types

- `JID`, `new_jid`, `new_user_jid`, `with_device`, `parse_jid`:
  WhatsApp-style Signal addresses.
  - Implementation: `types/jid.goose`
- `BinaryNodeTree`, `binary_node_add`, `node_child`,
  `node_attribute`: the binary node tree used for bundles.
  - Implementation: `types/node.goose`, `types/node_query.goose`
- `proto_field_bytes`, `proto_find_bytes`: minimal protobuf helpers.
  - Implementation: `types/protobuf.goose`

## Project structure

```text
signal/
├── config.goose
├── signal.goose
├── crypto/
│   ├── crypto.goose
│   ├── decrypt.goose
│   ├── prekeys.goose
│   ├── sender_key.goose
│   ├── signal_message.goose
│   └── signal_session.goose
├── examples/
│   └── basic.goose
├── store/
│   ├── identity.goose
│   ├── prekey.goose
│   ├── sender_key.goose
│   ├── session.goose
│   └── signal_store.goose
├── test/
│   ├── crypto_test.goose
│   ├── sender_key_test.goose
│   └── signal_test.goose
└── types/
    ├── jid.goose
    ├── node.goose
    ├── node_query.goose
    └── protobuf.goose
```

## Tests

| Test | Coverage |
| --- | --- |
| `test/crypto_test.goose` | AES, HKDF, PBKDF2, SHA, and XEdDSA vectors |
| `test/signal_test.goose` | Two-way sessions, out-of-order delivery, tampering, store reload, bundles |
| `test/sender_key_test.goose` | Groups, distribution, replay, tampering, store reload |

Run each test file with `goose run` from the repository root.

## Notes

- This library was extracted from goose-wa, so its message and store
  formats are compatible with the ones goose-wa uses.
- WhatsApp transport functions such as uploading and fetching prekeys
  over IQ are not included; those remain in goose-wa.
- Store files contain private keys; do not commit or share them.
