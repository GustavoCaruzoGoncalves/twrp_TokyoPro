# Level 9.6 — RPMB (trilha separada)

## Policy

Without writing, provisioning or changing keys in this step (nor in the RO validation of persist).

## L9.5 (contexto)

- Falhas MCP partilhadas com o ecossistema TEE.
- With stable daemon, RPMB reached `mc ret=0` while KM remained in res 4.
- Do not use PRMB success as Keymaster proof.

## L9.6

No specific RPMB code change.
Reassessment of GP sessions is for post-flash approved runtime, still in observation mode.
