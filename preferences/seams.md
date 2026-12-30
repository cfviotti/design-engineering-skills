### Who owns the decision?

Follow one real action from its caller to its observable effects. At each boundary, name the fact or operation the owner can guarantee, the choice the caller makes, and what an existing caller gets without opting in. Follow project instructions and the agreed contract. Distinguish a promise from what happens to be true today. If the code or a new design note disagrees with the contract, show the difference.

- Start with the interface the caller actually reaches. Check the resolved version or route when it can differ from the source. Reuse a suitable operation before adding one. If the caller chose the wrong option, fix that choice.
- Keep the mechanism with the side that can guarantee it. Keep the meaning with the side that chooses it. For example, a control knows which item was activated by keyboard or pointer. The screen decides whether to open it or add it to a comparison.
- Separate a proposal from a commitment. Preserve the checks that allow an action, who can confirm it, and what happens on rejection. Permission to offer a choice does not authorize making it.
- When a capability is missing, show why the existing interface falls short. A current value may need only a query. A continuing change may need a notification. If a decision and a write must happen together, the owner can offer one operation that does both. A notification alone cannot guarantee that.
- Name a different use to test whether the mechanism stands on its own. A hypothetical caller can expose a hardcoded choice. It does not justify building an extension point.
