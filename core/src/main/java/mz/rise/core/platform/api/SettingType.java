package mz.rise.core.platform.api;

/** Value types of configurable settings. Values are stored and exchanged as text. */
public enum SettingType {
    INTEGER, DURATION, MONEY, PERCENT, ENUM, BOOLEAN,
    /** An app version such as 0.2.0 (minimum and latest app versions). */
    VERSION
}
