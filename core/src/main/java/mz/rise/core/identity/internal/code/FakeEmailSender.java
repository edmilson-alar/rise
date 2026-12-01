package mz.rise.core.identity.internal.code;

import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

import mz.rise.core.identity.api.EmailSender;
import mz.rise.core.identity.internal.SignInTarget;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Fake email delivery: logs {@code FAKE-EMAIL template=<template> to=<masked> link=<link>} at
 * INFO so testers can open invitation and reset links from the staging log.
 * Active while {@code rise.delivery.emails=fake} (the default).
 */
public class FakeEmailSender implements EmailSender {

    private static final Logger log = LoggerFactory.getLogger(FakeEmailSender.class);

    private final Map<String, EmailMessage> lastMessages = new ConcurrentHashMap<>();

    @Override
    public void send(EmailMessage message) {
        lastMessages.put(message.to(), message);
        log.info("FAKE-EMAIL template={} to={} link={}", message.template(), SignInTarget.mask(message.to()),
                message.link());
    }

    /** The last email "sent" to an address (automated tests). */
    public Optional<EmailMessage> lastMessageTo(String email) {
        return Optional.ofNullable(lastMessages.get(email));
    }
}
