package mz.rise.core.platform.api.security;

import java.util.List;

import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;

/** Spring Security authentication of a verified access or guest token; the principal is the caller's scope. */
public class CallerAuthentication extends AbstractAuthenticationToken {

    private final CallerScope caller;
    private final String token;

    public CallerAuthentication(CallerScope caller, String token) {
        super(caller.roles().stream().map(r -> new SimpleGrantedAuthority("ROLE_" + r.name())).toList());
        this.caller = caller;
        this.token = token;
        setAuthenticated(true);
    }

    @Override
    public Object getCredentials() {
        return token;
    }

    @Override
    public CallerScope getPrincipal() {
        return caller;
    }

    @Override
    public String getName() {
        return caller.userId().toString();
    }

    public List<String> roleCodes() {
        return caller.roles().stream().map(Role::code).toList();
    }
}
