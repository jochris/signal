# signal

Implementasi Signal protocol dalam bahasa
[Goose](https://github.com/aardappel/goose), diekstrak dari
[goose-wa](https://github.com/jochris/goose-wa) jadi library mandiri.
Namespace-nya `signal`, tanpa dependensi transport WhatsApp: yang
tinggal murni kriptografi, sesi, sender key, prekey bundle, dan store.

## Fitur

| Fitur | Keterangan |
| --- | --- |
| X25519, XEdDSA | Key pair, sign, verify |
| AES-GCM, AES-CBC, AES-CTR | Enkripsi simetris |
| HKDF, PBKDF2, SHA | Turunan kunci dan hash |
| Sesi Signal | X3DH lewat prekey bundle, double ratchet |
| Pesan prekey | `pkmsg` dan `msg`, termasuk out-of-order dan tamper reject |
| Sender key | Enkripsi grup, distribusi, replay reject |
| Prekey | Generate, parse bundle dari binary node |
| Store | Sesi, prekey, sender key, privacy token, simpan dan muat file |
| Identitas device | Identity, noise, signed prekey |

## Instalasi

Goose belum punya package manager, jadi pakai repo ini sebagai
dependensi lokal: clone repo, lalu import foldernya dari program Goose
kamu dengan path relatif ke folder `signal`.

- Example: `examples/basic.goose`
- Implementation: `signal.goose`

## Quickstart

1. Buat identitas device untuk tiap pihak.
   - Implementation: `store/identity.goose` line 36
2. Generate prekey pihak penerima dan susun prekey bundle-nya.
   - Implementation: `crypto/signal_session.goose` line 335
3. Proses bundle di pihak pengirim untuk membuka sesi.
   - Implementation: `crypto/signal_session.goose` line 221
4. Enkripsi pesan pertama, hasilnya pesan prekey.
   - Implementation: `crypto/signal_message.goose` line 157
5. Dekripsi di penerima lewat jalur `pkmsg`, pesan berikutnya `msg`.
   - Implementation: `crypto/decrypt.goose` line 3

Contoh lengkap yang bisa langsung dijalankan ada di
`examples/basic.goose`: dua identitas, bundle, enkripsi, dekripsi,
dan teks hasil dekripsi dicetak.

## API reference

### Config dan versi

- `library_name`, `library_version`: nama dan versi library.
  - Implementation: `config.goose`
- `default_config`, `config_normalize`, `config_is_valid`: default
  store path dan jumlah prekey.
  - Implementation: `config.goose`

### Crypto

- `new_key_pair`: key pair X25519 baru.
  - Implementation: `crypto/crypto.goose` line 81
- `xeddsa_sign`, `xeddsa_verify`: tanda tangan XEdDSA.
  - Implementation: `crypto/crypto.goose` line 423
- `aes_gcm_encrypt`, `aes_gcm_decrypt`, `aes_cbc_encrypt`,
  `aes_cbc_decrypt`, `aes_ctr_xor`: enkripsi simetris.
  - Implementation: `crypto/crypto.goose`
- `hkdf_sha`, `pbkdf`, `sha`: turunan kunci dan hash.
  - Implementation: `crypto/crypto.goose`

### Sesi dan pesan

- `signal_process_bundle`: buka sesi dari prekey bundle lawan.
  - Implementation: `crypto/signal_session.goose` line 221
- `signal_generate_prekeys`: generate prekey ke store.
  - Implementation: `crypto/signal_session.goose` line 335
- `signal_encrypt`: enkripsi ke sesi yang sudah terbuka.
  - Implementation: `crypto/signal_message.goose` line 157
- `decrypt_enc_node`: dekripsi `pkmsg` dan `msg`, sesi lama
  dipulihkan kalau dekripsi gagal.
  - Implementation: `crypto/decrypt.goose` line 3
- `wa_pad_message`, `wa_unpad_message`, `wa_text_message_bytes`,
  `wa_parse_text_message`: padding dan bungkus teks gaya WhatsApp.
  - Implementation: `crypto/signal_message.goose`

### Sender key

- `sender_key_ensure_own`: siapkan sender key sendiri untuk grup.
  - Implementation: `crypto/sender_key.goose`
- `sender_key_encrypt`: enkripsi pesan grup.
  - Implementation: `crypto/sender_key.goose` line 251
- `sender_key_decrypt`: dekripsi pesan grup, replay ditolak.
  - Implementation: `crypto/sender_key.goose` line 369
- `sender_key_process_distribution`: terima distribusi sender key.
  - Implementation: `crypto/sender_key.goose`

### Prekey bundle

- `empty_prekey_bundle`: bundle kosong untuk diisi manual.
  - Implementation: `crypto/prekeys.goose`
- `add_prekey_node`: tulis node prekey ke binary node tree.
  - Implementation: `crypto/prekeys.goose`
- `parse_prekey_bundle`: baca bundle dari binary node tree.
  - Implementation: `crypto/prekeys.goose` line 67

### Store

- `new_device_identity`: identitas device baru.
  - Implementation: `store/identity.goose` line 36
- `save_signal_store`, `load_signal_store`: simpan dan muat store.
  - Implementation: `store/signal_store.goose` line 307
- `signal_store_bytes`, `signal_store_from_bytes`: serialisasi store,
  format lama tetap kebaca.
  - Implementation: `store/signal_store.goose`
- `store_has_session`, `store_delete_session`,
  `store_prekey_count`, `store_sender_key_count`: kelola isi store.
  - Implementation: `store/session.goose`, `store/prekey.goose`,
    `store/sender_key.goose`

### Types

- `JID`, `new_jid`, `new_user_jid`, `with_device`, `parse_jid`:
  alamat Signal gaya WhatsApp.
  - Implementation: `types/jid.goose`
- `BinaryNodeTree`, `binary_node_add`, `node_child`,
  `node_attribute`: pohon binary node untuk bundle.
  - Implementation: `types/node.goose`, `types/node_query.goose`
- `proto_field_bytes`, `proto_find_bytes`: protobuf minimal.
  - Implementation: `types/protobuf.goose`

## Struktur project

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

## Test

| Test | Cakupan |
| --- | --- |
| `test/crypto_test.goose` | Vektor AES, HKDF, PBKDF2, SHA, XEdDSA |
| `test/signal_test.goose` | Sesi dua arah, out-of-order, tamper, reload store, bundle |
| `test/sender_key_test.goose` | Grup, distribusi, replay, tamper, reload store |

Jalankan tiap file test dengan `goose run` dari root repo.

## Catatan

- Library ini hasil ekstraksi dari goose-wa, jadi format pesan dan
  store-nya kompatibel dengan yang dipakai goose-wa.
- Fungsi transport WhatsApp seperti upload dan fetch prekey lewat IQ
  tidak ikut, itu tetap di goose-wa.
- File store berisi kunci privat, jangan commit dan jangan dibagikan.
