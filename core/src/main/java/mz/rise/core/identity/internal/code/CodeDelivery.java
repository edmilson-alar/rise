package mz.rise.core.identity.internal.code;

import java.util.List;

import mz.rise.core.identity.api.OneTimeCodeSender;
import mz.rise.core.identity.api.OneTimeCodeSender.Channel;
import mz.rise.core.identity.api.OneTimeCodeSender.CodeMessage;
import mz.rise.core.identity.api.OneTimeCodeSender.DeliveryFailedException;
import mz.rise.core.identity.internal.SignInTarget;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/**
 * Sends a code on the first channel that works: WhatsApp then SMS for phones (CUS-1
 * criterion 2, no user action), only SMS when the user chose "use SMS instead", and email
 * for email targets.
 */
@Component
public class CodeDelivery {

    private static final Logger log = LoggerFactory.getLogger(CodeDelivery.class);

    private final OneTimeCodeSender sender;

    public CodeDelivery(OneTimeCodeSender sender) {
        this.sender = sender;
    }

    /** Channels to try, in order. */
    public static List<Channel> channels(SignInTarget target, Channel requested) {
        if (!target.isPhone()) {
            return List.of(Channel.EMAIL);
        }
        return requested == Channel.SMS ? List.of(Channel.SMS) : List.of(Channel.WHATSAPP, Channel.SMS);
    }

    /** Sends and returns the channel used; fails when every channel failed. */
    public Channel send(String app, SignInTarget target, Channel requested, String code, String language) {
        DeliveryFailedException last = null;
        for (Channel channel : channels(target, requested)) {
            try {
                sender.send(new CodeMessage(app, channel, target.value(), code, language));
                return channel;
            } catch (DeliveryFailedException e) {
                log.warn("Code delivery by {} to {} failed: {}", channel.code(), target.masked(), e.getMessage());
                last = e;
            }
        }
        throw new IllegalStateException("No channel could deliver the code", last);
    }
}
