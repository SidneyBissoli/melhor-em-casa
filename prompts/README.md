# Prompts

Opening prompt of each working session, numbered by order of use.

- **chat**: a conversation in the Claude app. It runs the searches, reviews what Claude Code delivers, drafts the replies the author sends back and prepares the registration.
- **code**: Claude Code, which runs on the author's machine (R, git).

| File | Sent to | Session | Former name |
|---|---|---|---|
| `01_chat_passo1_buscas.md` | chat | Step 1: searches meant to refute the project | `prompt_passo1.md` |
| `02_code_passo2_adocao_cnes.md` | code | Step 2: adoption series from the CNES team files | `prompt_passo2.md` |
| `03_code_repositorio.md` | code | Creation of this repository | `prompt_repo_github.md` |
| `04_code_passo4_simulacoes.md` | code | Step 4: spillover estimator and coverage simulations | `prompt_passo4_simulacoes.md` |
| `05_chat_avaliacao_passo4_e_registro.md` | chat | Review of step 4, revision of the registration form, registration | — |
| `06_code_passo4b_desconto_completo.md` | code | Step 4b: complete spillover discount and six added coverage scenarios | — |

Notes:

- The files are kept as they were sent. File names cited inside them, and in the working documents in `docs/`, are the names in use at the time: the former names above, and, before 12 December 2026, documents in the project root and step 0 under the name "etapa 1".
- Only opening prompts are kept. Step 0 has no prompt file in the repository. Step 3 (the fixed definitions) had no opening prompt: it was conducted by successive review messages.
- The follow-up messages exchanged within each session (the review of each delivery and the author's decisions) are not in the repository. The decisions they led to are recorded in the working documents.
