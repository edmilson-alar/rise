package mz.rise.core.platform.api.security;

/**
 * How far a permission reaches for a role, from the Permissions matrix. Declared from the
 * narrowest to the widest, so a caller with several roles gets the widest scope.
 */
public enum Scope {
    /** Not allowed. */
    NONE,
    /** Only the caller's own records (for a courier: deliveries assigned to them). */
    OWN,
    /** Only the stores assigned to the caller. */
    STORES,
    /** Every store of the caller's merchant. */
    MERCHANT,
    /** Allowed up to an amount read from settings (for example the agent refund limit). */
    LIMIT,
    /** Everything. */
    ALL;

    public boolean allowed() {
        return this != NONE;
    }

    public Scope widest(Scope other) {
        return other.ordinal() > ordinal() ? other : this;
    }
}
