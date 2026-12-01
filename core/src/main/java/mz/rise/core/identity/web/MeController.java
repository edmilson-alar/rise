package mz.rise.core.identity.web;

import mz.rise.contract.api.MeApi;
import mz.rise.contract.model.Me;
import mz.rise.contract.model.MeUpdate;
import mz.rise.core.identity.internal.UserRepository;
import mz.rise.core.identity.internal.UserRepository.User;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;
import mz.rise.core.platform.api.security.AuthenticatedEndpoint;
import mz.rise.core.platform.api.security.CallerScope;
import mz.rise.core.platform.api.security.Callers;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RestController;

/** The signed-in user, roles and permissions; profile changes complete a new account (CUS-1 criterion 6). */
@RestController
class MeController implements MeApi {

    private final UserRepository users;
    private final ApiMapper mapper;

    MeController(UserRepository users, ApiMapper mapper) {
        this.users = users;
        this.mapper = mapper;
    }

    @Override
    @AuthenticatedEndpoint
    public ResponseEntity<Me> getMe() {
        return ResponseEntity.ok(mapper.me(current(Callers.require())));
    }

    @Override
    @AuthenticatedEndpoint
    public ResponseEntity<Me> updateMe(MeUpdate update) {
        User user = current(Callers.require());
        String firstName = update.getFirstName() == null ? user.firstName() : update.getFirstName().trim();
        if (update.getFirstName() != null && firstName.isEmpty()) {
            throw RiseException.invalidFields(java.util.List.of(
                    new RiseException.FieldProblem("firstName", "must not be blank")));
        }
        String lastName = update.getLastName() == null ? user.lastName()
                : (update.getLastName().isBlank() ? null : update.getLastName().trim());
        String language = update.getLanguage() == null ? user.language() : update.getLanguage().getValue();
        users.updateProfile(user.id(), firstName, lastName, language);
        return ResponseEntity.ok(mapper.me(users.findById(user.id()).orElseThrow()));
    }

    private User current(CallerScope caller) {
        return users.findById(caller.userId()).orElseThrow(() -> RiseException.of(ErrorCode.AUTH_REQUIRED));
    }
}
