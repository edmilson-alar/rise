package mz.rise.core.identity.web;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

import mz.rise.contract.model.Device;
import mz.rise.contract.model.Language;
import mz.rise.contract.model.Me;
import mz.rise.contract.model.RoleGrant;
import mz.rise.contract.model.Session;
import mz.rise.contract.model.StaffRole;
import mz.rise.contract.model.StaffUser;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.identity.internal.session.SessionService.DeviceInfo;
import mz.rise.core.identity.internal.session.SessionService.Tokens;
import mz.rise.core.identity.internal.staff.StaffDirectory;
import mz.rise.core.identity.internal.staff.StaffDirectory.StaffMember;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.CallerScope.Grant;
import mz.rise.core.platform.api.security.Role;

import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Component;

/** Maps identity data to the contract models. */
@Component
class ApiMapper {

    private final UserRepository users;

    ApiMapper(UserRepository users) {
        this.users = users;
    }

    Me me(User user) {
        List<Grant> grants = users.grants(user.id());
        CallerScope scope = new CallerScope(user.id(), null, null, user.displayName(), grants);
        List<RoleGrant> roles = new ArrayList<>();
        for (Grant grant : grants) {
            RoleGrant role = new RoleGrant().role(mz.rise.contract.model.Role.fromValue(grant.role().code()));
            if (grant.merchantId() != null) {
                role.merchantId(grant.merchantId());
            }
            if (grant.role().hasStores()) {
                role.storeIds(grant.storeIds().stream().sorted(Comparator.naturalOrder()).toList());
            }
            roles.add(role);
        }
        return new Me()
                .id(user.id())
                .firstName(user.firstName() == null ? "" : user.firstName())
                .lastName(user.lastName())
                .phone(user.phone())
                .email(user.email())
                .language(Language.fromValue(user.language()))
                .profileComplete(user.profileComplete())
                .roles(roles)
                .permissions(scope.permissionCodes());
    }

    Session session(Tokens tokens, User user, Boolean isNewUser) {
        Session session = new Session()
                .accessToken(tokens.accessToken())
                .accessExpiresAt(utc(tokens.accessExpiresAt()))
                .refreshToken(tokens.refreshToken())
                .refreshExpiresAt(utc(tokens.refreshExpiresAt()))
                .user(me(user));
        if (isNewUser != null) {
            session.isNewUser(isNewUser);
        }
        return session;
    }

    StaffUser staff(StaffMember m) {
        return new StaffUser()
                .id(m.id())
                .email(m.email())
                .firstName(m.firstName())
                .lastName(m.lastName())
                .role(m.role() == null ? null : StaffRole.fromValue(m.role().code()))
                .status(StaffUser.StatusEnum.fromValue(StaffDirectory.statusCode(m.status())))
                .lastSignInAt(m.lastSignInAt())
                .createdAt(m.createdAt())
                .version(m.version());
    }

    static Role role(StaffRole role) {
        return role == null ? null : Role.fromCode(role.getValue()).orElseThrow();
    }

    static DeviceInfo device(Device device) {
        return new DeviceInfo(device.getInstallationId(), device.getPlatform().getValue(), device.getAppVersion());
    }

    /** The caller's language (Accept-Language), pt by default. */
    static String language() {
        Locale locale = LocaleContextHolder.getLocale();
        return "en".equals(locale.getLanguage()) ? "en" : "pt";
    }

    static OffsetDateTime utc(Instant instant) {
        return instant.atOffset(ZoneOffset.UTC);
    }
}
