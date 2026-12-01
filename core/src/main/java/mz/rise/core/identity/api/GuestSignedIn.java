package mz.rise.core.identity.api;

import java.time.Instant;
import java.util.UUID;

/**
 * Published when a guest signs in or registers (POST /auth/code/verify with a guestToken),
 * so what the guest built moves to the account (CUS-2, BR-3).
 *
 * <p>Handlers to come: the customers module (Sprint 4) moves the guest's addresses to
 * {@code userId}; the ordering module (Sprint 5) moves the guest's carts, merging lines when
 * the account already has a cart for the same store. Both should listen with
 * {@code @ApplicationModuleListener} and be idempotent (the event may be delivered again).
 *
 * @param guestId the guest id from the guest token (POST /auth/guest)
 * @param userId  the account the guest signed in to
 * @param at      when the sign-in happened
 */
public record GuestSignedIn(UUID guestId, UUID userId, Instant at) {
}
