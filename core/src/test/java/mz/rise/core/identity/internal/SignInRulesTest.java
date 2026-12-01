package mz.rise.core.identity.internal;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.ArrayList;
import java.util.List;

import mz.rise.core.identity.api.OneTimeCodeSender;
import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.api.OneTimeCodeSender.CodeMessage;
import mz.rise.core.identity.internal.code.CodeDelivery;
import mz.rise.core.platform.api.ErrorCode;
import mz.rise.core.platform.api.RiseException;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.junit.jupiter.api.Test;

class SignInRulesTest {

    @ParameterizedTest
    @ValueSource(strings = {"841234567", "+258841234567", "258 84 123 4567", "00258851234567", "86-123-4567",
        "+258 87 123 4567"})
    void BR_1_mozambican_mobile_numbers_are_stored_with_258(String raw) {
        SignInTarget target = SignInTarget.parse(raw);

        assertThat(target.isPhone()).isTrue();
        assertThat(target.value()).matches("^\\+2588[4-7]\\d{7}$");
    }

    @ParameterizedTest
    @ValueSource(strings = {"821234567", "881234567", "84123456", "8412345678", "+27841234567", "abc", "+258 84 123"})
    void CUS_1_number_not_84_to_87_with_7_digits_is_refused(String raw) {
        assertThatThrownBy(() -> SignInTarget.parse(raw))
                .isInstanceOfSatisfying(RiseException.class,
                        e -> assertThat(e.code()).isEqualTo(ErrorCode.AUTH_INVALID_PHONE));
    }

    @Test
    void emails_are_lower_case_and_validated() {
        assertThat(SignInTarget.parse(" Ana@Rise.CO.MZ ").value()).isEqualTo("ana@rise.co.mz");
        assertThatThrownBy(() -> SignInTarget.parse("ana@nowhere"))
                .isInstanceOfSatisfying(RiseException.class,
                        e -> assertThat(e.code()).isEqualTo(ErrorCode.AUTH_INVALID_EMAIL));
    }

    @Test
    void targets_are_masked_in_logs() {
        assertThat(SignInTarget.mask("+258841234567")).isEqualTo("+258 84 *** **67");
        assertThat(SignInTarget.mask("ana@rise.co.mz")).isEqualTo("a***@rise.co.mz");
    }

    @Test
    void CUS_1_whatsapp_failure_falls_back_to_sms_without_user_action() {
        List<Channel> tried = new ArrayList<>();
        OneTimeCodeSender whatsappDown = (CodeMessage message) -> {
            tried.add(message.channel());
            if (message.channel() == Channel.WHATSAPP) {
                throw new OneTimeCodeSender.DeliveryFailedException("provider down", null);
            }
        };

        Channel used = new CodeDelivery(whatsappDown).send("customer", SignInTarget.parse("841234567"), null, "1234",
                "pt");

        assertThat(used).isEqualTo(Channel.SMS);
        assertThat(tried).containsExactly(Channel.WHATSAPP, Channel.SMS);
    }

    @Test
    void CUS_1_phone_codes_go_by_whatsapp_first_and_sms_when_asked() {
        SignInTarget phone = SignInTarget.parse("841234567");

        assertThat(CodeDelivery.channels(phone, null)).containsExactly(Channel.WHATSAPP, Channel.SMS);
        assertThat(CodeDelivery.channels(phone, Channel.SMS)).containsExactly(Channel.SMS);
        assertThat(CodeDelivery.channels(SignInTarget.parse("a@b.co"), null)).containsExactly(Channel.EMAIL);
    }

    @Test
    void codes_have_the_requested_number_of_digits() {
        assertThat(Secrets.digits(4)).matches("^\\d{4}$");
        assertThat(Secrets.digits(6)).matches("^\\d{6}$");
    }
}
