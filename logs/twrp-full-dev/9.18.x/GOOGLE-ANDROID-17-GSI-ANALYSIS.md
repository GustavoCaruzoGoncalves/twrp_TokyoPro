# GOOGLE-ANDROID-17-GSI-ANALYSIS

## Fonte oficial

- Release notes: https://developer.android.com/about/versions/17/gsi-release-notes  
- Get GSI: https://developer.android.com/about/versions/17/get  
- URL CDN confirmada:  
  `https://dl.google.com/developers/android/cinnamonbun/images/gsi/gsi_gms_arm64-exp-CP2A.260605.012-15430684-b7b01227.zip`

## Versão utilizada (não a DP11 citada no briefing)

O nome `gsi_gms_arm64-exp-DP11.261109.008.A1-...` **não** aparece na página oficial actual.  
A variante **ARM64 + GMS** publicada é:

| Campo | Valor |
|---|---|
| Ficheiro | `gsi_gms_arm64-exp-CP2A.260605.012-15430684-b7b01227.zip` |
| SHA-256 | `b7b012273f66b8c28f551ece383dda4d1cb753abe9a08c92fcc818a734fc2460` |
| Tamanho ZIP | 1840211162 bytes (~1.75 GiB) |
| Android | 17 |
| Build ID | CP2A.260605.012 |
| Incremental | 15430684 |
| SDK | 37 |
| Security patch | 2026-06-05 |
| Fingerprint | `google/generic_system_google/generic:17/CP2A.260605.012/15430684:user/release-keys` |
| ABI | arm64-v8a (+ 32-bit list) |
| Treble | `ro.treble.enabled=true` |

## Conteúdo do ZIP

| Ficheiro | Tamanho | Notas |
|---|---|---|
| `system.img` | 3721011200 | raw ext4 (magic 0xEF53 @ 1080); deflate no ZIP |
| `vbmeta.img` | 4096 | AVB |
| `build.prop` | 5675 | metadados |

**Não contém** `META-INF/.../update-binary`, `updater-script` nem `payload.bin`.

## Classificação

**ZIP de distribuição / imagem fastboot-oriented**, **não** pacote instalador TWRP.

Cópia imutável: `artifacts/gsi-immutable/` (modo read-only).
