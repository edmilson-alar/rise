package mz.rise.core.identity.internal.token;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.ArrayList;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import org.bouncycastle.crypto.params.AsymmetricKeyParameter;
import org.bouncycastle.crypto.params.Ed25519PrivateKeyParameters;
import org.bouncycastle.crypto.params.Ed25519PublicKeyParameters;
import org.bouncycastle.crypto.util.PrivateKeyFactory;
import org.bouncycastle.crypto.util.PublicKeyFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/**
 * Ed25519 keys for access tokens (EdDSA). The signing key comes from RISE_JWT_PRIVATE_KEY as
 * a PKCS#8 PEM, the same PEM base64-encoded on one line ({@code openssl genpkey -algorithm
 * ed25519 | base64 -w0}), or an OKP JWK. Old public keys (RISE_JWT_PREVIOUS_PUBLIC_KEYS,
 * separated by {@code ;}, as PEM, base64 PEM or JWK) stay valid for verification so tokens
 * signed before a rotation keep working until they expire. Without a key, local and test runs
 * use an ephemeral key; other environments refuse to start.
 */
public final class JwtKeys {

    private static final Logger log = LoggerFactory.getLogger(JwtKeys.class);
    private static final Set<String> EPHEMERAL_ALLOWED = Set.of("local", "test");

    private final Ed25519PrivateKeyParameters signingKey;
    private final String signingKeyId;
    private final Map<String, Ed25519PublicKeyParameters> verificationKeys;

    private JwtKeys(Ed25519PrivateKeyParameters signingKey, List<Ed25519PublicKeyParameters> previous) {
        this.signingKey = signingKey;
        Ed25519PublicKeyParameters current = signingKey.generatePublicKey();
        this.signingKeyId = keyId(current);
        Map<String, Ed25519PublicKeyParameters> keys = new LinkedHashMap<>();
        keys.put(signingKeyId, current);
        previous.forEach(k -> keys.putIfAbsent(keyId(k), k));
        this.verificationKeys = Map.copyOf(keys);
    }

    public static JwtKeys load(String privateKey, String previousPublicKeys, String environment) {
        List<Ed25519PublicKeyParameters> previous = new ArrayList<>();
        if (previousPublicKeys != null && !previousPublicKeys.isBlank()) {
            for (String part : previousPublicKeys.split(";")) {
                if (!part.isBlank()) {
                    previous.add(parsePublic(part.trim()));
                }
            }
        }
        if (privateKey == null || privateKey.isBlank()) {
            if (!EPHEMERAL_ALLOWED.contains(environment)) {
                throw new IllegalStateException(
                        "RISE_JWT_PRIVATE_KEY is required when RISE_ENVIRONMENT=" + environment);
            }
            log.warn("RISE_JWT_PRIVATE_KEY is not set: using an ephemeral signing key. "
                    + "Tokens stop working when the core restarts.");
            return new JwtKeys(new Ed25519PrivateKeyParameters(new SecureRandom()), previous);
        }
        JwtKeys keys = new JwtKeys(parsePrivate(privateKey.trim()), previous);
        log.info("Access tokens signed with key {} ({} verification keys)", keys.signingKeyId,
                keys.verificationKeys.size());
        return keys;
    }

    public static JwtKeys of(Ed25519PrivateKeyParameters key) {
        return new JwtKeys(key, List.of());
    }

    public Ed25519PrivateKeyParameters signingKey() {
        return signingKey;
    }

    public String signingKeyId() {
        return signingKeyId;
    }

    public Optional<Ed25519PublicKeyParameters> verificationKey(String keyId) {
        return Optional.ofNullable(keyId == null ? null : verificationKeys.get(keyId));
    }

    static Ed25519PrivateKeyParameters parsePrivate(String text) {
        String value = unwrapBase64(text);
        try {
            if (value.startsWith("{")) {
                JsonNode jwk = JsonMapper.builder().build().readTree(value);
                requireOkp(jwk);
                return new Ed25519PrivateKeyParameters(Base64.getUrlDecoder().decode(jwk.get("d").asString()), 0);
            }
            AsymmetricKeyParameter key = PrivateKeyFactory.createKey(pemBody(value, "PRIVATE KEY"));
            if (key instanceof Ed25519PrivateKeyParameters ed) {
                return ed;
            }
        } catch (IOException | RuntimeException e) {
            throw new IllegalStateException("RISE_JWT_PRIVATE_KEY is not a valid Ed25519 private key", e);
        }
        throw new IllegalStateException("RISE_JWT_PRIVATE_KEY is not an Ed25519 key");
    }

    static Ed25519PublicKeyParameters parsePublic(String text) {
        String value = unwrapBase64(text);
        try {
            if (value.startsWith("{")) {
                JsonNode jwk = JsonMapper.builder().build().readTree(value);
                requireOkp(jwk);
                return new Ed25519PublicKeyParameters(Base64.getUrlDecoder().decode(jwk.get("x").asString()), 0);
            }
            AsymmetricKeyParameter key = PublicKeyFactory.createKey(pemBody(value, "PUBLIC KEY"));
            if (key instanceof Ed25519PublicKeyParameters ed) {
                return ed;
            }
        } catch (IOException | RuntimeException e) {
            throw new IllegalStateException("RISE_JWT_PREVIOUS_PUBLIC_KEYS holds an invalid Ed25519 public key", e);
        }
        throw new IllegalStateException("RISE_JWT_PREVIOUS_PUBLIC_KEYS holds a key that is not Ed25519");
    }

    private static void requireOkp(JsonNode jwk) {
        if (!"OKP".equals(jwk.path("kty").asString()) || !"Ed25519".equals(jwk.path("crv").asString())) {
            throw new IllegalStateException("JWK is not an Ed25519 (OKP) key");
        }
    }

    /** Accepts a PEM or JWK, or either of them base64-encoded on one line. */
    private static String unwrapBase64(String text) {
        if (text.contains("-----BEGIN") || text.startsWith("{")) {
            return text;
        }
        try {
            String decoded = new String(Base64.getMimeDecoder().decode(text), StandardCharsets.UTF_8).trim();
            if (decoded.contains("-----BEGIN") || decoded.startsWith("{")) {
                return decoded;
            }
        } catch (IllegalArgumentException ignored) {
            // not base64: report below as an invalid key
        }
        throw new IllegalStateException("Key is neither PEM, base64-encoded PEM nor JWK");
    }

    private static byte[] pemBody(String pem, String kind) {
        String body = pem.replace("\\n", "\n")
                .replaceAll("-----BEGIN " + kind + "-----", "")
                .replaceAll("-----END " + kind + "-----", "")
                .replaceAll("\\s", "");
        return Base64.getDecoder().decode(body);
    }

    private static String keyId(Ed25519PublicKeyParameters key) {
        try {
            byte[] hash = MessageDigest.getInstance("SHA-256").digest(key.getEncoded());
            return Base64.getUrlEncoder().withoutPadding().encodeToString(hash).substring(0, 16);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
