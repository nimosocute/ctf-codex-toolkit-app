# CTF Navigation Logic

Use this reference when the solve is stalled, crosses categories, or presents a noisy decoy.

## Contextual Surface Expansion

Build endpoint candidates from observed route families and application nouns rather than source strings alone.

1. Extract the common path prefix, nearby nouns, response vocabulary, cookie names, and protocol actions.
2. Generate semantic siblings: create, mint, forge, issue, sign, verify, relay, import, export, grant, claim, submit, sync, debug.
3. Keep observed routes in the control set.
4. Cap the first pass at 20 to 40 candidates.
5. Define an oracle before running: status class, body length/hash, redirect, header, timing band, or state change.
6. Save each response binary-safe and compare clusters.
7. Escalate to `ffuf`, `feroxbuster`, or another broader tool only when the first pass produces a useful oracle.

A small bounded candidate matrix with an oracle is not broad brute force.

## Binary Semantics

Never infer format only from how another token looked.

1. Record sample lengths, entropy, null-byte count, first bytes, and repeating blocks.
2. Compare at least two valid samples byte by byte.
3. Map changing offsets and constant regions.
4. Check 2-, 4-, 8-, 16-, and 32-byte alignment.
5. Test endianness and integer width for candidate fields.
6. Patch one field or byte at a time and record the server response.
7. Distinguish parser rejection, authentication rejection, and semantic rejection.

Null bytes, fixed lengths, aligned changes, and constant-stride records favor a struct or block format over JSON text.

## Verifier Matrix

When a cryptographic primitive becomes available, construct a matrix instead of testing only the obvious flag endpoint.

Vary one axis at a time:

- Original versus forged packet.
- Same versus new session.
- Same versus changed client public key.
- Observed endpoint versus semantic sibling.
- Original versus patched binary field.
- Direct endpoint versus relay/forge/import service.

Track response status, body hash, headers, state changes, and any new artifact. A recovered GHASH key, nonce reuse, signature forgery, or MAC bypass is a capability; enumerate every component that may consume that capability.

## Rabbit-Hole Audit

Audit after roughly 20 percent of the available effort or after several tests with unchanged evidence.

Continue only if the path produced at least one of:

- New data or artifact.
- A reproducible state change.
- A stronger exploit primitive.
- A discriminator between hypotheses.
- A direct step toward a verifier or flag.

Otherwise mark the path `STUCK`, write why in `solve_log.md`, add a `Do Not Repeat` note, and revisit:

- Hidden siblings of known routes.
- Assumed text formats that may be binary.
- Cross-service consumers of an existing primitive.
- A simpler explanation such as decorated echo behavior.

Complex Hex output and a talkative state machine are not evidence of progress by themselves.
