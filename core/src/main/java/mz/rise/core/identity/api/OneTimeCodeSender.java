package mz.rise.core.identity.api;

/**
 * Port that delivers one-time codes. Identity tries WhatsApp first and falls back to SMS
 * without user action (CUS-1); email targets use the email channel.
 *
 * <p>The default adapter is a fake that only logs
 * {@code FAKE-CODE app=<app> channel=<channel> target=<masked> code=<code>} (testers read codes
 * on staging from the core log). Real adapters (WhatsApp, SMS gateway, email) replace it by
 * configuration: set {@code rise.delivery.codes} to another value and provide a bean.
 */
public interface OneTimeCodeSender {

    /**
     * Sends the code on the message's channel.
     *
     * @throws DeliveryFailedException when the channel could not take the message
     */
    void send(CodeMessage message);

    /** A code to deliver. {@code target} is a +258 phone number or a lower-case email. */
    record CodeMessage(String app, Channel channel, String target, String code, String language) {
    }

    enum Channel {
        WHATSAPP("whatsapp"), SMS("sms"), EMAIL("email");

        private final String code;

        Channel(String code) {
            this.code = code;
        }

        public String code() {
            return code;
        }
    }

    /** The channel failed; identity then tries the next channel, if any. */
    class DeliveryFailedException extends RuntimeException {

        public DeliveryFailedException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}
