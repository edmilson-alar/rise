package mz.rise.core.platform.api.security;

import static mz.rise.core.platform.api.security.Scope.ALL;
import static mz.rise.core.platform.api.security.Scope.LIMIT;
import static mz.rise.core.platform.api.security.Scope.MERCHANT;
import static mz.rise.core.platform.api.security.Scope.NONE;
import static mz.rise.core.platform.api.security.Scope.OWN;
import static mz.rise.core.platform.api.security.Scope.STORES;

import java.util.EnumMap;
import java.util.Map;

/**
 * The Permissions matrix, defined once as data (NFR-1, BR-5). Each permission lists its
 * scope for every role in {@link Role} order:
 * guest, customer, courier, store staff, store manager, merchant owner,
 * operations agent, finance officer, platform admin.
 *
 * <p>Endpoints declare the permission they need with {@link RequiresPermission}; the scope
 * then limits which records a query returns ({@link CallerScope#scopeFor(Permission)}).
 * Notes kept from the matrix: a courier's OWN on orders and delivery steps means the
 * deliveries assigned to them; a store manager manages store staff only; an operations
 * agent may override delivery steps with a reason; LIMIT on refunds is the agent refund
 * limit setting.
 */
public enum Permission {

    // ------------------------------------------------- customer-facing
    //                         G     Cu    Co    SS      SM      MO        OA    FO    PA
    CATALOG_BROWSE(            ALL,  ALL,  NONE, NONE,   NONE,   NONE,     ALL,  ALL,  ALL),
    CART_MANAGE(               OWN,  OWN,  NONE, NONE,   NONE,   NONE,     NONE, NONE, NONE),
    CHECKOUT(                  NONE, OWN,  NONE, NONE,   NONE,   NONE,     NONE, NONE, NONE),
    ORDER_CANCEL_BEFORE_ACCEPT(NONE, OWN,  NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    ORDER_VIEW(                NONE, OWN,  OWN,  STORES, STORES, MERCHANT, ALL,  ALL,  ALL),
    SUPPORT_CASE_OPEN(         NONE, OWN,  OWN,  STORES, STORES, MERCHANT, ALL,  NONE, ALL),
    RATING_SUBMIT(             NONE, OWN,  NONE, NONE,   NONE,   NONE,     NONE, NONE, NONE),
    PROFILE_MANAGE(            NONE, OWN,  OWN,  OWN,    OWN,    OWN,      OWN,  OWN,  OWN),
    ACCOUNT_DELETE_OWN(        NONE, OWN,  NONE, NONE,   NONE,   NONE,     NONE, NONE, NONE),

    // ------------------------------------------------- store and catalog
    //                         G     Cu    Co    SS      SM      MO        OA    FO    PA
    ORDER_STORE_HANDLE(        NONE, NONE, NONE, STORES, STORES, MERCHANT, ALL,  NONE, ALL),
    ORDER_PREP_TIME_ADD(       NONE, NONE, NONE, STORES, STORES, MERCHANT, ALL,  NONE, ALL),
    PRODUCT_SOLD_OUT_MARK(     NONE, NONE, NONE, STORES, STORES, MERCHANT, ALL,  NONE, ALL),
    STORE_PAUSE(               NONE, NONE, NONE, STORES, STORES, MERCHANT, ALL,  NONE, ALL),
    CATALOG_EDIT(              NONE, NONE, NONE, NONE,   STORES, MERCHANT, ALL,  NONE, ALL),
    STORE_HOURS_EDIT(          NONE, NONE, NONE, NONE,   STORES, MERCHANT, ALL,  NONE, ALL),
    STORE_PROFILE_EDIT(        NONE, NONE, NONE, NONE,   STORES, MERCHANT, ALL,  NONE, ALL),
    STORE_DELIVERY_TERMS_CHANGE(NONE, NONE, NONE, NONE,  NONE,   NONE,     NONE, NONE, ALL),
    MERCHANT_USERS_MANAGE(     NONE, NONE, NONE, NONE,   STORES, MERCHANT, NONE, NONE, ALL),
    STORE_REPORTS_VIEW(        NONE, NONE, NONE, NONE,   STORES, MERCHANT, ALL,  ALL,  ALL),
    SETTLEMENTS_VIEW(          NONE, NONE, NONE, NONE,   NONE,   MERCHANT, NONE, ALL,  ALL),
    MERCHANT_ONBOARD(          NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    CONTRACT_TERMS_EDIT(       NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),

    // ------------------------------------------------- courier and delivery
    //                         G     Cu    Co    SS      SM      MO        OA    FO    PA
    COURIER_AVAILABILITY_SET(  NONE, NONE, OWN,  NONE,   NONE,   NONE,     NONE, NONE, NONE),
    DELIVERY_OFFER_RESPOND(    NONE, NONE, OWN,  NONE,   NONE,   NONE,     NONE, NONE, NONE),
    DELIVERY_STEP_UPDATE(      NONE, NONE, OWN,  NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    COURIER_ASSIGN(            NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    DELIVERY_FAIL_MARK(        NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    DELIVERY_PHOTO_APPROVE(    NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    COURIER_MANAGE(            NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    CASH_DEPOSIT_RECORD(       NONE, NONE, OWN,  NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    EARNINGS_VIEW(             NONE, NONE, OWN,  NONE,   NONE,   NONE,     ALL,  ALL,  ALL),

    // ------------------------------------------------- money and platform
    //                         G     Cu    Co    SS      SM      MO        OA    FO    PA
    ORDER_CANCEL_AFTER_ACCEPT( NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    ORDER_REFUND(              NONE, NONE, NONE, NONE,   NONE,   NONE,     LIMIT, ALL, ALL),
    PAYMENT_CONFIRM_MANUAL(    NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    CUSTOMER_DEBT_WAIVE(       NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    CUSTOMER_BLOCK(            NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  NONE, ALL),
    SETTLEMENT_MANAGE(         NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    PAYMENT_RECONCILE(         NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    COMMERCIAL_TERMS_CHANGE(   NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    SETTINGS_CHANGE(           NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    PLATFORM_CONTENT_MANAGE(   NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    STAFF_MANAGE(              NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    ORDER_TERMINAL_STATUS_CHANGE(NONE, NONE, NONE, NONE, NONE,   NONE,     NONE, NONE, ALL),
    AUDIT_VIEW(                NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, ALL,  ALL),
    CUSTOMER_DATA_DELETE(      NONE, NONE, NONE, NONE,   NONE,   NONE,     NONE, NONE, ALL),
    REPORTS_VIEW(              NONE, NONE, NONE, NONE,   NONE,   NONE,     ALL,  ALL,  ALL);

    private final Map<Role, Scope> scopes = new EnumMap<>(Role.class);

    Permission(Scope... byRole) {
        Role[] roles = Role.values();
        if (byRole.length != roles.length) {
            throw new IllegalStateException(name() + " must give a scope for every role");
        }
        for (int i = 0; i < roles.length; i++) {
            scopes.put(roles[i], byRole[i]);
        }
    }

    public Scope scopeFor(Role role) {
        return scopes.get(role);
    }

    public boolean allows(Role role) {
        return scopeFor(role).allowed();
    }
}
