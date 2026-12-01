package mz.rise.core.platform.web;

import java.util.List;

import mz.rise.contract.api.AdminSettingsApi;
import mz.rise.contract.model.Setting;
import mz.rise.contract.model.SettingChange;
import mz.rise.contract.model.SettingHistoryEntry;
import mz.rise.core.platform.api.SettingKey;
import mz.rise.core.platform.api.SettingType;
import mz.rise.core.platform.api.security.Callers;
import mz.rise.core.platform.api.security.Permission;
import mz.rise.core.platform.api.security.RequiresPermission;
import mz.rise.core.platform.internal.settings.SettingsService;
import mz.rise.core.platform.internal.settings.SettingsService.SettingState;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/**
 * Settings screen of Rise Admin (A-21). Viewing and changing settings is limited to the
 * platform admin ("Change platform settings" in the Permissions matrix); every change is
 * audited with its reason.
 */
@RestController
class AdminSettingsController implements AdminSettingsApi {

    private final SettingsService settings;

    AdminSettingsController(SettingsService settings) {
        this.settings = settings;
    }

    @Override
    @RequiresPermission(Permission.SETTINGS_CHANGE)
    public ResponseEntity<List<Setting>> listSettings() {
        return ResponseEntity.ok(settings.all().stream().map(AdminSettingsController::toApi).toList());
    }

    @Override
    @RequiresPermission(Permission.SETTINGS_CHANGE)
    public ResponseEntity<Setting> changeSetting(String key, SettingChange change) {
        SettingState state = settings.change(key, change.getValue(), change.getReason().trim(),
                change.getVersion(), Callers.require());
        return ResponseEntity.ok(toApi(state));
    }

    @Override
    @RequiresPermission(Permission.SETTINGS_CHANGE)
    public ResponseEntity<List<SettingHistoryEntry>> getSettingHistory(String key) {
        return ResponseEntity.ok(settings.history(key).stream()
                .map(h -> new SettingHistoryEntry()
                        .value(h.value())
                        .previousValue(h.previousValue())
                        .reason(h.reason())
                        .changedAt(h.changedAt())
                        .changedBy(h.changedBy()))
                .toList());
    }

    static Setting toApi(SettingState state) {
        SettingKey key = state.key();
        Setting setting = new Setting()
                .key(key.key())
                .group(key.group())
                .label(key.label())
                .type(apiType(key.type()))
                .unit(key.type() == SettingType.VERSION ? "version" : key.unit())
                .value(state.value())
                .defaultValue(key.defaultValue())
                .min(key.min())
                .max(key.max())
                .changedAt(state.changedAt())
                .changedBy(state.changedBy())
                .version(state.version());
        return setting.options(key.options().isEmpty() ? null : key.options());
    }

    /**
     * The contract has no text type yet; version settings are reported as {@code enum}
     * without options and unit {@code version} (noted for a contract change).
     */
    private static Setting.TypeEnum apiType(SettingType type) {
        return switch (type) {
            case INTEGER -> Setting.TypeEnum.INTEGER;
            case DURATION -> Setting.TypeEnum.DURATION;
            case MONEY -> Setting.TypeEnum.MONEY;
            case PERCENT -> Setting.TypeEnum.PERCENT;
            case BOOLEAN -> Setting.TypeEnum.BOOLEAN;
            case ENUM, VERSION -> Setting.TypeEnum.ENUM;
        };
    }
}
