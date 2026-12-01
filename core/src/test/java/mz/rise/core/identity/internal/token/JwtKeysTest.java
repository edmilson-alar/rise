package mz.rise.core.identity.internal.token;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.time.Clock;
import java.util.Base64;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import tools.jackson.databind.json.JsonMapper;

class JwtKeysTest {

    private static KeyPair newKeyPair() throws Exception {
        return KeyPairGenerator.getInstance("Ed25519").generateKeyPair();
    }

    private static String pem(String kind, byte[] der) {
        return "-----BEGIN " + kind + "-----\n" + Base64.getMimeEncoder(64, "\n".getBytes()).encodeToString(der)
                + "\n-----END " + kind + "-----\n";
    }

    private static String base64(String text) {
        return Base64.getEncoder().encodeToString(text.getBytes(StandardCharsets.UTF_8));
    }

    private static TokenService service(JwtKeys keys) {
        return new TokenService(keys, JsonMapper.builder().build(), Clock.systemUTC());
    }

    @Test
    void accepts_base64_encoded_pem_on_one_line_as_on_staging() throws Exception {
        String privatePem = pem("PRIVATE KEY", newKeyPair().getPrivate().getEncoded());

        JwtKeys fromBase64 = JwtKeys.load(base64(privatePem), "", "staging");
        JwtKeys fromPem = JwtKeys.load(privatePem, "", "staging");

        assertThat(fromBase64.signingKeyId()).isEqualTo(fromPem.signingKeyId());
    }

    @Test
    void accepts_a_jwk() throws Exception {
        KeyPair pair = newKeyPair();
        JwtKeys fromPem = JwtKeys.load(pem("PRIVATE KEY", pair.getPrivate().getEncoded()), "", "staging");
        byte[] d = fromPem.signingKey().getEncoded();
        byte[] x = fromPem.signingKey().generatePublicKey().getEncoded();
        String jwk = "{\"kty\":\"OKP\",\"crv\":\"Ed25519\",\"d\":\"" + Base64.getUrlEncoder().withoutPadding()
                .encodeToString(d) + "\",\"x\":\"" + Base64.getUrlEncoder().withoutPadding().encodeToString(x) + "\"}";

        assertThat(JwtKeys.load(jwk, "", "staging").signingKeyId()).isEqualTo(fromPem.signingKeyId());
    }

    @Test
    void signed_tokens_verify_and_tampered_ones_do_not() {
        TokenService tokens = service(JwtKeys.load("", "", "test"));
        UUID user = UUID.randomUUID();
        UUID session = UUID.randomUUID();

        String token = tokens.accessToken(user, session, "customer").token();

        assertThat(tokens.verify(token)).hasValueSatisfying(c -> {
            assertThat(c.subject()).isEqualTo(user);
            assertThat(c.sessionId()).isEqualTo(session);
            assertThat(c.type()).isEqualTo("access");
        });
        String tampered = token.substring(0, token.lastIndexOf('.') + 1) + "AAAA" + token.substring(
                token.lastIndexOf('.') + 5);
        assertThat(tokens.verify(tampered)).isEmpty();
    }

    @Test
    void tokens_of_a_previous_key_stay_valid_after_rotation() throws Exception {
        KeyPair old = newKeyPair();
        JwtKeys oldKeys = JwtKeys.load(pem("PRIVATE KEY", old.getPrivate().getEncoded()), "", "staging");
        String oldToken = service(oldKeys).accessToken(UUID.randomUUID(), UUID.randomUUID(), "admin").token();
        String newPrivate = pem("PRIVATE KEY", newKeyPair().getPrivate().getEncoded());
        String oldPublic = base64(pem("PUBLIC KEY", old.getPublic().getEncoded()));

        JwtKeys rotated = JwtKeys.load(newPrivate, oldPublic, "staging");
        JwtKeys rotatedWithoutOld = JwtKeys.load(newPrivate, "", "staging");

        assertThat(service(rotated).verify(oldToken)).isPresent();
        assertThat(service(rotatedWithoutOld).verify(oldToken)).isEmpty();
    }

    @Test
    void staging_without_a_key_refuses_to_start() {
        assertThatThrownBy(() -> JwtKeys.load("", "", "staging")).isInstanceOf(IllegalStateException.class);
    }
}
