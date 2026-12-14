# Level 9.12 — Análise SFS4

## Evidência disponível

| Fonte | Resultado |
|-------|-----------|
| Host file pós-stock | Magic ASCII **`SFS4`** nos primeiros 4 bytes |
| `mcDriverDaemon` strings | `Store_%1X.tf`, `--Px PARTITION`, **sem** string `SFS4` |
| `libMcClient.so` | sem `SFS4` |
| Headers/docs no workspace | **nenhum** layout SFS4 documentado |

## Interpretação (níveis)

1. **Strings/host:** ficheiro de partição segura no path `--P1` parece contentor **SFS** (Secure File System) versão **4** no magic.  
2. **Estático NWd:** formatação/validação profunda provavelmente no **Secure World**, não no daemon userspace.  
3. **Não comprovado:** offsets de tamanho, checksums, records, EOF markers.

## Política L9.12

Parser em modo **diagnóstico**:

- reconhece magic `SFS4`;
- aplica limites de tamanho **observados** (min 4096, max 65536, align 512);
- **não** declara estrutura válida / secure storage válido;
- `store_struct=diag_sfs4_magic`.

Magic sozinho **não** autoriza escrita nem claims de TEE.
