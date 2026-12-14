# Level 9.16 — Keymaster 4.0 (Kinibi)

**Log:** `logs/level9.16/keymaster/02-km4-device.txt`

| Camada | Evidência | Classificação |
|--------|-----------|---------------|
| Processo | `android.hardware.keymaster@4.0-service.trustonic` running (pid estável) | **PASS** |
| `keymaster_ver` | `4.x` | **PASS** |
| Libs | `libMcClient`, `android.hardware.keymaster@4.0.so`, `libkeymaster4support` mapeadas | **PASS** |
| TA SWd | `teeKeyMaster4` / API 4 no tee_log | **PASS** |
| VINTF | `android.hardware.keymaster` em `/vendor/etc/vintf/manifest.xml` | **PASS** |
| HIDL registry (`lshal`) | ferramenta ausente na recovery | **INCONCLUSIVE** |
| Operação KM (get/attest/…) | não executada (proibido gerar/alterar chaves) | **INCONCLUSIVE** |
| MCP res4 após KM | 0 nos 3 ciclos | **PASS** |
| Restart loop KM | não observado | **PASS** |

Gatekeeper: processo running + TA `tlTeeGatekeeper` — suporte, sem teste de verify.

**Conclusão:** KM4 **presente e acoplado ao TEE**; funcionalidade de API **não comprovada** sem chamada não destrutiva dedicada.
