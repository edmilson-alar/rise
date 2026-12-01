package mz.rise.core.platform.api;

import java.util.Arrays;
import java.util.List;
import java.util.Optional;

/**
 * Registry of every configurable setting (Rules and calculations, section 10, plus the
 * Sprint 2 sign-in and app-version settings). Values are never hard-coded elsewhere:
 * read them through {@link Settings}. Money is in centavos, percentages are whole numbers.
 */
public enum SettingKey {

    // ---------------------------------------------------------------- sign-in
    AUTH_CODE_LENGTH("auth.code.length", Group.SIGN_IN, "One-time code length",
            SettingType.INTEGER, null, "4", "4", "8"),
    AUTH_CODE_VALIDITY("auth.code.validity", Group.SIGN_IN, "One-time code validity",
            SettingType.DURATION, Unit.MINUTES, "5", "1", "30"),
    AUTH_CODE_MAX_ATTEMPTS("auth.code.max-attempts", Group.SIGN_IN, "Wrong codes before the lock",
            SettingType.INTEGER, null, "3", "1", "10"),
    AUTH_CODE_LOCK("auth.code.lock", Group.SIGN_IN, "Lock after too many wrong codes",
            SettingType.DURATION, Unit.MINUTES, "5", "1", "60"),
    AUTH_CODE_MAX_REQUESTS("auth.code.max-requests", Group.SIGN_IN, "Code requests allowed per window",
            SettingType.INTEGER, null, "3", "1", "10"),
    AUTH_CODE_REQUEST_WINDOW("auth.code.request-window", Group.SIGN_IN, "Window for counting code requests",
            SettingType.DURATION, Unit.MINUTES, "15", "1", "60"),
    AUTH_CODE_RESEND_INTERVAL("auth.code.resend-interval", Group.SIGN_IN, "Wait between code requests",
            SettingType.DURATION, Unit.SECONDS, "30", "10", "300"),
    AUTH_STAFF_LOCKOUT_FAILURES("auth.staff.lockout-failures", Group.SIGN_IN,
            "Wrong staff passwords before the lock", SettingType.INTEGER, null, "5", "3", "10"),
    AUTH_STAFF_LOCKOUT_DURATION("auth.staff.lockout-duration", Group.SIGN_IN, "Staff account lock",
            SettingType.DURATION, Unit.MINUTES, "15", "1", "120"),
    AUTH_STAFF_INACTIVITY("auth.staff.inactivity", Group.SIGN_IN, "Staff sign-out after inactivity",
            SettingType.DURATION, Unit.MINUTES, "30", "5", "240"),

