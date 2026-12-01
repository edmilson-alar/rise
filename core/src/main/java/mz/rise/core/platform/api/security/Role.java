package mz.rise.core.platform.api.security;

import java.util.Arrays;
import java.util.Optional;

/** Roles of the Permissions matrix, in its column order. */
public enum Role {
    GUEST("guest", Audience.GUEST),
    CUSTOMER("customer", Audience.CUSTOMER),
    COURIER("courier", Audience.COURIER),
    STORE_STAFF("store-staff", Audience.MERCHANT),
    STORE_MANAGER("store-manager", Audience.MERCHANT),
    MERCHANT_OWNER("merchant-owner", Audience.MERCHANT),
    OPERATIONS_AGENT("operations-agent", Audience.STAFF),
    FINANCE_OFFICER("finance-officer", Audience.STAFF),
    PLATFORM_ADMIN("platform-admin", Audience.STAFF);

    /** Who a role belongs to; used for the path guards (/customer, /merchant, /courier, /admin). */
    public enum Audience { GUEST, CUSTOMER, COURIER, MERCHANT, STAFF }

    private final String code;
    private final Audience audience;

    Role(String code, Audience audience) {
        this.code = code;
        this.audience = audience;
    }

    public static Optional<Role> fromCode(String code) {
        return Arrays.stream(values()).filter(r -> r.code.equals(code)).findFirst();
    }

    /** The code used in the API and the database, for example {@code store-staff}. */
    public String code() {
        return code;
    }

    public Audience audience() {
        return audience;
    }

    public boolean isStaff() {
        return audience == Audience.STAFF;
    }

    public boolean isMerchant() {
        return audience == Audience.MERCHANT;
    }

    /** Store manager and store staff are limited to the stores assigned to them. */
    public boolean hasStores() {
        return this == STORE_STAFF || this == STORE_MANAGER;
    }
}
