package mz.rise.core.identity.internal.token;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import mz.rise.core.platform.api.Ids;

import org.bouncycastle.crypto.params.Ed25519PublicKeyParameters;
import org.bouncycastle.crypto.signers.Ed25519Signer;
import org.springframework.stereotype.Service;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/**
 * Issues and verifies compact JWS tokens signed with EdDSA (Ed25519): access tokens of
 * 15 minutes bound to a session ({@code sid}), and guest tokens ({@code typ=guest}).
 */
@Service
public class TokenService {

    public static final Duration ACCESS_LIFETIME = Duration.ofMinutes(15);
    public static final Duration GUEST_LIFETIME = Duration.ofDays(30);
    public static final String ISSUER = "rise-core";
    public static final String TYPE_ACCESS = "access";
    public static final String TYPE_GUEST = "guest";

    private static final Base64.Encoder B64 = Base64.getUrlEncoder().withoutPadding();
    private static final Base64.Decoder B64D = Base64.getUrlDecoder();
    private static final TypeReference<Map<String, Object>> MAP = new TypeReference<>() {
    };

    /** A verified token. */
    public record Claims(String type, UUID subject, UUID sessionId, String app, Instant issuedAt,
            Instant expiresAt, Map<String, Object> headers, Map<String, Object> all) {
    }

    public record Issued(String token, Instant expiresAt) {
    }

    private final JwtKeys keys;
    private final JsonMapper json;
    private final Clock clock;

    public TokenService(JwtKeys keys, JsonMapper json, Clock clock) {
        this.keys = keys;
        this.json = json;
        this.clock = clock;
    }

    public Issued accessToken(UUID userId, UUID sessionId, String app) {
        Map<String, Object> claims = new LinkedHashMap<>();
        claims.put("sid", sessionId.toString());
        claims.put("app", app);
        return issue(TYPE_ACCESS, userId, ACCESS_LIFETIME, claims);
    }

    public Issued guestToken(UUID guestId) {
        return issue(TYPE_GUEST, guestId, GUEST_LIFETIME, Map.of("app", "customer"));
    }

    private Issued issue(String type, UUID subject, Duration lifetime, Map<String, Object> extra) {
        Instant now = clock.instant();
        Instant expires = now.plus(lifetime);
        Map<String, Object> header = new LinkedHashMap<>();
        header.put("alg", "EdDSA");
        header.put("typ", "JWT");
        header.put("kid", keys.signingKeyId());
        Map<String, Object> payload = new LinkedHashMap<>();
        payload.put("iss", ISSUER);
        payload.put("sub", subject.toString());
        payload.put("typ", type);
        payload.put("jti", Ids.newId().toString());
        payload.put("iat", now.getEpochSecond());
        payload.put("exp", expires.getEpochSecond());
        payload.putAll(extra);
        String signingInput = encode(header) + "." + encode(payload);
        Ed25519Signer signer = new Ed25519Signer();
        signer.init(true, keys.signingKey());
        byte[] input = signingInput.getBytes(StandardCharsets.US_ASCII);
        signer.update(input, 0, input.length);
        return new Issued(signingInput + "." + B64.encodeToString(signer.generateSignature()), expires);
    }

    /** Verifies signature, issuer and expiry; empty when the token is not valid. */
    public Optional<Claims> verify(String token) {
        try {
            String[] parts = token.split("\\.");
            if (parts.length != 3) {
                return Optional.empty();
            }
            Map<String, Object> header = json.readValue(B64D.decode(parts[0]), MAP);
            if (!"EdDSA".equals(header.get("alg"))) {
                return Optional.empty();
            }
            Optional<Ed25519PublicKeyParameters> key = keys.verificationKey((String) header.get("kid"));
            if (key.isEmpty()) {
                return Optional.empty();
            }
            Ed25519Signer verifier = new Ed25519Signer();
            verifier.init(false, key.get());
            byte[] input = (parts[0] + "." + parts[1]).getBytes(StandardCharsets.US_ASCII);
            verifier.update(input, 0, input.length);
            if (!verifier.verifySignature(B64D.decode(parts[2]))) {
                return Optional.empty();
            }
            Map<String, Object> payload = json.readValue(B64D.decode(parts[1]), MAP);
            Instant expires = Instant.ofEpochSecond(((Number) payload.get("exp")).longValue());
            Instant issued = Instant.ofEpochSecond(((Number) payload.get("iat")).longValue());
            if (!ISSUER.equals(payload.get("iss")) || !expires.isAfter(clock.instant())) {
                return Optional.empty();
            }
            Object sid = payload.get("sid");
            return Optional.of(new Claims((String) payload.get("typ"), UUID.fromString((String) payload.get("sub")),
                    sid == null ? null : UUID.fromString((String) sid), (String) payload.get("app"), issued,
                    expires, header, payload));
        } catch (RuntimeException e) {
            return Optional.empty();
        }
    }

    private String encode(Map<String, Object> value) {
        return B64.encodeToString(json.writeValueAsBytes(value));
    }
}