    // ---------------------------------------------------------------- app versions
    APP_MIN_VERSION_CUSTOMER("app.minimum-version.customer", Group.APPS, "Minimum version: Rise (customer)",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_MIN_VERSION_COURIER("app.minimum-version.courier", Group.APPS, "Minimum version: Rise Courier",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_MIN_VERSION_MERCHANT("app.minimum-version.merchant", Group.APPS, "Minimum version: Rise Merchant",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_MIN_VERSION_MERCHANT_PORTAL("app.minimum-version.merchant-portal", Group.APPS,
            "Minimum version: Merchant Portal", SettingType.VERSION, null, "0.1.0", null, null),
    APP_MIN_VERSION_ADMIN("app.minimum-version.admin", Group.APPS, "Minimum version: Rise Admin",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_LATEST_VERSION_CUSTOMER("app.latest-version.customer", Group.APPS, "Latest version: Rise (customer)",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_LATEST_VERSION_COURIER("app.latest-version.courier", Group.APPS, "Latest version: Rise Courier",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_LATEST_VERSION_MERCHANT("app.latest-version.merchant", Group.APPS, "Latest version: Rise Merchant",
            SettingType.VERSION, null, "0.1.0", null, null),
    APP_LATEST_VERSION_MERCHANT_PORTAL("app.latest-version.merchant-portal", Group.APPS,
            "Latest version: Merchant Portal", SettingType.VERSION, null, "0.1.0", null, null),
    APP_LATEST_VERSION_ADMIN("app.latest-version.admin", Group.APPS, "Latest version: Rise Admin",
            SettingType.VERSION, null, "0.1.0", null, null),

    // ---------------------------------------------------------------- dispatch
    DISPATCH_MODE("dispatch.mode", Group.DISPATCH, "Dispatch mode",
            SettingType.ENUM, null, "one-by-one", null, null, "one-by-one", "broadcast"),
    DISPATCH_OFFER_TIMEOUT("dispatch.offer-timeout", Group.DISPATCH, "Courier offer timeout",
            SettingType.DURATION, Unit.SECONDS, "45", "20", "120"),
    DISPATCH_BROADCAST_GROUP("dispatch.broadcast-group-size", Group.DISPATCH, "Couriers per broadcast",
            SettingType.INTEGER, null, "3", "2", "10"),
    DISPATCH_RADIUS_INITIAL("dispatch.search-radius.initial", Group.DISPATCH, "Courier search radius",
            SettingType.INTEGER, Unit.KM, "3", "1", "20"),
    DISPATCH_RADIUS_STEP("dispatch.search-radius.step", Group.DISPATCH, "Search radius increase per step",
            SettingType.INTEGER, Unit.KM, "1", "1", "20"),
    DISPATCH_RADIUS_MAX("dispatch.search-radius.max", Group.DISPATCH, "Maximum courier search radius",
            SettingType.INTEGER, Unit.KM, "6", "1", "20"),
    DISPATCH_LEAD_TIME("dispatch.lead-time", Group.DISPATCH, "Dispatch lead time",
            SettingType.DURATION, Unit.MINUTES, "10", "0", "30"),
    DISPATCH_NO_COURIER_ALERT("dispatch.no-courier-alert", Group.DISPATCH, "Alert when no courier is found after",
            SettingType.DURATION, Unit.MINUTES, "5", "1", "30"),

    // ---------------------------------------------------------------- stores
    STORE_ACCEPTANCE_WINDOW("store.acceptance-window", Group.STORES, "Store acceptance window",
            SettingType.DURATION, Unit.MINUTES, "3", "1", "10"),
    STORE_PAUSE_AFTER_MISSED("store.pause-after-missed-acceptance", Group.STORES,
            "Store pause after a missed order (0: until staff resume)",
            SettingType.DURATION, Unit.MINUTES, "0", "0", "60"),
    STORE_LAST_ORDER_BUFFER("store.last-order-buffer", Group.STORES, "Last order before closing",
            SettingType.DURATION, Unit.MINUTES, "15", "0", "60"),
    STORE_DELIVERY_RADIUS("store.delivery-radius", Group.STORES, "Default store delivery radius",
            SettingType.INTEGER, Unit.KM, "5", "1", "50"),

    // ---------------------------------------------------------------- payments
    PAYMENT_MOBILE_MONEY_WINDOW("payment.mobile-money-window", Group.PAYMENTS, "Mobile money payment window",
            SettingType.DURATION, Unit.MINUTES, "10", "5", "30"),
    PAYMENT_REFERENCE_WINDOW("payment.reference-window", Group.PAYMENTS, "Reference payment window",
            SettingType.DURATION, Unit.MINUTES, "30", "10", "180"),
    PAYMENT_CASH_LIMIT_PER_ORDER("payment.cash-limit-per-order", Group.PAYMENTS, "Cash limit per order",
            SettingType.MONEY, Unit.CENTAVOS, "300000", "0", null),
    REFUND_AGENT_LIMIT("refund.agent-limit", Group.PAYMENTS, "Operations agent refund limit",
            SettingType.MONEY, Unit.CENTAVOS, "200000", "0", null),

    // ---------------------------------------------------------------- couriers
    COURIER_CASH_LIMIT("courier.cash-limit", Group.COURIERS, "Cash a courier may hold",
            SettingType.MONEY, Unit.CENTAVOS, "250000", "0", null),
    COURIER_DOOR_WAIT("courier.door-wait", Group.COURIERS, "Courier wait at the door",
            SettingType.DURATION, Unit.MINUTES, "10", "5", "30"),
    COURIER_WASTED_TRIP_PAY("courier.wasted-trip-pay", Group.COURIERS, "Pay for a wasted trip",
            SettingType.PERCENT, Unit.PERCENT, "50", "0", "100"),
    COURIER_PAY_BASE("courier.pay.base", Group.COURIERS, "Courier pay per delivery",
            SettingType.MONEY, Unit.CENTAVOS, "6000", "0", null),
    COURIER_PAY_PER_KM("courier.pay.per-km", Group.COURIERS, "Courier pay per km",
            SettingType.MONEY, Unit.CENTAVOS, "1200", "0", null),
    COURIER_PAY_PEAK("courier.pay.peak", Group.COURIERS, "Courier peak bonus",
            SettingType.MONEY, Unit.CENTAVOS, "2000", "0", null),
    COURIER_STRIKES_BEFORE_REVIEW("courier.strikes-before-review", Group.COURIERS, "Strikes before review",
            SettingType.INTEGER, null, "3", "1", "20"),
    COURIER_STRIKE_WINDOW("courier.strike-window", Group.COURIERS, "Period for counting strikes",
            SettingType.DURATION, Unit.DAYS, "30", "1", "365"),
    COURIER_OFFLINE_AFTER_NO_LOCATION("courier.offline-after-no-location", Group.COURIERS,
            "Courier offline when no location for", SettingType.DURATION, Unit.MINUTES, "10", "2", "30"),

    // ---------------------------------------------------------------- fees and settlements
    FEE_SERVICE_FOOD_PERCENT("fee.service.food.percent", Group.FEES, "Service fee (Food)",
            SettingType.PERCENT, Unit.PERCENT, "5", "0", "20"),
    FEE_SERVICE_FOOD_MIN("fee.service.food.min", Group.FEES, "Minimum service fee (Food)",
            SettingType.MONEY, Unit.CENTAVOS, "1500", "0", null),
    FEE_SERVICE_FOOD_MAX("fee.service.food.max", Group.FEES, "Maximum service fee (Food)",
            SettingType.MONEY, Unit.CENTAVOS, "7500", "0", null),
    COMMISSION_FOOD_PERCENT("commission.food.percent", Group.FEES, "Default commission (Food)",
            SettingType.PERCENT, Unit.PERCENT, "10", "0", "50"),
    SETTLEMENT_PERIOD("settlement.period", Group.FEES, "Default settlement period",
            SettingType.ENUM, null, "weekly", null, null, "weekly", "fortnightly", "monthly"),

    // ---------------------------------------------------------------- orders and support
    SUPPORT_CASE_WINDOW("support.case-window", Group.ORDERS, "Support case window after delivery",
            SettingType.DURATION, Unit.HOURS, "24", "1", "72"),
    CART_UNUSED_LIFETIME("cart.unused-lifetime", Group.ORDERS, "Unused cart lifetime",
            SettingType.DURATION, Unit.DAYS, "7", "1", "30"),
    GROCERY_FINAL_AMOUNT_TOLERANCE("grocery.final-amount-tolerance", Group.ORDERS,
            "Grocery final amount tolerance", SettingType.PERCENT, Unit.PERCENT, "10", "0", "30"),
    GROCERY_SUBSTITUTION_WAIT("grocery.substitution-wait", Group.ORDERS, "Wait for a substitution answer",
            SettingType.DURATION, Unit.MINUTES, "5", "1", "15");

    private final String key;
    private final String group;
    private final String label;
    private final SettingType type;
    private final String unit;
    private final String defaultValue;
    private final String min;
    private final String max;
    private final List<String> options;

    SettingKey(String key, String group, String label, SettingType type, String unit, String defaultValue,
            String min, String max, String... options) {
        this.key = key;
        this.group = group;
        this.label = label;
        this.type = type;
        this.unit = unit;
        this.defaultValue = defaultValue;
        this.min = min;
        this.max = max;
        this.options = List.of(options);
    }

    public static Optional<SettingKey> find(String key) {
        return Arrays.stream(values()).filter(k -> k.key.equals(key)).findFirst();
    }

    public static Optional<SettingKey> minimumVersion(String app) {
        return find("app.minimum-version." + app);
    }

    public static Optional<SettingKey> latestVersion(String app) {
        return find("app.latest-version." + app);
    }

    public String key() {
        return key;
    }

    public String group() {
        return group;
    }

    public String label() {
        return label;
    }

    public SettingType type() {
        return type;
    }

    public String unit() {
        return unit;
    }

    public String defaultValue() {
        return defaultValue;
    }

    public String min() {
        return min;
    }

    public String max() {
        return max;
    }

    public List<String> options() {
        return options;
    }

    private static final class Group {
        static final String SIGN_IN = "Sign-in";
        static final String APPS = "Apps";
        static final String DISPATCH = "Dispatch";
        static final String STORES = "Stores";
        static final String PAYMENTS = "Payments";
        static final String COURIERS = "Couriers";
        static final String FEES = "Fees and settlements";
        static final String ORDERS = "Orders and support";
    }

    private static final class Unit {
        static final String SECONDS = "seconds";
        static final String MINUTES = "minutes";
        static final String HOURS = "hours";
        static final String DAYS = "days";
        static final String CENTAVOS = "centavos";
        static final String PERCENT = "percent";
        static final String KM = "km";
    }
}
